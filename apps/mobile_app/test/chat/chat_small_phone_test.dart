import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_fixed_line.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 6 and 12, on 320x568 with the bar of the shell under the
/// chat: room to read the answer, and the first question to start from whole.
void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeAllDates();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
    ChatDemoStore.instance.reset();
  });
  tearDown(() {
    PetDemoStore.instance
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset();
    ChatDemoStore.instance.reset();
  });

  Future<void> openChat(WidgetTester tester, {required double text, bool empty = false}) async {
    final pets = PetDemoStore.instance;
    pets.debugOwnerId = () => 'owner';
    pets.debugFetchRows = (_) async => [
          {'id': 'pet-cat', 'name': 'Nonno Gigi', 'species': 'Gatto', 'breed': ''},
        ];
    await tester.runAsync(pets.ensureHydrated);
    setPhone(tester, const Size(320, 568), text: text);
    await tester.pumpWidget(phoneApp(Scaffold(
      // The bar of the shell takes its room.
      bottomNavigationBar: const SizedBox(height: shellBarHeight),
      body: ChatConversationDetailPage(
        conversationId: 'c',
        noticeGate: (_) async => true,
        initialConversation: ChatConversationDetail(
          id: 'c',
          title: '',
          petId: 'pet-cat',
          petName: 'Nonno Gigi',
          statusLabel: '',
          messages: [
            if (!empty)
              ChatMessage(
                id: 'a',
                author: ChatMessageAuthor.assistant,
                text: 'Una risposta lunga. ' * 40,
                timeLabel: '10:00',
              ),
          ],
        ),
      ),
    )));
    await settle(tester);
  }

  testWidgets('a new chat: the first question to start from is whole over the field',
      (tester) async {
    await openChat(tester, text: 1, empty: true);
    final first = find.byIcon(Icons.north_west_rounded).first;
    final card = find.ancestor(of: first, matching: find.byType(InkWell)).first;
    expect(tester.getRect(card).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(ChatComposer)).top));
  });

  testWidgets('text at twice: the answer has room, the fixed line is whole, the name too',
      (tester) async {
    await openChat(tester, text: 2);
    final list = tester.getSize(find.byType(ListView));
    expect(list.height, greaterThanOrEqualTo(200));
    expect(wordsNotWhole(tester, find.byType(ChatFixedLine)), isEmpty);
    expect(tester.getRect(find.byType(ChatFixedLine)).bottom,
        lessThanOrEqualTo(568 - shellBarHeight));
    expect(wordsNotWhole(tester, find.text('Nonno Gigi')), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text at its size: the field of a new chat keeps its two rows', (tester) async {
    await openChat(tester, text: 1, empty: true);
    expect(
      tester.getTopLeft(find.byIcon(Icons.add_rounded)).dy,
      greaterThan(tester.getBottomLeft(find.byType(TextField)).dy),
    );
  });
}
