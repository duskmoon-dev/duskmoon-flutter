# Choose the import boundary

Use `package:duskmoon_ui/duskmoon_ui.dart` for a multi-feature screen. Keep a focused package when its public library already covers the task. For example, a theme-only host can depend on `duskmoon_theme`. See the [runnable app](SKILL.md#start-a-new-app) for setup.

## What one import gives you

| Available through `duskmoon_ui` | Boundary in 2.5.1 |
| --- | --- |
| Theme, theme BLoC, widgets, settings, feedback, forms and visualization | Public libraries are re-exported. `flutter/material.dart` still supplies `MaterialApp`, `Scaffold`, `Text` and `NavigationDestination`. |
| `DmIcon`, `DmIcons`, `DmIconRoles`, `DmBrandMark` | Static references only. [Runtime lookup](duskmoon_icons.md) needs `package:duskmoon_icons/duskmoon_icons_registry.dart`. |
| `DmScaffold`, `DmAdaptiveScaffold`, `Breakpoints`, `AdaptiveLayout` and `DuoScreen` | The widgets library exports the adaptive scaffold library through its scaffold wrapper. |
| `DmMermaidView`, `MermaidLayoutConfig`, `MermaidRenderOptions`, `MermaidTheme` | For diagram models, parsing and rendering APIs use [duskmoon_mermaid_renderer](duskmoon_mermaid_renderer.md) directly. |
| `DmCodeEditor`, `EditorViewController`, `EditorState`, `EditorTheme`, engine primitives | The umbrella keeps the widget editor and hides the engine's same-named shell. [TreeSitterSession](duskmoon_highlight.md) needs a direct highlight import. |

## Choose an editor deliberately

The widget takes a language **string**. To add engine-specific bars or actions, declare `duskmoon_code_engine` and prefix the import. The engine shell takes `LanguageSupport?` for `language`. See the [editor guide](duskmoon_code_engine.md) for controllers and language resolution.

```dart
import 'package:duskmoon_code_engine/duskmoon_code_engine.dart' as engine;
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

Widget preview(String code) => SizedBox(
      height: 240,
      child: DmCodeEditor(initialDoc: code, language: 'dart', readOnly: true),
    );

Widget editor(BuildContext context, engine.EditorViewController controller) =>
    engine.DmCodeEditor(
      title: 'Scratchpad',
      controller: controller,
      theme: DmEditorTheme.fromTheme(Theme.of(context)),
    );
```

`DmEditorTheme.fromTheme` is the umbrella's `ThemeData` adapter. `DmEditorTheme.sunshine()` and `.moonlight()` pin a specific appearance. For the widgets-only import use `DmCodeEditorTheme.fromContext(context)`, or let the widget resolve its theme.

## SDK compatibility

Keep the SDK Material and Cupertino libraries for DuskMoon 2.5.1 types. In the repository, `tool/analyze.dart` reports the Flutter 3.50 SDK import deprecations while allowing those two specific diagnostics. Hosted `material_ui` and `cupertino_ui` define distinct types. Switching an import in isolation can break a `ThemeData` or navigator boundary. Keep all other diagnostics actionable.

## If a symbol is ambiguous

Read the error's two import paths and prefix the narrower library. A public class named `SettingsTile`, `FormBloc`, or `EditorState` is intentional. Preserve the published name. For installed apps check the resolved package source before adopting any newer symbol from the repository.
