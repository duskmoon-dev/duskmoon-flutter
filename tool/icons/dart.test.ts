import { expect, test } from 'bun:test';
import { cpSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { generateDart, type Catalog } from './dart.ts';

const design = resolve(process.env.DESIGN_ROOT ?? join(import.meta.dir, '../../../design'));
const { readCatalog } = await import(pathToFileURL(join(design, 'scripts/icons/build.ts')).href);

test('preserves the UI notice in generated SVGs and the distributed license', () => {
  const catalog: Catalog = readCatalog(design);
  const { spdx, credit, source, url } = catalog.uiArtworkLicense;
  const license = readFileSync(join(import.meta.dir, '../../packages/duskmoon_icons/LICENSE'), 'utf8');
  for (const value of [spdx, credit, source, url]) expect(license).toContain(value);
  const generated = generateDart(catalog);
  const ui = generated.get('generated/ui/enable.dart')!;
  for (const value of [spdx, credit, source, url]) expect(ui).toContain(value);
  const brands = [...generated].filter(([path]) => path.startsWith('generated/brand/'));
  expect(brands.length).toBeGreaterThan(0);
  for (const [, data] of brands) {
    expect(data).not.toContain(spdx);
    expect(data).not.toContain(url);
    expect(data).not.toContain(source);
  }

  const icon = catalog.icons.find(icon => icon.id === 'ui:enable')!;
  const { solid } = icon.variants;
  const variants = { ...icon.variants, solid: { ...solid, svg: solid.svg.replace(credit, '') } };
  expect(() => generateDart({ ...catalog, icons: [{ ...icon, variants }] }))
    .toThrow('Missing UI artwork notice on ui:enable/solid');
});

test('keeps the UI grant separate from brand artwork in package notices', () => {
  const root = resolve(import.meta.dir, '../..');
  for (const file of [
    'README.md', 'packages/duskmoon_ui/README.md', 'packages/duskmoon_icons/README.md',
    'packages/duskmoon_icons/LICENSE', 'packages/duskmoon_icons/ASSET_POLICY.md',
  ]) {
    const notice = readFileSync(join(root, file), 'utf8').replace(/\s+/g, ' ');
    expect(notice).toContain('CC BY-NC-ND 4.0');
    expect(notice).toContain('Neither license in this release covers brand artwork or grants trademark rights.');
  }
  const policy = readFileSync(join(root, 'packages/duskmoon_icons/ASSET_POLICY.md'), 'utf8');
  expect(policy).toContain('/blob/v2.5.0/packages/duskmoon_icons/LICENSE');
});

test('generates the package from artwork alone and reflects an SVG edit', () => {
  const root = mkdtempSync(join(tmpdir(), 'flutter-icon-sources-'));
  try {
    cpSync(join(design, 'icons'), join(root, 'icons'), { recursive: true });
    const catalog: Catalog = readCatalog(root);
    const before = generateDart(catalog);
    expect(before.get('dm_icons.g.dart')).toContain('static const add = DmIconRef(');
    expect(before.get('dm_icons.g.dart')).not.toContain('registry.dart');
    expect(before.get('generated/registry.dart')).toContain('"brand:duskmoon"');
    expect(before.get('generated/roles.dart')).toContain('"navigation.back"');
    expect(before.get('generated/aliases.dart')).toContain('IconReference(');

    const source = join(root, 'icons/ui/actions/add.outline.svg');
    const svg = readFileSync(source, 'utf8');
    writeFileSync(source, svg.replace('y1="4"', 'y1="5"'));
    const edited = readCatalog(root);
    expect(edited.contentHash).not.toBe(catalog.contentHash);
    const after = generateDart(edited);
    const changed = [...before.keys()].filter(path => before.get(path) !== after.get(path));
    expect(changed).toEqual(['generated/ui/add.dart']);
    expect(after.get('generated/ui/add.dart')).toContain('"y1": 5');
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
});

test('rejects ambiguous Dart names before writing the package', () => {
  const catalog: Catalog = readCatalog(design);
  const base = catalog.icons.find(icon => icon.id === 'ui:add')!;
  const icons = [{ ...base, id: 'ui:zoom-2' }, { ...base, id: 'ui:zoom2' }];
  expect(() => generateDart({ ...catalog, icons })).toThrow('Duplicate Dart field: DmIcons.zoom2');

  const ref = catalog.roles['navigation.back'];
  const roles = { 'navigation.back-one': ref, 'navigation.back.one': ref };
  expect(() => generateDart({ ...catalog, roles })).toThrow('Duplicate Dart field: DmIconRoles.navigationBackOne');
});
