# Edit code and control a document

Choose the smallest surface that supplies the needed behavior. DuskMoon 2.5.1 integrates Flutter and Tree-sitter. Use [duskmoon_highlight](duskmoon_highlight.md) directly for parsing without an editor.

| Need | Import and widget | Language |
| --- | --- | --- |
| Themed editor inside an app | `duskmoon_ui` or `duskmoon_widgets` → `DmCodeEditor` | String such as `'dart'`. Unknown IDs fall back to plain text. |
| Editor inside a validated form | `duskmoon_form` → `DmCodeEditorFieldBlocBuilder` | `CodeEditorFieldBloc(initialLanguage: …)` |
| Low-level editor, extensions and controller | `duskmoon_code_engine` → `CodeEditorWidget` | `LanguageSupport?`, such as `dartLanguageSupport()` |
| Engine shell with bars, title and actions | `import 'package:duskmoon_code_engine/duskmoon_code_engine.dart' as engine;` → `engine.DmCodeEditor` | `language` takes support, `languageName` is display text. |

The umbrella hides the engine's `DmCodeEditor` in favor of the widget wrapper. See [import boundaries](duskmoon_ui.md) before mixing the two. Give each editor bounded space using `Expanded` in a bounded column or a fixed-height region.

## Keep a draft across rebuilds

For one initial value use `initialDoc` and `onChanged` and let the widget manage its controller. To modify content from outside, create one controller per document owner. This example takes an initial draft, exposes text changes and permits programmatic insertion.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

class SourceDraft extends StatefulWidget {
  const SourceDraft(
      {super.key, required this.initial, required this.onChanged});

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<SourceDraft> createState() => _SourceDraftState();
}

class _SourceDraftState extends State<SourceDraft> {
  late final EditorViewController controller;

  @override
  void initState() {
    super.initState();
    controller = EditorViewController(text: widget.initial);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DmButton(
            variant: DmButtonVariant.text,
            onPressed: () => controller.insertText('// '),
            child: const Text('Insert comment marker'),
          ),
          Expanded(
            child: DmCodeEditor(
              controller: controller,
              language: 'dart',
              onChanged: widget.onChanged,
            ),
          ),
        ],
      );
}
```

- `initialDoc` seeds an internal controller. With an external controller, initialize its `text` yourself. Use `onChanged` for text and `onStateChanged` for selections and other state. Do not reassign text on every parent rebuild.
- `insertText` replaces the active selection. `replaceRange(from, to, replacement)` targets a range. Setting `controller.text` replaces the document within the session and places the cursor at the end. `openDocument(text, language: …)` starts a new session and resets selection and history. Decide what to do with unsaved edits first.
- Use `controller.setSelection(EditorSelection.cursor(offset))` or `EditorSelection.single(anchor: …, head: …)`. Inspect `canUndo` and `canRedo`. Dispatch non-null command results such as `EditorCommands.undo(controller.state)`. Disable editing actions in read-only views.
- `DmCodeEditorTheme.fromContext(context)` adapts to the widget theme. `DmEditorTheme.fromTheme(themeData)` is available via the umbrella. The engine supports `EditorTheme.light()` and `.dark()`. For shell actions use `DmEditorAction.undo(controller)` or a custom action with `icon`, `tooltip` and `onPressed`. Check the [toolbar artwork terms](duskmoon_icons.md).

## Apply a transaction outside a widget

Use the pre-edit document length and offsets to construct the change set. The resulting state is immutable. Keep the new state.

```dart
import 'package:duskmoon_code_engine/duskmoon_code_engine.dart';

EditorState appendLine(EditorState state, String line) {
  final end = state.doc.length;
  final text = '$line\n';
  final changes = ChangeSet.of(end, [ChangeSpec.insert(end, text)]);
  return state
      .update(TransactionSpec(
        changes: changes,
        selection: EditorSelection.cursor(end + text.length),
      ))
      .state;
}
```

For a live view, prefer `controller.dispatch(spec)` so listeners and history are updated. `Document.fromString`, `lineAtOffset` and `sliceString` provide document access. Use `Extension` values for editor behavior, `StateField` for per-state data, `Facet` for configuration and `Compartment` for reconfiguration. Keep custom highlighting in `HighlightStyle` and `TagStyle`.

## Syntax readiness

Resolve support through `LanguageRegistry.byName`, `.byExtension`, `.byMimeType` or a named factory. For a known bundled ID use `treeSitterLanguageSupport('bash')`. The widget and controller initialize web assets. Await `controller.ready` before relying on syntax and guard against a document switch while waiting.

Raw state users can await `support.ensureInitialized()` before creating `EditorState.create(docString: source, extensions: [support.extension])`, or retain the state returned by `await ensureSyntaxTree(state)`. Read `syntaxTree(state)` and call `disposeSyntax(state)` when finished. Controllers and widgets manage their own sessions. Test typing, selection, undo, opening a different file, language changes, theme changes and disposal.
