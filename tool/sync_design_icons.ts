import { pathToFileURL } from 'node:url';
import { generateDart, type Catalog } from './icons/dart.ts';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, relative, resolve, sep } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';

const root = resolve(import.meta.dir, '..');
const args = process.argv.slice(2);
let check = false;
let designArgument: string | undefined;
let requestedCommit: string | undefined;
for (let index = 0; index < args.length; index++) {
  const argument = args[index];
  if (argument === '--check') {
    check = true;
  } else if (argument === '--commit') {
    if (requestedCommit !== undefined) throw new Error('--commit may only be provided once');
    requestedCommit = args[++index];
    if (!requestedCommit || !/^(?:[a-fA-F0-9]{40}|[a-fA-F0-9]{64})$/.test(requestedCommit)) {
      throw new Error('--commit requires a full commit SHA, not a branch, tag, or abbreviation');
    }
    requestedCommit = requestedCommit.toLowerCase();
  } else if (argument.startsWith('-')) {
    throw new Error(`Unknown option: ${argument}`);
  } else {
    if (designArgument !== undefined) throw new Error('Only one design repository path is accepted');
    designArgument = argument;
  }
}
const design = resolve(designArgument ?? resolve(root, '../design'));
const output = resolve(root, 'packages/duskmoon_icons/lib/src');

function sourceGit(arguments_: string[]): string {
  const result = spawnSync('git', ['-C', design, ...arguments_], { encoding: 'utf8' });
  if (result.status !== 0) {
    throw new Error(`Cannot verify design commit: ${result.error ?? result.stderr.trim()}`);
  }
  return result.stdout;
}

let sourceCommit: string | undefined;
if (requestedCommit !== undefined) {
  const topLevel = sourceGit(['rev-parse', '--show-toplevel']).trim();
  if (realpathSync(topLevel) !== realpathSync(design)) {
    throw new Error('--commit requires the design repository root as its source path');
  }
  const commit = sourceGit(['rev-parse', '--verify', `${requestedCommit}^{commit}`]).trim();
  if (commit !== requestedCommit) throw new Error('Requested SHA does not identify the exact commit');
  if (sourceGit(['rev-parse', 'HEAD']).trim() !== commit) {
    throw new Error('Design checkout HEAD does not match --commit; check out the exact source commit first');
  }
  if (sourceGit(['status', '--porcelain', '--untracked-files=all']).trim()) {
    throw new Error('--commit requires a clean design checkout; use the development default for local edits');
  }
  sourceCommit = commit;
}

// The reader validates raw SVG and YAML in a trusted design checkout. No
// package, manifest or pre-built platform output is required from design.
const reader = pathToFileURL(resolve(design, 'scripts/icons/build.ts')).href;
const { readCatalog } = await import(reader);
const catalog: Catalog = readCatalog(design);
const expected = generateDart(catalog);
const uiCount = catalog.icons.filter(icon => icon.id.startsWith('ui:')).length;
const brandAssetCount = catalog.icons.length - uiCount;
const variantCount = catalog.icons.reduce((sum, icon) => sum + Object.keys(icon.variants).length, 0);
expected.set('design_icons_source.json', JSON.stringify({
  repository: 'duskmoon-dev/design', catalogVersion: catalog.catalogVersion,
  ...(sourceCommit === undefined ? {} : { sourceCommit }),
  contentHash: catalog.contentHash, sourceHash: catalog.sourceHash,
  uiArtworkLicense: catalog.uiArtworkLicense,
  uiCount, brandAssetCount, variantCount,
}, null, 2) + '\n');

// Apply this workspace's formatter without altering or hand-editing upstream.
const staging = mkdtempSync(resolve(tmpdir(), 'duskmoon-icons-'));
try {
  for (const [file, text] of expected) {
    if (!file.endsWith('.dart')) continue;
    const full = resolve(staging, file);
    mkdirSync(dirname(full), { recursive: true });
    writeFileSync(full, text);
  }
  const format = spawnSync('dart', ['format', '--language-version=3.6', staging], { encoding: 'utf8' });
  if (format.status !== 0) throw new Error(`Dart formatter required: ${format.error ?? format.stderr}`);
  for (const file of expected.keys()) {
    if (file.endsWith('.dart')) expected.set(file, readFileSync(resolve(staging, file), 'utf8'));
  }
} finally {
  rmSync(staging, { recursive: true, force: true });
}

const stale: string[] = [];
function walk(path: string): void {
  if (!existsSync(path)) return;
  for (const file of readdirSync(path, { withFileTypes: true })) {
    const full = resolve(path, file.name);
    if (file.isDirectory()) walk(full);
    else if (!expected.has(relative(output, full).split(sep).join('/'))) stale.push(full);
  }
}
walk(resolve(output, 'generated'));
const changed = [...expected].filter(([file, text]) =>
  !existsSync(resolve(output, file)) || readFileSync(resolve(output, file), 'utf8') !== text);
if (check) {
  if (changed.length || stale.length) throw new Error(`Icon sync drift: ${changed.length} changed, ${stale.length} stale`);
} else {
  for (const [file, text] of changed) {
    const full = resolve(output, file);
    mkdirSync(dirname(full), { recursive: true });
    writeFileSync(full, text);
  }
  for (const file of stale) rmSync(file);
}
console.log(`${check ? 'Verified' : 'Generated'} ${uiCount} UI / ${brandAssetCount} brand / ${variantCount} variants; ${catalog.contentHash}${sourceCommit ? `; design commit ${sourceCommit}` : '; development source (no commit pin)'}`);
