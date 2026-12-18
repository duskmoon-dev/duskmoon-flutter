# From a brief to a screen

Select the pattern closest to the task. Preserve the host's routes and state ownership. The dimensions below are design choices for each example. Validate them against the actual content.

## Review a document from a library

A reader wants to find a draft, check its contents and return to the same place.

| Region | Compact phone, for example 390 wide | Wide window, for example 1280 wide |
| --- | --- | --- |
| Wayfinding | `DmAppBar` shows “Library”. A top-level `DmScaffold` can show Library and Settings in bottom navigation. | Keep the same destinations and selection in the rail. Put document actions beside the document title. |
| Find | A labeled search field above a scrolling list. Show title, status text and last change. | Keep search and results in a leading pane, initially about a third of remaining width. Keep row text readable or collapse to one pane. |
| Read | Selecting a row opens a detail route. Back restores the query, scroll offset and focused row. | Keep the selected row marked. The second pane shows the title and `DmMarkdown` or a prompt to select a document. |
| Edit | “Edit draft” opens an editor. Keep Save reachable above the keyboard. | Replace the reading pane with the editor. Show an adjacent preview only if both remain usable. |

Use separate state for the destination index, document ID, query and unsaved edits. Let one owner decide whether detail is a route or pane. On resize, reconcile the visible route with the selected ID so detail never appears twice. If a selected document disappears, explain why and return focus to the list.

**Acceptance walk-through** — filter to two drafts, open the second, resize across the split, edit and simulate a failed save. The text, query and selection survive. Retry sends one request. Closing an unsaved draft requires an explicit discard decision. A blank library offers “Create draft”, while no matches offers “Clear filters”.

## Change notifications

Use `SettingsSection` for email delivery and a separate section for device alerts. `SettingsTile.switchTile` changes delivery immediately. An adjacent `SettingsTile.select` shows the frequency. Keep the last frequency visible while disabled so resuming is predictable. Use an inline explanation for unavailable controls.

For a schedule that must be validated and submitted as a unit, open a dedicated editor via `SettingsTile.navigation`. Use field BLoCs, show errors beside their fields and place Save after the final input. Cancel restores the previous schedule. On narrow screens stack the fields in reading order. A wider page can put short related fields side by side while keeping the submit action aligned with the form.

## Keep a failure actionable

When a save fails, keep the draft and replace only its status area. This example expects a parent that owns the request. Pass a null callback while retrying and remove the notice on success. The message is a separate live region so the button remains independently actionable.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

class DraftSaveNotice extends StatelessWidget {
  const DraftSaveNotice({super.key, required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final busy = onRetry == null;
    final background = busy ? colors.surfaceContainer : colors.errorContainer;
    final foreground = busy ? colors.onSurface : colors.onErrorContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: ColoredBox(
            color: background,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                busy
                    ? 'Saving draft…'
                    : 'Could not save. Your edits are still here.',
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DmButton(
            onPressed: onRetry,
            child: Text(busy ? 'Saving…' : 'Retry save'),
          ),
        ),
      ],
    );
  }
}
```

Keep the action on the normal page surface. Localize both the visible status and the action. If Save is still present elsewhere, reuse that control for retry to avoid competing actions.

## Compare a trend

Start with the question, for example “Did response times rise this week?” Put the metric, unit, time window and comparison baseline above the plot. Choose a `DmVizLineChart` for an ordered trend or `DmVizBarChart` for categories. Give the plot bounded height, keep axis labels legible, and distinguish series with labels or markers as well as color.

On a phone put filters above the chart and selected values below. On a wider screen allow a linked detail region. A table or text equivalent keeps the values accessible without hover. Distinguish a missing sample from zero. On refresh keep the old chart with a timestamp if it remains valid. Never imply stale data is current.

## Read a conversation or edit source

- Use `DmChatView` for a timeline and composer, or `DmChatInput` for an existing timeline. Keep actions near the affected message. When streaming, make Stop reachable and preserve scrolling for someone reading older content. Explain attachment failure beside the attachment. Preserve a retryable copy of the outgoing message.
- For prose use `DmMarkdownInput` with Write and Preview sharing one draft. For source use a bounded `DmCodeEditor`, an explicit language and a stable controller. Keep the filename, unsaved indicator and targeted retry visible. On a phone, switch between edit and preview. On desktop, give them separate panes when space permits.
- A Mermaid diagram needs a readable fallback, such as the source and a short explanation. Allow zoom or scrolling for large content. Avoid shrinking labels until they become unreadable.
