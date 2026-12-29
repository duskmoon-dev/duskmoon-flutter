# Duskmoon Icons

This package renders original UI icons and brand drafts from `duskmoon-dev/design`.
The Flutter code is licensed under MIT. The UI artwork by Duskmoon design / OpenAI
uses [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/).
When sharing unadapted UI icons for noncommercial purposes, retain the
[credit and notices](ASSET_POLICY.md#ui-icons).

Neither license in this release covers brand artwork or grants trademark rights.
The [brand policy](ASSET_POLICY.md#brand-artwork) explains the scope and
the rights already granted in 2.5.0.

`DmIcon(DmIcons.search)` renders a static reference with inherited IconTheme
size, color and opacity. `DmIcons.starSolid` is a separate selected-state shape.
`DmIconRoles.navigationBack` mirrors in RTL; physical arrows stay physical.
Use `semanticLabel` only for an informative standalone glyph. Buttons own their
accessible action/state labels and keep their glyph decorative.

`DmBrandMark(DmBrandIcons.duskmoonLockup)` preserves the asset's aspect ratio and
fixed palette. Select mono/reversed/small variants explicitly. `monoColor` is
accepted only with mono variants, and brand geometry never mirrors.

Browse the [brand gallery](https://duskmoon-dev.github.io/design/brands/) to
compare full-size and optical small masters. The package includes 110 marks,
18 wordmarks and 18 lockups. These include earlier drafts kept for compatibility.
Use these members of `DmBrandIcons` for common cases.

| Use | Typed member | Registry ID | Variant |
| --- | --- | --- | --- |
| Organization avatar | `gsmlgDevSmall` | `brand:gsmlg-dev` | `small` |
| Application publisher | `gsmlgApp` | `brand:gsmlg-app` | `mark` |
| Developer toolbox | `gsmlgMono` | `brand:gsmlg` | `mono` |
| Gao-OS organization | `gaoOs` | `brand:gao-os` | `mark` |
| GaoOS operating system | `gaoos` | `brand:gaoos` | `mark` |
| Design system package | `duskmoonIcons` | `brand:duskmoon-icons` | `mark` |
| Samgita app bar | `samgita` | `brand:samgita` | `mark` |
| Samgita navigation at 16 px | `samgitaSmall` | `brand:samgita` | `small` |
| Agent Note signature | `agentNoteLockupReversed` | `brand:agent-note-lockup` | `reversed` |
| Yellow Dog concept | `yellowDogAlternative` | `brand:yellow-dog` | `alternative` |

The `alternative` variant is also available for Agent Note, GaoSense and
Fornacast. Wide artwork such as the GSMLG.DEV banner stays in the separate
[Artwork gallery](https://duskmoon-dev.github.io/design/artwork/).

The normal library exports static references to individual generated definitions
and does not load a runtime registry. For runtime strings, explicitly import
`duskmoon_icons_registry.dart` and call `resolveDmIcon`. It resolves exact
canonical IDs, bare UI names, and semantic roles (bare or `role:` prefixed). Legacy aliases require
`allowLegacyAliases: true`. Unknown names or variants return null for the caller
to handle; provider prefixes and state suffixes are never stripped. The dynamic
registry retains the complete catalog and should be used only where needed.

## Source and reproducibility

The Flutter workspace owns all Dart generation in `tool/icons/dart.ts`. The
shared reader in a trusted `duskmoon-dev/design` checkout validates the original
SVG files, YAML metadata, roles and aliases under `icons/`. It does not need any
generated design files. Application builds use the checked-in Flutter package
and need neither a sibling checkout nor Bun.

Install the design reader's dependencies once, then generate from this workspace
with Bun and the Dart formatter on `PATH`.

```sh
(cd ../design && bun install --frozen-lockfile)
sha=$(git -C ../design rev-parse HEAD)
bun run tool/sync_design_icons.ts ../design --commit "$sha"
bun run tool/sync_design_icons.ts ../design --commit "$sha" --check
bun test tool/icons/dart.test.ts
```

The generator emits individual Dart definitions, typed references, roles,
aliases and a separate registry. `--check` verifies byte-level drift and stale
files without writing to the package. `lib/src/design_icons_source.json` records
source and content hashes and the upstream `uiArtworkLicense`. Every UI SVG
retains its original credit and license links. Theme-token generation is independent.

Pinned generation requires the exact full design commit and a clean checkout,
including untracked files. The generator verifies these before loading the
reader. Omit `--commit` for a working-tree preview or use `melos run codegen:icons`.
An unpinned run removes any previous `sourceCommit` claim. Use the same pin when
checking a pinned snapshot. The generator test uses `../design` by default.
Set `DESIGN_ROOT` for a different checkout.

## Compatibility rollout

Scaffold collapse/expand controls accept new `collapseIconWidget` and
`expandIconWidget` slots. Omitted glyph inputs use original SVGs. An explicitly
passed `IconData`, including the historical default constant, keeps its font
renderer. Passing both sources is an assertion error; do not rely on precedence.
The legacy public accessors retain their old non-nullable default values.

`DmEditorAction.icon` remains a non-nullable compatibility field. Its optional
`iconWidget` is an explicit visual override, and the toolbar uses that widget
first. Built-in factories carry original widgets plus their historical IconData
metadata. Existing custom actions that supply only IconData render unchanged.
Removing the metadata field is a separate versioned API change.

Chat uses original attach, stop, and upward-send glyphs. `idleActionIconWidget`
and the legacy `idleActionIcon` are mutually exclusive. Focus, keyboard events,
send state, and pending attachment removal remain owned by the existing composer.

## Validation

Run `flutter test` in this package for theme, semantics, direction, registry,
brand aspect ratio, and SVG renderer goldens. The optical matrix covers 16/20/24/32
px on light and dark backgrounds and state pairs.
