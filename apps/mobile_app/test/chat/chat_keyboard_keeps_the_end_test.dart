import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/data/chat_seed_data.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';

/// Owner's phone, 13/12/2026 (build 49): with the keyboard open the reply was there but out
/// of view. When the list gets shorter (the keyboard opens) and it was showing its last
/// message, it goes on showing it.
void main() {
  testWidgets('the keyboard opening keeps the last message in view', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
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
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    list.jumpTo(list.maxScrollExtent);
    await tester.pump();

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();

    expect(list.pixels, closeTo(list.maxScrollExtent, 1));
  });

  testWidgets('a list read from the middle is left where the owner put it', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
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
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    list.jumpTo(0);
    await tester.pump();

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();

    expect(list.pixels, 0);
  });
}
