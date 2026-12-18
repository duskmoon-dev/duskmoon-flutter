# Persist a theme selection

Use when the user wants appearance settings to survive a restart. A fixed theme needs only [duskmoon_theme](duskmoon_theme.md). The example uses `duskmoon_ui` and a direct dependency on `shared_preferences`. For the bloc alone, use `package:duskmoon_theme_bloc/duskmoon_theme_bloc.dart` and declare `flutter_bloc` if you import its widgets.

## Bind one owner above the app

Here the existing preferences store is opened before the first build and `BlocProvider(create:)` owns disposal. The picker dispatches events. No second local selected value is needed.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    BlocProvider(
      create: (_) => DmThemeBloc(prefs: prefs),
      child: BlocBuilder<DmThemeBloc, DmThemeState>(
        builder: (context, state) {
          final entry = state.entry;
          return MaterialApp(
            theme: entry.light,
            darkTheme: entry.dark,
            themeMode: state.themeMode,
            localizationsDelegates: dmFluentLocalizationsDelegates,
            home: Scaffold(
              appBar: const DmAppBar(title: Text('Appearance')),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Theme mode'),
                  DmDropdown<ThemeMode>(
                    value: state.themeMode,
                    items: [
                      for (final mode in ThemeMode.values)
                        DmDropdownItem(value: mode, child: Text(mode.title)),
                    ],
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<DmThemeBloc>().add(DmSetThemeMode(mode));
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
```

For a grouped preference list, wire [SettingsTile.select](duskmoon_settings.md) to the same event. Localize the display names without changing persisted values.

| Intent | Operation |
| --- | --- |
| Change palette | `bloc.add(const DmSetTheme('ecotone'))` or `'duskmoon'`. Use entry names from `DmThemeData.themes`. `sunshine` is a light palette inside a pair. |
| Follow system or force brightness | `bloc.add(const DmSetThemeMode(ThemeMode.system))`, `.light` or `.dark` |
| Resolve a single snapshot | `state.resolveTheme(platformBrightness)` honors the explicit mode. `state.entry` falls back to the first entry for an unknown name. |

## Match the app's preferences backend

- Existing `SharedPreferences` store — use the constructor above.
- Initialized `SharedPreferencesWithCache` — use `DmThemeBloc.withCache(prefs: cache)`. If the cache has an allowlist, include `dm_theme_name` and `dm_theme_mode`.
- Async store — await `DmThemeBloc.fromAsync(prefs: SharedPreferencesAsync())` after any legacy migration. The app owns that migration. Pass an existing bloc via `BlocProvider.value` and close it in its owner.

Verify a mode change, a palette change and a restart. The bloc emits before persistence finishes. Await `bloc.close()` when testing a fresh instance against the same store.
