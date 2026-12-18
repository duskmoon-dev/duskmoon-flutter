---
name: flutter-duskmoon
description: Implement, integrate, or debug Flutter screens with DuskMoon packages. Use for duskmoon_ui imports, Dm widgets, themes, adaptive scaffolds, icons, settings, forms, feedback, charts, Markdown, chat, Mermaid, code editing or highlighting in a DuskMoon app. Covers component selection, wiring callbacks, and widget tests (组件选型、接入、示例). For layout, visual hierarchy, or UX review, use flutter-duskmoon-design.
---

# Build with DuskMoon Flutter

Start with the user's task and the target application's installed version. Preserve its router, state management, localization, and existing package choices. For a design-only request, describe the proposed composition and interactions and leave the code unchanged.

## Find the right API

1. Check `pubspec.yaml` and the lockfile or local workspace. These examples target **2.5.1**. Follow the resolved public libraries when versions differ. Avoid upgrading an app just to use an example.
2. Read only the rows needed below. Use the umbrella for a screen spanning packages, or the existing focused dependency for a single concern. Declare every package imported directly. Use public entry points and avoid internal source imports.
3. Check the constructor, callback types, controller ownership and platform support before implementing. In this repository start at `packages/<package>/lib/<package>.dart`, then trace exports and inspect the package tests. For working compositions see `example/design_preview` and `example/duo_screen`.

| Task | Read | Starting point |
| --- | --- | --- |
| Bootstrap an app, resolve an import or editor name conflict | [duskmoon_ui](duskmoon_ui.md) | `MaterialApp`, `DmEditorTheme` |
| Apply a light/dark pair or override platform style | [duskmoon_theme](duskmoon_theme.md) | `DmThemeData`, `DmColorExtension`, `DmPlatformOverride` |
| Remember a palette and brightness choice | [duskmoon_theme_bloc](duskmoon_theme_bloc.md) | `DmThemeBloc` |
| Buttons, fields, navigation, cards, Markdown, chat, gamepads | [duskmoon_widgets](duskmoon_widgets.md) | `DmButton`, `DmMarkdown`, `DmChatView` |
| Navigation shell, split panes, breakpoints, dual screens | [duskmoon_adaptive_scaffold](duskmoon_adaptive_scaffold.md) | `DmScaffold`, `DmAdaptiveScaffold`, `DuoScreen` |
| UI icons, logical directions, brand marks, name lookup | [duskmoon_icons](duskmoon_icons.md) | `DmIcon`, `DmIconRoles`, `DmBrandMark` |
| Group preferences with immediate changes | [duskmoon_settings](duskmoon_settings.md) | `SettingsList`, `SettingsSection`, `SettingsTile` |
| Validate, submit, or step through a form | [duskmoon_form](duskmoon_form.md) | `FormBloc`, field BLoCs, `DmFormBlocListener` |
| Confirm, undo, report a result, present actions | [duskmoon_feedback](duskmoon_feedback.md) | `showDmDialog`, `showDmUndoSnackbar` |
| Plot data or coordinate a selection | [duskmoon_visualization](duskmoon_visualization.md) | `DmVizLineChart`, `DmVizInteraction` |
| Edit source or programmatically change a document | [duskmoon_code_engine](duskmoon_code_engine.md) | `DmCodeEditor`, `EditorViewController` |
| Work with syntax captures outside the editor | [duskmoon_highlight](duskmoon_highlight.md) | `TreeSitterRuntime`, `TreeSitterSession` |
| Display or parse a diagram | [duskmoon_mermaid_renderer](duskmoon_mermaid_renderer.md) | `DmMermaidView` |

## Start a new app

For the 2.5.1 umbrella use Dart 3.14+ within the supported 3.x range and Flutter 3.50+. Merge these entries into the host manifest.

```yaml
dependencies:
  flutter:
    sdk: flutter
  duskmoon_ui: ^2.5.1

flutter:
  uses-material-design: true
```

This runnable example keeps the action's context below the app and puts a `Scaffold` under its messenger. In an existing `MaterialApp.router`, keep the router and merge `...dmFluentLocalizationsDelegates` into the app's delegates for Fluent overlays.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

void main() => runApp(
      MaterialApp(
        theme: DmThemeData.sunshine(),
        darkTheme: DmThemeData.moonlight(),
        themeMode: ThemeMode.system,
        localizationsDelegates: dmFluentLocalizationsDelegates,
        home: const DraftsPage(),
      ),
    );

class DraftsPage extends StatelessWidget {
  const DraftsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DmAppBar(title: Text('Drafts')),
      body: Center(
        child: DmButton(
          onPressed: () => showDmDialog<void>(
            context: context,
            title: const Text('About drafts'),
            content:
                const Text('Drafts stay on this device until you publish.'),
            actions: [
              DmDialogAction(
                onPressed: (dialog) => Navigator.of(dialog).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
          child: const Text('Where are drafts saved?'),
        ),
      ),
    );
  }
}
```

## Wire and verify

- `MaterialApp` owns Flutter theming. `DuskmoonApp` is an optional platform-style provider. Read `Theme.of(context)` below the app. Adaptation varies by component.
- Render from the owner's state. Connect selection, submission, retry and dismissal to real callbacks. Keep controllers stable across rebuilds and dispose only those you create. Check `context.mounted` after an asynchronous gap.
- Use the project's actual localization and data. Prefer Flutter primitives for gaps in the catalog. Before shipping icon artwork, check the [separate artwork terms](duskmoon_icons.md), including defaults inside composite controls.
- Format changed Dart files, run the host analyzer and focused `flutter test` in the affected package. In this repository use `melos run analyze` for the [SDK import policy](duskmoon_ui.md#sdk-compatibility). Exercise a successful interaction and its failure or disabled state. Check supported styles, light/dark, text scaling, and width transitions that affect the task. Report what actually ran.
