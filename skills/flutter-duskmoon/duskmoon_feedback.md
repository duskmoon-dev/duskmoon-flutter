# Confirmation, feedback and recovery

Use `package:duskmoon_feedback/duskmoon_feedback.dart` or the umbrella. Pick a surface based on what the user can do next.

| Need | API | Contract |
| --- | --- | --- |
| Decide before losing work | `showDmDialog<T>` | `Widget` title/content, `DmDialogAction` buttons, `Future<T?>` result |
| Choose from a short set of actions | `showDmBottomSheetActionList` | `List<DmBottomSheetAction>` with `title` and `onTap`. Call from **below** a `Scaffold`. The sheet closes before the callback. |
| Present a larger task | `showDmFullscreenDialog` | Pass a title widget and a page builder. It returns `void`. |
| Acknowledge an operation | `showDmSnackbar` | `message` is a `Widget`. Supply both `actionLabel` and `onActionPressed` for an action. |
| Reverse a completed change | `showDmUndoSnackbar` | `message` is a `Widget`. Restore the captured item and position via `onUndoPressed`. Localize `undoLabel`. |
| Report success or a persistent error | `showDmSuccessToast`, `showDmErrorToast` | `message` and `title` are strings. Error includes a close control and stays until dismissed in normal use. Keep important recovery near the failed content. |

## Confirm explicitly

Dismissal can return `null`. Pop the dialog using the callback's context. Use the original page context only while it remains mounted. Choose `useRootNavigator: false` deliberately for a nested navigator.

```dart
import 'package:duskmoon_feedback/duskmoon_feedback.dart';
import 'package:flutter/material.dart';

Future<bool> confirmDiscard(BuildContext context) async {
  final result = await showDmDialog<bool>(
    context: context,
    title: const Text('Discard draft?'),
    content: const Text('Your unsaved edits will be lost.'),
    actions: [
      DmDialogAction(
        onPressed: (dialog) => Navigator.of(dialog).pop(false),
        child: const Text('Keep editing'),
      ),
      DmDialogAction(
        onPressed: (dialog) => Navigator.of(dialog).pop(true),
        child: const Text('Discard'),
      ),
    ],
  );
  return result == true;
}
```

## Offer undo only when reversal is possible

```dart
import 'package:duskmoon_feedback/duskmoon_feedback.dart';
import 'package:flutter/material.dart';

void reportArchive(BuildContext context, String title, VoidCallback restore) {
  showDmUndoSnackbar(
    context: context,
    message: Text('Archived $title'),
    onUndoPressed: restore,
  );
}
```

Snackbars and both toasts use `ScaffoldMessenger.of(context)`. Provide a registered `Scaffold` below the messenger and a live context below the app. For an existing global messenger, wire `dmScaffoldMessengerKey` to `MaterialApp.scaffoldMessengerKey` only if needed. `getDmWidgetSize(key)` can return `null` before layout.

Trigger feedback from an event or listener, outside `build`. After awaiting a save, check `context.mounted`. Keep field validation inline and preserve input on failure. Test cancelling, dismissing and confirming, and ensure undo acts on the correct item after a list reorder.
