import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/app/shell/home_shell_page.dart';
import 'package:vet_app_mobile/app/splash/birthday_opening.dart';
import 'package:vet_app_mobile/app/splash/opening_screen.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/birthday/birthday_party.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

const _months = [
  'gen', 'feb', 'mar', 'apr', 'mag', 'giu', 'lug', 'ago', 'set', 'ott', 'nov', 'dic', //
];

/// 30 Dec: the party landed on a Home the owner was already using.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => PetDemoStore.instance.reset());

  Future<void> have(DateTime birth) async {
    final store = PetDemoStore.instance..reset();
    final pet = PetProfile(
      id: 'moka',
      name: 'Moka',
      species: 'Cane',
      breed: 'Meticcio',
      birthDateLabel: '${birth.day} ${_months[birth.month - 1]} 2020',
      sex: 'Femmina',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'M',
      accentColor: PetDemoStore.optionForSpecies('Cane').accentColor,
      identityColor: AppIdentityColors.palette.first,
    );
    store
      ..debugOwnerId = (() => 'owner')
      ..debugFetchRows = ((_) async => [store.petToRow(pet, 'owner')]);
    await store.ensureHydrated();
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      navigatorKey: AppRouter.navigatorKey,
      onGenerateRoute: AppRouter.onGenerateRoute,
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const HomeShellPage(),
    ));
  }

  testWidgets('on a birthday the opening screen stays until the party, and then goes',
      (tester) async {
    await have(DateTime.now());
    await BirthdayOpening.look();
    await open(tester);
    expect(find.byType(OpeningScreen), findsOneWidget);
    // Nothing of the Home answers under it.
    expect(find.byType(OpeningScreen).hitTestable(), findsNothing);

    var party = false;
    for (var i = 0; i < 100 && find.byType(OpeningScreen).evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      party = party || find.byType(BirthdayParty).evaluate().isNotEmpty;
    }
    expect(find.byType(OpeningScreen), findsNothing);
    expect(party, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('ready too late, the party is left for the next opening', (tester) async {
    BirthdayOpening.debugLongest = const Duration(milliseconds: 1);
    addTearDown(() => BirthdayOpening.debugLongest = null);
    await have(DateTime.now());
    await BirthdayOpening.look();
    await open(tester);
    expect(find.byType(OpeningScreen), findsOneWidget);
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(BirthdayParty), findsNothing);
    }
    expect(find.byType(OpeningScreen), findsNothing);
    expect(await birthdaysToGreet(DateTime.now()), hasLength(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('on every other day it is not there', (tester) async {
    await have(DateTime.now().add(const Duration(days: 40)));
    await BirthdayOpening.look();
    await open(tester);
    expect(find.byType(OpeningScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });
}
