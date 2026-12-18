# Theme and adaptive style

For a theme-only integration use `package:duskmoon_theme/duskmoon_theme.dart`. Set `theme`, `darkTheme` and `themeMode` on the existing Flutter app. See the [app example](SKILL.md#start-a-new-app) for overlay delegates.

## Choose the palette and mode separately

| `DmThemeEntry.name` | Light `ThemeData` | Dark `ThemeData` |
| --- | --- | --- |
| `duskmoon` | `DmThemeData.sunshine()` | `DmThemeData.moonlight()` |
| `ecotone` | `DmThemeData.forest()` | `DmThemeData.ocean()` |

Enumerate `DmThemeData.themes` for a picker. Each entry supplies `light` and `dark`. Let `ThemeMode.system` follow the device, or persist an explicit choice with [DmThemeBloc](duskmoon_theme_bloc.md).

## Read the ambient theme

Widgets get Flutter's `ThemeData` from a descendant context. Use `colorScheme` for Material roles, `textTheme` for hierarchy and `extension<DmColorExtension>()` for DuskMoon roles. Keep the fill and foreground paired even in a host with no extension.

```dart
import 'package:duskmoon_theme/duskmoon_theme.dart';
import 'package:flutter/material.dart';

class SyncNotice extends StatelessWidget {
  const SyncNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dm = theme.extension<DmColorExtension>();
    final colors = theme.colorScheme;
    return ColoredBox(
      color: dm?.warningContainer ?? colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'Offline. Changes will sync when you reconnect.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: dm?.onWarningContainer ?? colors.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
```

- Use `info`/`infoContent`, `success`/`successContent`, `warning`/`warningContent` for strong fills. Their softer pairs are `infoContainer`/`onInfoContainer`, `successContainer`/`onSuccessContainer` and `warningContainer`/`onWarningContainer`. Errors use `ColorScheme.errorContainer` and `onErrorContainer`.
- `accent`/`accentContent` and `neutral`/`neutralContent` provide extra roles. Prefer semantic surfaces over fixed levels from `base100` through `base900`. Test actual foreground contrast in the chosen pair.
- Outside a widget, `DmTheme.sunshine`, `.moonlight`, `.forest` and `.ocean` hold data. Read `theme.colors.colorScheme` and `theme.colors.extension` or convert with `DmThemeData.fromDmTheme(theme)`. These objects have no context lookup. For a partial integration use `DmColorScheme.sunshine()`, `DmColorExtension.sunshine()` and `DmTextTheme.textTheme()`. Preserve unrelated host extensions when merging.

## Choose the platform scope

The first available style wins for widgets using `AdaptiveWidget` or `resolvePlatformStyle`.

1. The widget's `platformOverride`, where supported.
2. Its nearest `DmPlatformOverride(style: …, child: …)`.
3. `DuskmoonApp(platformStyle: …, child: …)`, an optional inherited provider. Place it above `MaterialApp` to include routes and overlays.
4. `Theme.of(context).platform` maps iOS and macOS to `cupertino`, Windows to `fluent`, and everything else to `material`.

Use a scoped override for previews and tests. A subtree override below the navigator may not reach a new route. Check [settings](duskmoon_settings.md) separately.

```dart
import 'package:duskmoon_theme/duskmoon_theme.dart';
import 'package:flutter/material.dart';

Widget windowsPreview(Widget child) => DmPlatformOverride(
      style: DmPlatformStyle.fluent,
      child: child,
    );
```

When composing a new control, rely on adaptive children first. For a stateless control that needs different renderers use `with AdaptiveWidget`, override `final DmPlatformStyle? platformOverride` and switch exhaustively on `resolveStyle(context)`. Other widgets can call `resolvePlatformStyle(context, widgetOverride: platformOverride)`. Keep value, disabled behavior and accessible name consistent.
