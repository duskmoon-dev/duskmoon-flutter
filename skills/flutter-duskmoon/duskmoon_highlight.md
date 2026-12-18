# Tree-sitter parsing and highlighting

For an editor or Markdown fence, let [the editor](duskmoon_code_engine.md) or [DmMarkdown](duskmoon_widgets.md) manage highlighting. Use the direct `duskmoon_highlight` dependency when you need a parser session, syntax tree or capture ranges outside a widget.

## Resolve, initialize, parse and dispose

The following one-off comparison parses two revisions in the same session. For an open document, keep that session alive between edits and dispose it when the document closes.

```dart
import 'package:duskmoon_highlight/duskmoon_highlight.dart';

Future<SyntaxSnapshot?> parseRevision({
  required String language,
  required String before,
  required String after,
}) async {
  final id = TreeSitterRuntime.resolveLanguage(language);
  if (id == null) return null;
  await TreeSitterRuntime.ensureInitialized(languages: {id});
  final session = TreeSitterSession(language: id);
  try {
    session.parse(before);
    return session.parse(after);
  } finally {
    session.dispose();
  }
}

List<String> capturedText(SyntaxSnapshot snapshot) => [
      for (final capture in snapshot.captures)
        snapshot.source.substring(capture.from, capture.to),
    ];
```

- Resolve user input first. `TreeSitterRuntime.languages` lists bundled grammar IDs. `resolveLanguage` accepts case-insensitive names and aliases such as `js`, `py` and `c++`. Distinguish JSX, TSX, TypeScript and JavaScript. For an unknown language show the original text. Passing an unknown ID to initialization or session creation throws.
- Share initialization. On web an empty language set initializes the runtime alone. Await the required grammars before creating a synchronous session. Native builds need a C/C++ toolchain. Web builds use packaged WebAssembly assets. Check those assets in the target build if loading fails.
- Each session owns the previous tree for one document and language. Pass the **complete new source** to `parse`. Recreate the session on language changes. Snapshots survive subsequent edits and disposal.
- Capture and node offsets count UTF-16 code units. Slice the snapshot's own source using the half-open range `[from, to)`. Match `capture.name` to styles and inspect `snapshot.rootNode.hasError` for incomplete input. Captures are syntax data and do not provide type checking or complete embedded-language analysis.

Test an alias, an unknown language, a non-BMP character before a capture, and a second edit. Verify the first snapshot still represents the old source. Check native and web loading separately when both are shipping targets.
