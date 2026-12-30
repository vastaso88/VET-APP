import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_fixed_line.dart';

import '../design_system/real_fonts.dart';

/// Owner's phone, 21/12/2026: «invio la domanda e vedo il riquadro vuoto, tanto spazio sotto e
/// poi la tastiera». With the keyboard open, a sent question is in the list at once, above
/// the keyboard, with the typing indicator, and nothing empty sits between the chat and the
/// keyboard.
void main() {
  setUpAll(loadBundledAppFonts);

  for (final phone in const {
    'small 360x640': (Size(360, 640), 260.0, 225.0),
    'normal 411x800': (Size(411, 800), 300.0, 345.0),
  }.entries) {
    testWidgets(
        'a sent question shows at once above the keyboard, ${phone.key}',
        (tester) async {
      final (size, keyboard, minList) = phone.value;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      ChatDemoStore.instance.reset();
      final c = ChatDemoStore.instance
          .startConversation(petId: 'p1', petName: 'Luna');
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: ChatConversationDetailPage(
            conversationId: c.id, initialConversation: c),
      ));
      await tester.pump();
      await tester.pump();
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Come sta Luna?');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final keyboardTop = size.height - keyboard;
      final list = tester.getRect(find.byType(ListView));
      final question = tester.getRect(find.text('Come sta Luna?'));
      final typing = tester.getRect(find.byType(ChatTypingBubble));
      final composer = tester.getRect(find.byType(ChatComposer));
      final line = tester.getRect(find.byType(ChatFixedLine));

      // The question and the indicator are inside the list's visible part.
      expect(question.top, greaterThanOrEqualTo(list.top));
      expect(typing.bottom, lessThanOrEqualTo(list.bottom + 0.5));
      // The list gets most of what the keyboard leaves (owner, 21/12: 134 of 380 px before).
      expect(list.height, greaterThanOrEqualTo(minList));
      // Nothing between the list, the writing field and the keyboard.
      expect(list.bottom, closeTo(composer.top, 1));
      expect(line.bottom, lessThanOrEqualTo(keyboardTop));
      expect(keyboardTop - line.bottom, lessThan(16));

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
    });
  }
}
