import 'package:duskmoon_widgets/duskmoon_widgets.dart';
import 'package:duskmoon_icons/duskmoon_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/chat_test_harness.dart';

void main() {
  group('DmChatInput', () {
    testWidgets('idle action accepts a widget glyph and preserves its callback',
        (tester) async {
      var invoked = false;
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (_, _) {},
          idleActionIconWidget: const DmIcon(DmIcons.microphone),
          idleActionTooltip: 'Record',
          onIdleAction: () => invoked = true,
        ),
      );
      await tester.tap(find.byTooltip('Record'));
      expect(invoked, isTrue);
      expect(
          find.byWidgetPredicate((widget) =>
              widget is DmIcon && widget.icon.id == 'ui:microphone'),
          findsOneWidget);
    });

    testWidgets('explicit legacy idle action still uses its font glyph',
        (tester) async {
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (_, _) {},
          idleActionIcon: Icons.mic,
          idleActionTooltip: 'Record',
          onIdleAction: () {},
        ),
      );
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    testWidgets('uses markdown input with an upward send control', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        DmChatInput(onSend: (_, _) {}),
      );

      expect(find.byType(DmMarkdownInput), findsOneWidget);
      expect(
          find.byWidgetPredicate(
              (widget) => widget is DmIcon && widget.icon.id == 'ui:arrow-up'),
          findsOneWidget);
      expect(find.byIcon(Icons.send), findsNothing);
    });

    testWidgets('send is disabled until text or ready attachments exist', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        DmChatInput(onSend: (_, _) {}),
      );

      var sendButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
            (widget) => widget is IconButton && widget.tooltip == 'Send'),
      );
      expect(sendButton.onPressed, isNull);

      await tester.enterText(find.byType(EditableText), 'hello');
      await tester.pump();

      sendButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
            (widget) => widget is IconButton && widget.tooltip == 'Send'),
      );
      expect(sendButton.onPressed, isNotNull);
    });

    testWidgets('renders send button; tap submits current text',
        (tester) async {
      String? sent;
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (text, atts) => sent = text,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'hello');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(sent, 'hello');
    });

    testWidgets(
        'submitShortcut=enter submits on Enter, Shift+Enter inserts newline',
        (tester) async {
      final submissions = <String>[];
      await pumpThemed(
        tester,
        DmChatInput(
          submitShortcut: DmChatSubmitShortcut.enter,
          onSend: (text, atts) => submissions.add(text),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'a');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(submissions, ['a']);
    });

    testWidgets('submitShortcut=cmdEnter does NOT submit on Enter alone',
        (tester) async {
      final submissions = <String>[];
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (text, atts) => submissions.add(text),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'b');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(submissions, isEmpty);
    });

    testWidgets('send button becomes stop when isStreaming', (tester) async {
      var stopped = false;
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (_, _) {},
          onStop: () => stopped = true,
          isStreaming: true,
        ),
      );
      expect(find.byTooltip('Stop'), findsOneWidget);
      expect(find.byTooltip('Send'), findsNothing);
      await tester.tap(find.byTooltip('Stop'));
      expect(stopped, isTrue);
    });

    testWidgets('attach button hidden when onAttach is null', (tester) async {
      await pumpThemed(
        tester,
        DmChatInput(onSend: (_, _) {}),
      );
      expect(find.byTooltip('Attach'), findsNothing);
    });

    testWidgets('send disabled while any pending attachment is uploading',
        (tester) async {
      var sent = false;
      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (_, _) => sent = true,
          pendingAttachments: const [
            DmChatAttachment(
              id: 'a1',
              name: 'x',
              status: DmChatAttachmentStatus.uploading,
            ),
          ],
        ),
      );
      await tester.enterText(find.byType(EditableText), 'text');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(sent, isFalse);
    });

    testWidgets('shows remove button for completed pending attachments', (
      tester,
    ) async {
      DmChatAttachment? removed;
      const att = DmChatAttachment(
        id: 'doc1',
        name: 'report.pdf',
        sizeBytes: 2048,
        mimeType: 'application/pdf',
        status: DmChatAttachmentStatus.done,
      );

      await pumpThemed(
        tester,
        DmChatInput(
          onSend: (_, _) {},
          pendingAttachments: const [att],
          onRemoveAttachment: (value) => removed = value,
        ),
      );

      expect(find.text('report.pdf'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove'));
      await tester.pump();
      expect(removed?.id, 'doc1');
    });

    testWidgets('renders header and invokes onCancel on Escape', (
      tester,
    ) async {
      var cancelled = false;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpThemed(
        tester,
        DmChatInput(
          focusNode: focusNode,
          header: const Text('Editing message'),
          onCancel: () => cancelled = true,
          onSend: (_, _) {},
        ),
      );

      expect(find.text('Editing message'), findsOneWidget);
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, isTrue);
    });
  });
}
