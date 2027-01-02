import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_models.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_widgets.dart';
import 'package:vet_app_mobile/features/pets/data/pet_avatar_store.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/birthday/birthday_party.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pets_list_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_presence.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

final _dog = samplePets.firstWhere((pet) => pet.species == 'Cane');
final _store = PetAvatarStore.instance;
final _model = avatarModels[AvatarSpecies.dog]![2];

Widget _app(Widget home, {bool calm = false}) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: calm),
        child: child!,
      ),
      home: home,
    );

/// The animal never stops: the time is let go by hand.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

AvatarRunner _runner(WidgetTester tester) => tester.widget(find.byType(AvatarRunner));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _store.debugReset();
    PetDemoStore.instance.reset();
  });
  tearDown(() {
    PetDemoStore.instance
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset();
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> seed(int count) async {
    final pets = PetDemoStore.instance;
    final all = [for (var i = 0; i < count; i++) _dog.copyWith(id: 'dog-$i', name: 'Dog $i')];
    pets
      ..debugOwnerId = (() => 'owner')
      ..debugFetchRows = (_) async => [for (final pet in all) pets.petToRow(pet, 'owner')];
    for (final pet in all) {
      await _store.save(pet.id, PetAvatar(_model));
    }
  }

  testWidgets('the ring without an avatar, when it is hidden, and in Ricordi', (tester) async {
    Future<void> expectRing(PetProfile pet) async {
      await tester.pumpWidget(_app(Center(child: PetPresence(pet: pet, size: 108))));
      expect(find.byType(PetRingAvatar), findsOneWidget);
      expect(find.byType(AvatarRunner), findsNothing);
    }

    await expectRing(_dog);
    await _store.save(_dog.id, PetAvatar(_model, shown: false));
    await expectRing(_dog);
    await _store.save(_dog.id, PetAvatar(_model));
    await expectRing(_dog.copyWith(isMemorial: true));
    await expectRing(_dog.copyWith(species: 'Gatto'));
  });

  testWidgets('it takes the room of the ring, and stops when asked to', (tester) async {
    Widget page({bool calm = false}) =>
        _app(Center(child: PetPresence(pet: _dog, size: 108)), calm: calm);
    await tester.pumpWidget(page());
    final room = tester.getSize(find.byType(PetPresence));
    await _store.save(_dog.id, PetAvatar(_model));
    await tester.pump();
    expect(tester.getSize(find.byType(PetPresence)), room);
    expect(_runner(tester).moving, isTrue);
    await _store.setStill(true);
    await tester.pump();
    expect(_runner(tester).moving, isFalse);
    await _store.setStill(false);
    await tester.pumpWidget(page(calm: true));
    expect(_runner(tester).moving, isFalse);
  });

  testWidgets('Animali: up to three live, more stand still', (tester) async {
    phone(tester);
    for (final (count, moving) in [(3, true), (4, false)]) {
      PetDemoStore.instance.reset();
      await seed(count);
      await tester.pumpWidget(_app(PetsListPage(key: UniqueKey())));
      await _wait(tester);
      final runners = tester.widgetList<AvatarRunner>(find.byType(AvatarRunner, skipOffstage: false));
      expect(runners, isNotEmpty);
      expect(runners.every((runner) => runner.moving == moving), isTrue, reason: '$count');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('its page: whole in the sun, its face in the bar, and a touch opens its data',
      (tester) async {
    phone(tester);
    await _store.save(_dog.id, PetAvatar(_model));
    await tester.pumpWidget(_app(PetDetailPage(pet: _dog)));
    await _wait(tester);
    expect(find.byType(AvatarRunner), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await _wait(tester);
    expect(find.byType(AvatarRunner), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PetPresence),
        matching: find.byType(AvatarPortraitDisc),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(PetPresence));
    await _wait(tester);
    expect(find.byType(PetDataPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('its party: it is there, whole', (tester) async {
    phone(tester);
    await _store.save(_dog.id, PetAvatar(_model));
    await tester.pumpWidget(_app(BirthdayParty(pets: [_dog], now: DateTime(2026, 5, 20))));
    await _wait(tester);
    expect(find.byType(AvatarRunner), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
