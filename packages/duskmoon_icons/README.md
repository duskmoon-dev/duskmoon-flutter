# Duskmoon Icons (draft)

Original UI and software brand artwork from `duskmoon-dev/design`. This package
is an unpublished workspace preview (`publish_to: none`). All art remains draft.
New artwork and brand licensing is pending under the upstream draft policy;
see [ASSET_POLICY.md](ASSET_POLICY.md). This candidate adds no blanket license
grant for those assets.

`DmIcon(DmIcons.search)` renders a static reference with inherited IconTheme
size, color and opacity. `DmIcons.starSolid` is a separate selected-state shape.
`DmIconRoles.navigationBack` mirrors in RTL; physical arrows stay physical.
Use `semanticLabel` only for an informative standalone glyph. Buttons own their
accessible action/state labels and keep their glyph decorative.

`DmBrandMark(DmBrandIcons.duskmoonLockup)` preserves the asset's aspect ratio and
fixed palette. Select mono/reversed/small variants explicitly. `monoColor` is
accepted only with mono variants, and brand geometry never mirrors.

The normal library exports static references to individual generated definitions
and does not load a runtime registry. For runtime strings, explicitly import
`duskmoon_icons_registry.dart` and call `resolveDmIcon`. It resolves exact
canonical IDs, bare UI names, and semantic roles (bare or `role:` prefixed). Legacy aliases require
`allowLegacyAliases: true`. Unknown names or variants return null for the caller
to handle; provider prefixes and state suffixes are never stripped. The dynamic
registry retains the complete catalog and should be used only where needed.

## Source and reproducibility

Run `bun run tool/sync_design_icons.ts ../design` at the Flutter workspace root
after generating the design repository. `--check` verifies byte-level drift.
The sync verifies upstream manifest hashes, applies the workspace Dart formatter, and copies generated Dart. It
derives static reference constants from the same manifest. Geometry is never
hand-written into widgets. `lib/src/design_icons_source.json` records source and
content hashes. The separate theme-token sync remains independent.

For a reproducible review candidate, add `--commit FULL_SHA` using the exact
design commit, and repeat that flag with `--check`. Pinned synchronization requires
the design checkout's HEAD to equal the full SHA, a clean checkout including
untracked files, and the manifest from that commit to match the working copy.
Only then is `sourceCommit` recorded in the source metadata. This does not
regenerate artwork or alter upstream geometry.

Without `--commit`, the development default still accepts local working-tree
candidates and omits `sourceCommit`. Running an unpinned sync intentionally
removes any previous commit claim; use the same `--commit` value when checking a
pinned snapshot. Branch names, tags, abbreviated SHAs, and dirty source checkouts
are not accepted as commit pins.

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
px on light/dark backgrounds and state pairs. CI uses Flutter 3.50.1; no release
or publishing step is part of this preview.
