# Adaptive widgets, documents and chat

Import `package:duskmoon_widgets/duskmoon_widgets.dart` or the umbrella. The focused library exports adaptive infrastructure and the scaffold library. Use [theme setup](duskmoon_theme.md) for `DmThemeData` and platform overrides. Add `dmFluentLocalizationsDelegates` at the app level for Fluent overlays.

## Actions and inputs

| Intent | Use | Wiring |
| --- | --- | --- |
| Primary or secondary action | `DmButton` | Required `child` and nullable `onPressed`. `DmButtonVariant` offers `filled`, `tonal`, `outlined` and `text`. Pass `null` while disabled. |
| Compact action or create shortcut | `DmIconButton` or `DmFab` | The button takes an icon widget and `tooltip`. A FAB accepts `child` or `icon` and `label`. Check the resulting layout per renderer. |
| Multiple actions | `DmActionList` with `DmAction(title: …, icon: …, onPressed: …)` | `icon` takes `IconData`. `DmActionSize.small` opens a popup, `medium` renders icons, `large` renders labels too. Disabled actions are hidden unless `hideDisabled: false`. |
| Edit a value | `DmTextField` | `controller` or `onChanged`, plus `onSubmitted` and `enabled`. Use a persistent label. `placeholder`, `prefix` and `suffix` are shared. A supplied `decoration` replaces the Material default and is Material-specific. |
| Toggle, check or adjust | `DmSwitch`, `DmCheckbox`, `DmSlider` | Supply `value` and `onChanged`. Checkbox callbacks accept `bool?`. Sliders use `double` with optional `min`, `max` and `divisions`. |
| Select an option | `DmDropdown<T>` with `DmDropdownItem<T>(value: …, child: …)` | Match the value to one item. Handle `T?` in `onChanged`. Use `placeholder` when unset. |

Use the parent's value directly for controlled inputs. This filter keeps its selection and button state synchronized after a rebuild.

```dart
import 'package:duskmoon_widgets/duskmoon_widgets.dart';
import 'package:flutter/material.dart';

Widget filters({
  required bool unreadOnly,
  required ValueChanged<bool> changeUnread,
  required VoidCallback? refresh,
}) =>
    Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DmChip(
          label: const Text('Unread only'),
          selected: unreadOnly,
          onSelected: changeUnread,
        ),
        DmIconButton(
          tooltip: 'Refresh inbox',
          icon: const Icon(Icons.refresh),
          onPressed: refresh,
        ),
      ],
    );
```

For durable preferences choose [settings](duskmoon_settings.md). For validation and coordinated submission choose [field builders](duskmoon_form.md). For bundled SVG references, RTL roles and artwork terms see [icons](duskmoon_icons.md).

## Layout and navigation

- `DmAppBar` works in `Scaffold.appBar`. It accepts `title`, `leading` and `actions`. For a multi-destination shell read [DmScaffold](duskmoon_adaptive_scaffold.md), including how to make the header visible.
- `DmBottomNav` takes `List<DmNavDestination>`, `selectedIndex` and `onDestinationSelected`. Use `DmDrawer(child: …)` for drawer content. A `DmTabBar` takes `List<DmTab>`, `selectedIndex` and `onChanged`. Render the selected page in the parent.
- Use `DmCard(padding: …, child: …)` to group related content and `DmDivider` for separation. `DmBadge.label` is a string. Anchor the badge to a `child` such as an icon. The Cupertino renderer positions the label in a stack and needs a child or bounded space for sizing. `DmChip.label` is a widget, with `selected`/`onSelected` and optional `onDeleted`. `DmAvatar` accepts a child or `backgroundImage`.
- Avoid forcing every platform into the same appearance. Some controls share a renderer. Test the behavior the user depends on. For new controls see the `flutter-duskmoon-design` skill if available.

## Render or edit Markdown

Supply exactly **one** of `data` (text), `nodes` (parsed AST) and `stream` (successive chunks). Let the reader own its scroll view inside a bounded region. For short embedded content use `shrinkWrap: true` with `NeverScrollableScrollPhysics`.

