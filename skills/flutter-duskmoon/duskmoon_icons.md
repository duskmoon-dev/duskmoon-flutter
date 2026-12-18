# UI icons and brand marks

## Check the artwork terms first

Check the resolved `duskmoon_icons` version even when importing through `duskmoon_ui`. The [2.5.1 asset policy](https://github.com/duskmoon-dev/duskmoon-flutter/blob/v2.5.1/packages/duskmoon_icons/ASSET_POLICY.md) distinguishes three cases.

- **Flutter code** uses MIT.
- **UI icons** use [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/), including embedded SVGs, drawing data and rendered images. For noncommercial sharing, keep the artwork unadapted, retain notices and credit **Duskmoon design / OpenAI** with [source](https://github.com/duskmoon-dev/design/tree/main/icons/ui) and license links. Indicate changes. Commercial use or sharing adaptations requires separate permission or different, cleared assets.
- **Brand marks, wordmarks and lockups** are outside both license grants in 2.5.1. Check separate permission before using the brand example below. Neither license grants trademark rights.

The [2.5.0 license](https://github.com/duskmoon-dev/duskmoon-flutter/blob/v2.5.0/packages/duskmoon_icons/LICENSE) covered both UI and brand artwork distributed in that version. Those grants remain in effect under their original terms. Check composite widgets and bundled assets as well as explicit imports.

## Choose a static reference first

Use `package:duskmoon_icons/duskmoon_icons.dart` or the umbrella. `DmIconRef` is a typed reference, `DmIcon` is a widget, and `IconData` is a font icon. Match the slot's type.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

Widget searchAction(VoidCallback openSearch) => DmIconButton(
      tooltip: 'Search',
      icon: const DmIcon(DmIcons.search),
      onPressed: openSearch,
    );

Widget brand() => const DmBrandMark(
      DmBrandIcons.duskmoonLockup,
      height: 32,
      semanticLabel: 'DuskMoon',
    );
```

- `DmIcon` inherits size, color and opacity from `IconTheme`. Let the parent button own the action name. Give a standalone informative icon a `semanticLabel`. Keep decoration next to equivalent text silent.
- For logical back navigation use `DmIconRoles.navigationBack`, which mirrors in RTL. `DmIcons.arrowLeft` is a physical direction. Use real selected variants such as `DmIcons.starSolid` after checking the catalog.
- Use `DmBrandMark` for brand references. It preserves aspect ratio, palette and direction. Choose a supplied mono, reversed or small variant explicitly. `monoColor` applies only to mono variants.

## Resolve runtime names only when the data requires it

Declare `duskmoon_icons` directly for the separate registry. This retains the complete catalog. The following helper expects a **UI-only** slot next to a visible label. It rejects brand references, which would fail inside `DmIcon`.

```dart
import 'package:duskmoon_icons/duskmoon_icons_registry.dart';
import 'package:flutter/material.dart';

Widget leadingGlyph(String name) {
  final ref = resolveDmIcon(name);
  if (ref == null || !ref.id.startsWith('ui:')) {
    return const Icon(Icons.help_outline);
  }
  return DmIcon(ref);
}
```

Canonical IDs (`ui:search`), bare UI names (`search`) and roles (`role:navigation.back` or `navigation.back`) work. Unknown names and unavailable variants return `null`. Use `allowLegacyAliases: true` only during a deliberate migration. Do not strip provider prefixes or invent state suffixes.

## Inspect built-in artwork

- Scaffold rail controls accept `collapseIconWidget` and `expandIconWidget`. For each direction, supply either that widget or its `IconData` counterpart. Omitting both uses bundled artwork.
- `DmEditorAction` keeps required `icon` metadata and can display an `iconWidget` override. `DmAction.icon` still expects `IconData`.
- The chat composer uses bundled action glyphs. `idleActionIconWidget` and `idleActionIcon` are mutually exclusive. Inspect the separate send, stop and attachment controls if the product restricts assets.

Verify the action is announced once, the correct glyph appears in both directions, and unknown registry values cannot crash the page.
