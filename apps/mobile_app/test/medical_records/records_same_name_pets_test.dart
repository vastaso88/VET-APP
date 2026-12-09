import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/record_category_page.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pet_medical_records_tab.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

/// Two pets may have the same name: each one's records tab and category pages
/// show only its own records (matched by `pet_id`, not by name), and every save
/// path (the upload page, «Sì, registra» from a reminder) stores the record on
/// the pet it was made for. The name is used only for a record without an id.

PetProfile _pet(String id, Color color) => PetProfile(
      id: id,
      name: 'Luna',
      species: 'Cane',
      breed: 'Meticcio',
      birthDateLabel: '',
      sex: 'Femmina',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'L',
      accentColor: Colors.white,
      identityColor: color,
    );

final _petA = _pet('records-same-name-a', Colors.brown);
final _petB = _pet('records-same-name-b', Colors.teal);

const _ofA = 'Vaccino della prima Luna';
const _ofB = 'Vaccino della seconda Luna';
const _withoutId = 'Vaccino senza id';
const _titles = [_ofA, _ofB, _withoutId];

MedicalRecordEntry _record(String id, String title, String? petId) => MedicalRecordEntry(
      id: id,
      petName: 'Luna',
      petId: petId,
      title: title,
      subtitle: '',
      meta: '',
      badge: '',
      detailSource: '',
      createdAt: '',
      category: RecordCategory.vaccine,
      eventDate: DateTime(2026, 10, 1),
      timeline: const [],
    );

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

Set<String> _shown() =>
    {for (final title in _titles) if (find.text(title).evaluate().isNotEmpty) title};

Iterable<MedicalRecordEntry> _previewOfLuna() =>
    MedicalRecordsRepository.previewRecords.where((record) => record.petName == 'Luna');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // The preview list is shared by every test of the run: leave it as found.
  tearDown(() async {
    for (final record in _previewOfLuna().toList()) {
      await MedicalRecordsRepository().deleteRecord(record.id);
    }
  });

  test('a record with an id belongs only to the pet with that id', () {
    expect(recordIsOfPet(_record('x', _ofA, _petA.id), _petA), isTrue);
    expect(recordIsOfPet(_record('x', _ofA, _petA.id), _petB), isFalse);
    // No id (an old row or a demo entry): the name stands in.
    expect(recordIsOfPet(_record('x', _withoutId, null), _petA), isTrue);
    expect(recordIsOfPet(_record('x', _withoutId, null), _petB), isTrue);
  });

  test('the pet id is read from the row and kept by every edit', () {
    final row = medicalRecordFromRow({
      'id': 'row-1',
      'pet_id': _petB.id,
      'pet_name': 'Luna',
      'title': _ofB,
      'event_type': 'vaccine',
      'event_date': '2026-10-01',
      'created_at': '2026-10-01T10:00:00Z',
    });
    expect(row.petId, _petB.id);
    expect(row.copyWith(title: 'Rinominato').petId, _petB.id);
    expect(row.copyWith(category: RecordCategory.exam).petId, _petB.id);
  });

  test('a save goes to the pet of the record\'s id, never to the first with the name', () async {
    final store = PetDemoStore.instance;
    await store.upsert(_petA);
    await store.upsert(_petB);
    addTearDown(() async {
      await store.delete(_petA.id);
      await store.delete(_petB.id);
    });
    // By name the store finds one of the two Lune: the bug's source.
    final byName = store.byName('Luna')!.id;
    final other = byName == _petA.id ? _petB.id : _petA.id;

    expect(resolveRecordPetId(_record('x', _ofB, other), store), other);
    expect(resolveRecordPetId(_record('x', _ofB, byName), store), byName);
    // Only a record without an id falls back to the name.
    expect(resolveRecordPetId(_record('x', _withoutId, null), store), byName);
  });

  testWidgets('each pet\'s tab and category page show only that pet\'s records', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1600);
    addTearDown(tester.view.reset);

    final repository = MedicalRecordsRepository();
    for (final record in [
      _record('records-same-name-1', _ofA, _petA.id),
      _record('records-same-name-2', _ofB, _petB.id),
      _record('records-same-name-3', _withoutId, null),
    ]) {
      await repository.saveRecord(record);
    }

    Future<Set<String>> inCategory(PetProfile pet) async {
      await tester.pumpWidget(
        _app(RecordCategoryPage(pet: pet, category: RecordCategory.vaccine, repository: repository)),
      );
      await tester.pumpAndSettle();
      final shown = _shown();
      await tester.pumpWidget(const SizedBox());
      return shown;
    }

    expect(await inCategory(_petA), {_ofA, _withoutId});
    expect(await inCategory(_petB), {_ofB, _withoutId});

    // The tab counts the same entries, and opens the same list from its tile.
    for (final (pet, own) in [(_petA, _ofA), (_petB, _ofB)]) {
      await tester.pumpWidget(
        _app(Scaffold(body: PetMedicalRecordsTab(pet: pet, repository: repository))),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 registrati'), findsOneWidget); // vaccines: own + the one without id
      await tester.tap(find.text('Vaccini'));
      await tester.pumpAndSettle();
      expect(_shown(), {own, _withoutId});
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('an entry added from the second Luna\'s tab is saved on her', (tester) async {
    await tester.pumpWidget(
      _app(Scaffold(body: PetMedicalRecordsTab(pet: _petB, repository: MedicalRecordsRepository()))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aggiungi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vaccino'));
    await tester.pumpAndSettle();
    // The one-time notice about documents, shown on the first upload.
    if (find.text('Ho capito').evaluate().isNotEmpty) {
      await tester.tap(find.text('Ho capito'));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField).first, _ofB);
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();

    final saved = _previewOfLuna().singleWhere((record) => record.title == _ofB);
    expect(saved.petId, _petB.id);
    expect(recordIsOfPet(saved, _petA), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  test('«Sì, registra» on the second Luna\'s reminder saves the record on her', () async {
    final reminder = ReminderEntry(
      id: 'records-same-name-reminder',
      petName: 'Luna',
      petId: _petB.id,
      title: _ofB,
      kind: EventKind.spot,
      dueAt: DateTime(2026, 10, 21, 9),
      category: ReminderCategory.vaccine,
    );
    final reminders = RemindersRepository();
    await reminders.saveReminder(reminder);
    addTearDown(() => reminders.deleteReminder(reminder.id));

    final record = await ReminderCompletionService(now: () => DateTime(2026, 10, 21, 12))
        .confirmDone(reminder, category: ReminderCategory.vaccine, eventDate: DateTime(2026, 10, 21));

    expect(record!.petId, _petB.id);
    final stored = _previewOfLuna().singleWhere((entry) => entry.id == record.id);
    expect(stored.petId, _petB.id);
    expect(recordIsOfPet(stored, _petA), isFalse);
    expect(recordIsOfPet(stored, _petB), isTrue);
  });
}
