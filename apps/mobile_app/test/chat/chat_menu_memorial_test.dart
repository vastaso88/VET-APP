import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_conversation_menu.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// An animal in Ricordi gets no AI summary for the vet: the server refuses it (409).
void main() {
  final pet = samplePets.first;

  Future<void> openMenu(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(
        body: ChatConversationMenuButton(
          conversationId: 'c1',
          title: 'Una chat',
          petName: pet.name,
        ),
      ),
    ));
    await tester.tap(find.byType(ChatConversationMenuButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a living animal: the summary is offered', (tester) async {
    final store = PetDemoStore.instance..reset();
    addTearDown(store.reset);
    await store.upsert(pet);
    await openMenu(tester);
    expect(find.text(lookupAppLocalizations(const Locale('it')).chatMenuSummary), findsOneWidget);
  });

  testWidgets('an animal in Ricordi: no summary', (tester) async {
    final store = PetDemoStore.instance..reset();
    addTearDown(store.reset);
    await store.upsert(pet.copyWith(isMemorial: true));
    await openMenu(tester);
    expect(find.text(lookupAppLocalizations(const Locale('it')).chatMenuSummary), findsNothing);
    expect(find.text(lookupAppLocalizations(const Locale('it')).chatMenuExport), findsOneWidget);
  });
}
