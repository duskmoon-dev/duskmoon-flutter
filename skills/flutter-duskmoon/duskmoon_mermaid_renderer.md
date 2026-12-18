# Mermaid diagrams

## Pick the rendering path

- For Markdown content with fenced `mermaid` blocks use `DmMarkdownConfig(enableMermaid: true)`. Otherwise the fence remains code. Pass `mermaidOptions` for diagram styling.
- For a standalone diagram use `DmMermaidView(source: …)`. The widgets library and umbrella also expose `MermaidRenderOptions`, `MermaidLayoutConfig` and `MermaidTheme`. Pass the diagram source without Markdown fences.
- For detection, diagnostics or a custom rendering pipeline, declare `duskmoon_mermaid_renderer` and import its public library. Use a prefix if model names such as `Node` or `Graph` collide.

## Show a diagram with an accessible description

```dart
import 'package:duskmoon_widgets/duskmoon_widgets.dart';
import 'package:flutter/material.dart';

Widget reviewFlow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return Semantics(
    image: true,
    label: 'A draft goes to review, then publication.',
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DmMermaidView(
        source: 'flowchart LR\n  A[Draft] --> B[Review]\n  B --> C[Publish]',
        options: MermaidRenderOptions(
          theme: dark ? MermaidTheme.dark : MermaidTheme.light,
        ),
      ),
    ),
  );
}
```

The default `MermaidTheme.modern` uses the light palette. Choose a dark theme explicitly on dark surfaces. For a large graph keep text readable and provide scrolling or zoom plus a textual summary. The view receives direction and text scale from the widget tree.

## Handle user-authored diagrams

Parsing is synchronous. Run this check on a settled edit when you need a friendly explanation or a source fallback. Avoid parsing the same large document during every build.

```dart
import 'package:duskmoon_mermaid_renderer/duskmoon_mermaid_renderer.dart'
    as mermaid;

List<String> diagramIssues(String source) {
  try {
    final parsed = mermaid.parseMermaid(source);
    return [for (final issue in parsed.diagnostics) issue.message];
  } on mermaid.MermaidError catch (error) {
    return [error.toString()];
  }
}
```

The parser dispatches by diagram kind, including flowchart, sequence, class, state, ER and chart formats. Support varies by syntax. Test the exact input. Keep source accessible when detection, parsing or rendering fails. `DmMermaidView.onError` can run during layout, so defer any widget state change until after the frame and check that the widget is still mounted.

For a custom pipeline, take `parseMermaid(source).graph`, use `computeMermaidLayout` with `MermaidLayoutConfig` and `FlutterTextMeasurer` using the host's direction and scaler, then `buildMermaidScene` with the chosen theme. Prefer the view when custom painting is unnecessary. Test malformed input, one supported example, long labels and both brightness modes.
