import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_portrait_page.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/monitoring/data/weight_measurements_repository.dart';
import 'package:vet_app_mobile/features/monitoring/domain/body_condition.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_edit_page.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

Widget _app(Widget home) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );

PetProfile _pet({
  String species = 'Cane',
  String sex = 'Maschio',
  String breed = 'Meticcio / incrocio',
  String? microchip,
  bool? sterilized,
  String? bodyCondition,
  String? activity,
  String? coat,
  String? size,
}) {
  return PetProfile(
    id: 'p-$species',
    name: 'Thor',
    species: species,
    breed: breed,
    birthDateLabel: '14 mag 2020',
    sex: sex,
    weightLabel: '23 kg',
    medicalNote: '',
    healthBadge: '',
    nextVisitLabel: '',
    avatarEmoji: 'T',
    accentColor: Colors.white,
    identityColor: Colors.green,
    microchipNumber: microchip,
    isSterilized: sterilized,
    bodyCondition: bodyCondition,
    activityLevel: activity,
    coatColor: coat,
    dogSizeCategory: size,
  );
}

void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('Dati animale shows identity, physical traits and documents', (tester) async {
    _tallView(tester);
    final pet = _pet(
      microchip: '380260000123456',
      sterilized: true,
      bodyCondition: 'slightly_overweight',
      activity: 'active',
      coat: 'Nero e focato',
      size: 'Grande',
    );

    await tester.pumpWidget(_app(PetDataPage(petId: pet.id, initialPet: pet)));

    for (final text in [
      'Identità',
      'Salute',
      'Maschio',
      '14 mag 2020',
      'Grande',
      '23 kg',
      'Leggermente sovrappeso',
      'Attivo',
      'Nero e focato',
      '•••• 3456',
      'Sì',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Mancante'), findsNothing);
    expect(find.text('380 2600 0012 3456'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('pet-data-microchip')));
    await tester.pumpAndSettle();
    final full = find.byKey(const ValueKey('pet-data-microchip-full'));
    expect(tester.widget<SelectableText>(full).data, '380 2600 0012 3456');
    await tester.tap(find.text('Chiudi'));
    await tester.pumpAndSettle();
    expect(full, findsNothing);
    expect(find.text('380 2600 0012 3456'), findsNothing);
    expect(find.text('•••• 3456'), findsOneWidget);
  });

  testWidgets('Dati animale shows the corporatura of the latest weighing over the profile one',
      (tester) async {
    _tallView(tester);
    WeightMeasurementsRepository.resetForTest();
    final pet = _pet(bodyCondition: 'thin');
    final repository = WeightMeasurementsRepository(ownerIdResolver: () => 'owner-1');
    await tester.runAsync(() async {
      await repository.add(repository.create(
        petId: pet.id,
        measuredOn: DateTime(2026, 10, 1),
        weightKg: 23,
        bodyCondition: BodyCondition.overweight,
      ));
    });

    await tester.pumpWidget(_app(PetDataPage(petId: pet.id, initialPet: pet)));
    await tester.pumpAndSettle();

    expect(find.text('Sovrappeso'), findsOneWidget);
    expect(find.text('Magro'), findsNothing);
    WeightMeasurementsRepository.resetForTest();
  });

  testWidgets('pet data reuses the portrait editor and saves only current pet identity colour',
      (tester) async {
    _tallView(tester);
    SharedPreferences.setMockInitialValues({});
    final store = PetDemoStore.instance;
    store.reset();
    final pet = _pet(microchip: '380260000123456', coat: 'Nero').copyWith(
      identityColor: AppIdentityColors.green,
    );
    final other = _pet(species: 'Gatto').copyWith(identityColor: AppIdentityColors.blue);
    store.debugOwnerId = () => 'portrait-qa-owner';
    store.debugFetchRows = (_) async => [
      store.petToRow(pet, 'portrait-qa-owner'),
      store.petToRow(other, 'portrait-qa-owner'),
    ];
    addTearDown(() {
      store
        ..debugOwnerId = null
        ..debugFetchRows = null
        ..reset();
    });
    await tester.runAsync(store.ensureHydrated);
    await tester.pumpWidget(_app(PetDataPage(petId: pet.id, initialPet: pet)));
    await tester.pumpAndSettle();
    final entry = find.byKey(const ValueKey('pet-data-portrait'));
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(PetPortraitPage), findsOneWidget);
    // A profile update arriving while the colour route is open must survive.
    await tester.runAsync(() => store.upsert(store.byId(pet.id)!.copyWith(
      medicalNote: 'nota QA aggiornata',
    )));
    await tester.pumpAndSettle();
    final amber = find.widgetWithText(ChoiceChip, 'Ambra');
    await tester.ensureVisible(amber);
    await tester.tap(amber);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(PetDataPage), findsOneWidget);
    final updated = store.byId(pet.id)!;
    expect(updated.identityColor, AppIdentityColors.amber);
    expect(updated.species, pet.species);
    expect(updated.breed, pet.breed);
    expect(updated.microchipNumber, pet.microchipNumber);
    expect(updated.weightLabel, pet.weightLabel);
    expect(updated.coatColor, pet.coatColor);
    expect(updated.medicalNote, 'nota QA aggiornata');
    expect(store.byId(other.id)!.identityColor, AppIdentityColors.blue);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(PetPortraitPage), findsOneWidget);
    await tester.ensureVisible(find.text('Annulla'));
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(store.byId(pet.id)!.identityColor, AppIdentityColors.amber);
    expect(tester.takeException(), isNull);
  });

  testWidgets('memorial data stays read-only and has no portrait action', (tester) async {
    _tallView(tester);
    final pet = _pet().copyWith(isMemorial: true);
    await tester.pumpWidget(_app(PetDataPage(petId: pet.id, initialPet: pet)));
    expect(find.byKey(const ValueKey('pet-data-portrait')), findsNothing);
    expect(find.byKey(const ValueKey('pet-data-weight')), findsNothing);
    expect(find.byKey(const ValueKey('pet-data-conditions')), findsNothing);
  });

  testWidgets('a dog without microchip is flagged with a way to add it', (tester) async {
    _tallView(tester);
    final pet = _pet();

    await tester.pumpWidget(_app(PetDataPage(petId: pet.id, initialPet: pet)));

    expect(find.text('Mancante'), findsOneWidget);
    expect(find.text('Per i cani il microchip è obbligatorio.'), findsOneWidget);
    expect(find.text('Aggiungi microchip'), findsOneWidget);
  });

  testWidgets('a cat without microchip is not nagged; a fish has no microchip row', (tester) async {
    _tallView(tester);
    final cat = _pet(species: 'Gatto', breed: '');
    await tester.pumpWidget(_app(PetDataPage(key: UniqueKey(), petId: cat.id, initialPet: cat)));

    expect(find.text('Mancante'), findsNothing);
    expect(find.text('Aggiungi microchip'), findsNothing);
    expect(find.text('N. microchip'), findsOneWidget);
    expect(find.text('Taglia'), findsNothing, reason: 'size is for dogs only');

    final fish = _pet(species: 'Pesce', breed: '');
    await tester.pumpWidget(_app(PetDataPage(key: UniqueKey(), petId: fish.id, initialPet: fish)));

    expect(find.text('N. microchip'), findsNothing);
    expect(find.text('Corporatura'), findsNothing);
    expect(find.text('Sesso'), findsNothing);
  });

  testWidgets('the summary row on the pet page shows sex, weight and neutering', (tester) async {
    final pet = _pet(sterilized: true);

    await tester.pumpWidget(_app(Scaffold(body: PetDataSummaryRow(pet: pet))));

    expect(find.textContaining('Dati animale · Maschio · 23 kg · sterilizzato'), findsOneWidget);
  });

  testWidgets('an unknown sex is left out of the summary row (it read as "data unknown")',
      (tester) async {
    final pet = _pet(sex: 'Sconosciuto');

    await tester.pumpWidget(_app(Scaffold(body: PetDataSummaryRow(pet: pet))));

    expect(find.text('Dati animale · 23 kg'), findsOneWidget);
    expect(find.textContaining('Sconosciuto'), findsNothing);
  });

  testWidgets('editing a pet saved with "Femmina sterilizzata" shows Femmina and the switch on',
      (tester) async {
    _tallView(tester);
    // What the app now makes of an old row (see PetDemoStore.petFromRow) — and
    // what a pet still held in memory with the old value is shown as.
    final pet = _pet(species: 'Gatto', sex: 'Femmina sterilizzata', breed: '');

    await tester.pumpWidget(_app(PetEditPage(pet: pet)));
    await tester.pumpAndSettle();

    final segments = tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>));
    expect(segments.selected, {'Femmina'});
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}