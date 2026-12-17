# DuskMoon UI for Flutter

[![CI](https://github.com/duskmoon-dev/flutter-duskmoon-ui/actions/workflows/ci.yml/badge.svg)](https://github.com/duskmoon-dev/flutter-duskmoon-ui/actions/workflows/ci.yml)
[![Deploy Pages](https://github.com/duskmoon-dev/flutter-duskmoon-ui/actions/workflows/deploy-pages.yml/badge.svg)](https://github.com/duskmoon-dev/flutter-duskmoon-ui/actions/workflows/deploy-pages.yml)

DuskMoon UI is a Flutter design system with generated themes, Material/Cupertino/Fluent adaptive widgets, Markdown and chat components, native Mermaid diagrams, forms, data visualization, and a code editor. The project is a Dart native workspace managed with Melos 8.

[Live demo](https://duskmoon-dev.github.io/flutter-duskmoon-ui/) · [pub.dev](https://pub.dev/packages/duskmoon_ui) · [API documentation](https://pub.dev/documentation/duskmoon_ui/latest/)

## Installation

Install the umbrella package for the primary DuskMoon APIs:

```bash
flutter pub add duskmoon_ui
```

Packages can also be installed individually to keep dependencies focused:

```bash
flutter pub add duskmoon_theme
flutter pub add duskmoon_widgets
flutter pub add duskmoon_mermaid_renderer
```

The DuskMoon packages require Dart >=3.14.0 and Flutter >=3.50.0. See
[SDK support](docs/dependency-maintenance.md#sdk-support).

## Quick Start

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: DmThemeData.sunshine(),
      darkTheme: DmThemeData.moonlight(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DmAppBar(title: Text('DuskMoon')),
      body: Center(
        child: DmButton(
          onPressed: () => showDmSuccessToast(
            context: context,
            message: 'Hello DuskMoon!',
          ),
          child: const Text('Tap me'),
        ),
      ),
    );
  }
}
```

## Packages

| Package | Purpose | pub.dev |
| --- | --- | --- |
| [`duskmoon_ui`](packages/duskmoon_ui/) | Umbrella export for themes, widgets, settings, feedback, forms, visualization, theme BLoC, and code-editor APIs | [Version](https://pub.dev/packages/duskmoon_ui) |
| [`duskmoon_theme`](packages/duskmoon_theme/) | Generated color schemes, semantic colors, typography, and complete `ThemeData` factories | [Version](https://pub.dev/packages/duskmoon_theme) |
| [`duskmoon_theme_bloc`](packages/duskmoon_theme_bloc/) | BLoC-backed theme name and mode persistence | [Version](https://pub.dev/packages/duskmoon_theme_bloc) |
| [`duskmoon_widgets`](packages/duskmoon_widgets/) | Material, Cupertino, and Fluent widgets plus Markdown, chat, and code-editor components | [Version](https://pub.dev/packages/duskmoon_widgets) |
| [`duskmoon_settings`](packages/duskmoon_settings/) | Cross-platform settings lists, sections, and tiles | [Version](https://pub.dev/packages/duskmoon_settings) |
| [`duskmoon_feedback`](packages/duskmoon_feedback/) | Adaptive dialogs, snackbars, toasts, and bottom sheets | [Version](https://pub.dev/packages/duskmoon_feedback) |
| [`duskmoon_form`](packages/duskmoon_form/) | BLoC-based form state and adaptive field builders | [Version](https://pub.dev/packages/duskmoon_form) |
| [`duskmoon_visualization`](packages/duskmoon_visualization/) | Themed line, bar, scatter, heatmap, network, and other chart widgets | [Version](https://pub.dev/packages/duskmoon_visualization) |
| [`duskmoon_code_engine`](packages/duskmoon_code_engine/) | CodeMirror-inspired editor engine with 19 grammar modules | [Version](https://pub.dev/packages/duskmoon_code_engine) |
| [`duskmoon_adaptive_scaffold`](packages/duskmoon_adaptive_scaffold/) | Responsive Material 3 scaffold and composable slot layouts | [Version](https://pub.dev/packages/duskmoon_adaptive_scaffold) |
| [`duskmoon_mermaid_renderer`](packages/duskmoon_mermaid_renderer/) | Native Flutter Canvas renderer for 30 Mermaid diagram families | [Version](https://pub.dev/packages/duskmoon_mermaid_renderer) |
| [`duskmoon_highlight`](packages/duskmoon_highlight/) | Official Tree-sitter runtime with 95 bundled grammars for native and WebAssembly | [Version](https://pub.dev/packages/duskmoon_highlight) |

## Themes and Adaptive Rendering

`DmThemeData` provides Sunshine and Forest light themes plus Moonlight and Ocean dark themes. Each includes the matching `DmColorExtension` semantic tokens. Colors come from generated design tokens rather than runtime seed generation.

Adaptive components select Material, Cupertino, or Fluent rendering. Resolution follows the per-widget `platformOverride`, the nearest `DmPlatformOverride`, an app-level `DuskmoonApp`, and finally `Theme.of(context).platform`.

```dart
DmButton(
  platformOverride: DmPlatformStyle.fluent,
  onPressed: () {},
  child: const Text('Always Fluent'),
);
```

## Markdown and Mermaid

`DmMarkdown` supports GFM, KaTeX, syntax highlighting, CSS color chips, YAML front matter, custom builders, and incremental streaming. Mermaid code blocks are opt-in and render without JavaScript, SVG, or a WebView.

Fenced code highlighting uses the local [`duskmoon_highlight`](packages/duskmoon_highlight/) package, maintained from the MIT-licensed Re-Highlight source. Its parser, 194 language grammars, themes, tests, and generation sources are kept in this repository.

````dart
DmMarkdown(
  data: '''
# Build flow

```mermaid
flowchart LR
  Edit --> Test --> Review
```
''',
  config: const DmMarkdownConfig(enableMermaid: true),
);
````

Use `DmMermaidView` directly when the source is already a Mermaid diagram.

## Code Editor

The standalone editor uses immutable state, a rope document model, incremental parsing, virtualized lines, and 19 grammar modules covering 21 named languages.

```dart
CodeEditorWidget(
  initialDoc: 'void main() => print("Hello");',
  language: dartLanguageSupport(),
  theme: EditorTheme.dark(),
);
```

## Development

On Nix systems, enter `devenv shell` first to use the configured Flutter SDK.

```bash
dart pub get
melos run format
melos run analyze
melos run test
```

The format command and CI pin the formatter's default language version to 3.6
to preserve the existing source style. Files that require newer syntax declare
their language version explicitly. This formatting setting does not lower the
SDK requirements in package manifests.

Run the showcase locally:

```bash
cd example/design_preview
flutter run -d chrome
```

`melos run codegen` regenerates theme tokens from a sibling checkout of [duskmoon-dev/design](https://github.com/duskmoon-dev/design) at `../design`. Update that checkout first and run `bun install --frozen-lockfile` there. The sync requires Bun and Dart, invokes the upstream YAML generator, and verifies every generated color against its JSON output while preserving the Flutter token class names and both surface tokens. To use another checkout, run `bun run tool/sync_design_tokens.ts /path/to/design`. Generated Dart files are committed; package consumers and CI do not need Bun. For contribution conventions and focused package commands, see [AGENTS.md](AGENTS.md).

## License

DuskMoon code is licensed under MIT. The [UI icon artwork](packages/duskmoon_icons/ASSET_POLICY.md#ui-icons)
is licensed under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/).
Neither license in this release covers brand artwork or grants trademark rights.
See the [brand policy](packages/duskmoon_icons/ASSET_POLICY.md#brand-artwork) for earlier grants.

See [dependency maintenance](docs/dependency-maintenance.md) for the licenses
and source records of bundled components.
