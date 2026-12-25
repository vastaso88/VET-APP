import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/settings/data/layout_settings_store.dart';

import '../support/large_text.dart';

const _word = 'Acqua';

/// Round 54, col-est-accessibile 1: with the phone's text enlarged the question grew and
/// the answer did not. The two are one size, and grow once: the phone's text size and
/// «Testo della chat» together stay within the ceiling of the app.
void main() {
  setUpAll(loadRealFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ChatDemoStore.instance.reset();
  });
  tearDown(() async {
    ChatDemoStore.instance.reset();
    await _chatText(ChatTextSize.normal);
  });

  Future<(double question, double answer)> widths(
    WidgetTester tester,
    Size size,
    double text,
  ) async {
    setPhone(tester, size, text: text);
    await tester.pumpWidget(phoneApp(ChatConversationDetailPage(
      conversationId: 'c',
      noticeGate: (_) async => true,
      initialConversation: const ChatConversationDetail(
        id: 'c',
        title: 'Acqua del gatto',
        petName: 'Nonno Gigi',
        statusLabel: '',
        messages: [
          ChatMessage(
              id: 'q', author: ChatMessageAuthor.user, text: _word, timeLabel: '10:00'),
          ChatMessage(
              id: 'a',
              author: ChatMessageAuthor.assistant,
              text: '$_word\n12. $_word',
              timeLabel: '10:00'),
        ],
      ),
    )));
    await tester.pump();
    final words = find.text(_word, findRichText: true, skipOffstage: false);
    expect(words, findsNWidgets(3));
    final (question, answer) =
        (tester.getSize(words.at(0)).width, tester.getSize(words.at(1)).width);
    expect(wordsNotWhole(tester, find.text('12.')), isEmpty, reason: 'the number of a step');
    await tester.pumpWidget(const SizedBox());
    return (question, answer);
  }

  for (final (size, text) in const [
    (Size(320, 568), 2.0),
    (Size(390, 844), 2.0),
    (Size(390, 844), 1.0),
    (Size(768, 1024), 1.0),
  ]) {
    for (final choice in ChatTextSize.values) {
      testWidgets('answer and question are one size: ${size.width} px, text $text, ${choice.name}',
          (tester) async {
        await _chatText(choice);
        final (question, answer) = await widths(tester, size, text);
        expect(answer, closeTo(question, 0.5));
      });
    }
  }

  testWidgets('the answer grows with the phone, once and up to the ceiling', (tester) async {
    await _chatText(ChatTextSize.normal);
    final (_, plain) = await widths(tester, const Size(320, 568), 1);
    final (_, large) = await widths(tester, const Size(320, 568), 2);
    final (_, larger) = await widths(tester, const Size(320, 568), 3);
    expect(large, greaterThan(plain * 1.4));
    expect(larger, closeTo(large, 0.5));

    await _chatText(ChatTextSize.extraLarge);
    final (_, largest) = await widths(tester, const Size(320, 568), 3);
    expect(largest, greaterThan(large * 1.2), reason: 'the choice in Layout still counts');
    // 0,944: the factor of a 320 px screen.
    expect(largest, lessThanOrEqualTo(plain / 0.944 * maxSystemTextScale + 1));
  });
}

Future<void> _chatText(ChatTextSize size) => LayoutSettingsStore.instance
    .update(LayoutSettingsStore.instance.settings.copyWith(chatTextSize: size));