```dart
import 'package:duskmoon_widgets/duskmoon_widgets.dart';
import 'package:flutter/material.dart';

Widget document(String source, ValueChanged<Uri> openLink) => DmMarkdown(
      data: source,
      config: const DmMarkdownConfig(
        enableMermaid: true,
        frontMatter: DmFrontMatterMode.hidden,
      ),
      onLinkTap: (url, title) {
        final uri = Uri.tryParse(url);
        if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
          openLink(uri);
        }
      },
    );
```

- `DmMarkdownConfig` enables GFM, KaTeX, code highlighting and color chips by default. Set `enableMermaid` explicitly for [diagrams](duskmoon_mermaid_renderer.md). Choose `DmFrontMatterMode.render`, `hidden` or `disabled`. Handle links and images according to the host's content policy.
- Attach `DmMarkdownScrollController` via `controller`. Read `anchors` after layout and await `scrollToAnchor(slug)`. Handle a missing target.
- Use `DmMarkdownInput(initialValue: …, onChanged: …)` for an initial draft. For external edits own a `DmMarkdownInputController(text: …)`, pass it as `controller` and dispose it with the page. Use `wrapSelection`, `insertLink`, `insertCodeFence` or `insertMermaidDiagram` for toolbar actions. Observe `onTabChanged` for `DmMarkdownTab.write` and `.preview`. Localize `tabLabelWrite` and `tabLabelPreview`.
- For source code use the bounded [DmCodeEditor](duskmoon_code_engine.md) widget and its `EditorViewController`. A Markdown controller and an editor controller serve different documents.

## Wire a conversation

Use a bounded `DmChatView` for a timeline with composer. For read-only history set `showInput: false`. For a custom composer keep the timeline read-only and place `DmChatInput` below it. The app owns message IDs, transport, cancellation, retry and persistence.

```dart
import 'package:duskmoon_widgets/duskmoon_widgets.dart';
import 'package:flutter/material.dart';

DmChatMessage reply(String id, String text) => DmChatMessage(
      id: id,
      role: DmChatRole.assistant,
      blocks: [DmChatTextBlock(text: text)],
    );

Widget conversation({
  required List<DmChatMessage> messages,
  required DmChatSendCallback send,
  required bool streaming,
  required VoidCallback stop,
  required ValueChanged<DmChatMessage> retry,
}) =>
    DmChatView(
      messages: messages,
      onSend: send,
      isStreaming: streaming,
      onStop: stop,
      emptyBuilder: (_) => const Text('Start a conversation'),
      footerBuilder: (_, message) => message.status == DmChatMessageStatus.error
          ? DmButton(
              variant: DmButtonVariant.text,
              onPressed: streaming ? null : () => retry(message),
              child: const Text('Retry'),
            )
          : null,
    );
```

- Use unique stable IDs, `DmChatRole.user`, `.assistant` or `.system`, and a list of `DmChatBlock` values. Choose one of `text` or `stream` per `DmChatTextBlock`. Structured content supports `DmChatToolCallBlock`, `DmChatAttachmentBlock` and `DmChatCustomBlock`. Use `DmChatTheme` for chat-specific styling.
- `onSend(markdown, attachments)` receives text and completed attachments. The composer clears its text after invoking the callback. Save a retryable copy and update the timeline through `pending`, `streaming`, `complete` or `error`. In 2.5.1 the view declares `onRetry` but does not invoke it. Render a working retry action via `footerBuilder`.
- Connect `isStreaming` and `onStop` to the active request. Keep a stable stream across rebuilds. The default `DmChatSubmitShortcut.cmdEnter` uses Cmd/Ctrl+Enter to submit. In `.enter` mode Shift+Enter inserts a newline.
- For upload progress, own the attachment list and pass `pendingAttachments` and `onRemoveAttachment` to `DmChatInput`. Handle `onAttach` and run your upload logic. A `DmChatUploadAdapter` emits updated snapshots preserving IDs, ending with `done` or `error`. Connecting a parameter alone does not upload data. Test failed uploads and cancellation.

## Display a gamepad

Use `DmControllerView(style: …)` with `DmControllerStyle.xbox`, `.dualSense` or `.switchPro`, or the `DmXboxControllerView`, `DmPs5ControllerView` and `DmSwitchProControllerView` wrappers. Pass `pressedButtons` and update it from `onPressedChanged(button, pressed)`. Keep stick offsets and trigger values in the owner. Map by logical `DmControllerButton` positions so changing the shell preserves inputs.
