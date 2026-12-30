import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/data/chat_seed_data.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';

/// Emulator, 25 Dec: the keyboard opened, the field moved into the row of the buttons as a new
/// field, and the old one closed the keyboard: nobody could write in the chat.
void main() {
  testWidgets('the keyboard opens, stays open and what is written arrives', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    ChatDemoStore.instance.reset();
    await tester.pumpWidget(
      MaterialApp(
        home: ChatConversationDetailPage(
          conversationId: ChatSeedData.detail.id,
          initialConversation: ChatSeedData.detail,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue, reason: 'closed by the app itself');
    expect(tester.testTextInput.hasAnyClients, isTrue);

    // Straight to the open keyboard: tester.enterText would open it again by itself.
    tester.testTextInput.enterText('Mangia poco');
    await tester.pumpAndSettle();
    expect(find.text('Mangia poco'), findsOneWidget);

    // Closed by the owner: the text is still there.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.text('Mangia poco'), findsOneWidget);
  });
}
