import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/marketplace/domain/marketplace_listing.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/create_listing_page.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_edit_page.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/widgets/unsaved_guard.dart';

const _question = 'Uscire senza salvare?';

/// What Android's back does (the shell passes it on with maybePop).
Future<void> _back(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, Widget page) async {
  tester.view
    ..physicalSize = const Size(400, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('it'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () =>
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
          child: const Text('apri'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('apri'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('new reminder: nothing written, it just leaves', (tester) async {
    await _open(tester, const ReminderCreatePage(petName: 'Furia'));
    expect(find.byType(ReminderCreatePage), findsOneWidget);
    await _back(tester);
    expect(find.text(_question), findsNothing);
    expect(find.byType(ReminderCreatePage), findsNothing);
  });

  testWidgets('new reminder: with a title it asks; staying keeps it, leaving leaves',
      (tester) async {
    await _open(tester, const ReminderCreatePage(petName: 'Furia'));
    await tester.enterText(find.byType(TextField).first, 'Controllo unghie');
    // The arrow.
    await tester.tap(find.byTooltip('Indietro'));
    await tester.pumpAndSettle();
    expect(find.text(_question), findsOneWidget);
    await tester.tap(find.text('Resta'));
    await tester.pumpAndSettle();
    expect(find.text('Controllo unghie'), findsOneWidget);
    // Android's back.
    await _back(tester);
    expect(find.text(_question), findsOneWidget);
    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderCreatePage), findsNothing);
  });

  testWidgets('new animal: a species chosen is enough to ask', (tester) async {
    await _open(tester, const PetCreatePage());
    await _back(tester);
    expect(find.byType(PetCreatePage), findsNothing);

    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cane'));
    await tester.pumpAndSettle();
    await _back(tester);
    expect(find.text(_question), findsOneWidget);
    await tester.tap(find.text('Resta'));
    await tester.pumpAndSettle();
    expect(find.byType(PetCreatePage), findsOneWidget);
  });

  testWidgets('changing an animal, a reminder or an ad: untouched, it just leaves',
      (tester) async {
    final now = DateTime(2026, 12, 25, 9);
    for (final page in <Widget>[
      for (final pet in samplePets) PetEditPage(pet: pet),
      ReminderEditPage(
        reminder: ReminderEntry(
          id: 'r',
          petId: samplePets.first.id,
          petName: samplePets.first.name,
          title: 'Controllo unghie',
          kind: EventKind.values.first,
          dueAt: now,
          note: 'Con calma',
        ),
      ),
      CreateListingPage(
        currentOwnerId: 'io',
        existing: MarketplaceListing(
          id: 'l',
          ownerId: 'io',
          title: 'Gabbia',
          description: 'Come nuova',
          category: ListingCategory.values.first,
          condition: ListingCondition.good,
          priceCents: 1250,
          species: const [ListingSpecies.dog],
          location: const Coordinates(latitude: 45, longitude: 9),
          createdAt: now,
          updatedAt: now,
        ),
      ),
    ]) {
      await _open(tester, page);
      expect(find.byWidget(page), findsOneWidget);
      await _back(tester);
      expect(find.text(_question), findsNothing, reason: '$page');
      expect(find.byWidget(page), findsNothing, reason: '$page');
    }
  });

  testWidgets('the bar at the bottom knows which tab has something written', (tester) async {
    final written = TextEditingController();
    addTearDown(written.dispose);
    final one = GlobalKey<NavigatorState>(), two = GlobalKey<NavigatorState>();
    Widget tab(GlobalKey<NavigatorState> key, Widget page) => Expanded(
          child: Navigator(
            key: key,
            onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => page),
          ),
        );
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Column(
        children: [
          tab(one, UnsavedGuard(child: Material(child: TextField(controller: written)))),
          tab(two, const Material(child: Text('altro'))),
        ],
      ),
    ));
    await tester.pump();
    expect(UnsavedGuard.dirtyIn(one.currentState), isFalse);
    expect(await UnsavedGuard.confirmIn(one.currentState), isTrue);

    written.text = 'bozza';
    expect(UnsavedGuard.dirtyIn(one.currentState), isTrue);
    expect(UnsavedGuard.dirtyIn(two.currentState), isFalse);

    final answer = UnsavedGuard.confirmIn(one.currentState);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resta'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);

    // The page gone, nothing is left to ask about.
    await tester.pumpWidget(const SizedBox());
    expect(UnsavedGuard.dirtyIn(one.currentState), isFalse);
  });
}
