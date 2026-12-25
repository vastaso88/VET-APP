import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/medical_records/domain/record_category.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_completion_sheet.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

final _now = DateTime(2026, 10, 21, 12);

ReminderEntry _reminder(String id, {String pet = 'Moka', ReminderCategory? category}) => ReminderEntry(
      id: id,
      petName: pet,
      title: 'Richiamo vaccinale',
      kind: EventKind.spot,
      dueAt: DateTime(2026, 10, 20, 9),
      category: category,
    );

PetProfile _fish() => const PetProfile(
      id: 'fish-1',
      name: 'Nemo',
      species: 'Pesce',
      breed: '',
      birthDateLabel: '',
      sex: '',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'N',
      accentColor: Colors.white,
      identityColor: Colors.blue,
    );

Future<bool?> _open(WidgetTester tester, ReminderEntry reminder) async {
  bool? handled;
  await tester.pumpWidget(
    MaterialApp(
      scaffoldMessengerKey: AppRouter.scaffoldMessengerKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => handled = await askToCompleteReminder(
                context,
                reminder,
                service: ReminderCompletionService(now: () => _now),
                now: () => _now,
                alertsCanRing: (_) async => true,
              ),
              child: const Text('apri'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('apri'));
  await tester.pumpAndSettle();
  return handled;
}

List<MedicalRecordEntry> _recordsOf(String id) =>
    MedicalRecordsRepository.previewRecords.where((r) => r.id.startsWith('reminder-$id-')).toList();

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('"Sì, registra" writes the entry with the reminder\'s category and says so',
      (tester) async {
    final reminder = _reminder('sheet-yes', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    expect(find.text('Fatto?'), findsOneWidget);
    expect(find.text('Registralo nello storico di Moka.'), findsOneWidget);
    expect(find.text('Sì, registra'), findsOneWidget);
    expect(find.text('Rimanda'), findsOneWidget);
    expect(find.text('Non fatto'), findsOneWidget);
    // The real date is proposed (the due day) and the title comes from the reminder.
    expect(find.text('20/10/2026'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Richiamo vaccinale'), findsOneWidget);

    await tester.tap(find.text('Sì, registra'));
    await tester.pumpAndSettle();

    final record = _recordsOf('sheet-yes').single;
    expect(record.category, RecordCategory.vaccine);
    expect(record.title, 'Richiamo vaccinale');
    expect(record.eventDate, DateTime(2026, 10, 20));
    expect(find.text('Registrato nello storico di Moka.'), findsOneWidget);
  });

  testWidgets('«Annulla» after «Fatto» puts the reminder back and takes the entry away',
      (tester) async {
    final reminder = _reminder('sheet-undo', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);
    await tester.tap(find.text('Sì, registra'));
    await tester.pumpAndSettle();
    Future<ReminderEntry> saved() async => (await RemindersRepository().loadReminders())
        .singleWhere((item) => item.id == 'sheet-undo');
    expect((await saved()).isDone, isTrue);
    expect(_recordsOf('sheet-undo'), hasLength(1));

    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();

    expect((await saved()).isDone, isFalse);
    expect((await saved()).dueAt, reminder.dueAt);
    expect(_recordsOf('sheet-undo'), isEmpty);
  });

  testWidgets('the owner can change the category and the type before saving', (tester) async {
    final reminder = _reminder('sheet-edit', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.widgetWithText(ChoiceChip, 'Esame'));
    await tapVisible(find.widgetWithText(ChoiceChip, 'Analisi del sangue'));
    await tapVisible(find.text('Sì, registra'));

    final record = _recordsOf('sheet-edit').single;
    expect(record.category, RecordCategory.exam);
    expect(record.subtype, 'blood');
  });

  // Collaudo giro 54: «Quando è successo» took a day still to come.
  testWidgets('a day in the future is refused, today is not', (tester) async {
    final reminder = _reminder('sheet-future', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    String day(DateTime date) =>
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final tomorrow = day(DateTime(_now.year, _now.month, _now.day + 1));
    await tester.enterText(find.widgetWithText(TextField, '20/10/2026'), tomorrow);
    await tester.pump();
    await tester.ensureVisible(find.text('Sì, registra'));
    await tester.tap(find.text('Sì, registra'));
    await tester.pumpAndSettle();
    expect(find.text('La data non può essere nel futuro.'), findsOneWidget);
    expect(_recordsOf('sheet-future'), isEmpty);

    await tester.enterText(find.widgetWithText(TextField, tomorrow), day(_now));
    await tester.pump();
    await tester.ensureVisible(find.text('Sì, registra'));
    await tester.tap(find.text('Sì, registra'));
    await tester.pumpAndSettle();
    expect(_recordsOf('sheet-future').single.eventDate, DateTime(_now.year, _now.month, _now.day));
  });

  testWidgets('"Non fatto" creates no entry', (tester) async {
    final reminder = _reminder('sheet-no', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    await tester.tap(find.text('Non fatto'));
    await tester.pumpAndSettle();

    expect(_recordsOf('sheet-no'), isEmpty);
    expect(find.text('Segnato come non fatto.'), findsOneWidget);
  });

  // Collaudo giro 2: "Non fatto" on a course starting the next day took the
  // whole course away.
  testWidgets('"Non fatto" on a course not ended yet keeps the course and says it goes on',
      (tester) async {
    final course = ReminderEntry(
      id: 'sheet-no-course',
      petName: 'Dante',
      title: 'Compressa antiparassitaria',
      kind: EventKind.course,
      dueAt: DateTime(2026, 10, 22, 8),
      courseDurationDays: 6,
      category: ReminderCategory.therapy,
    );
    final repository = RemindersRepository();
    await repository.saveReminder(course);
    await _open(tester, course);

    // The therapy types make the sheet taller: bring the button into view.
    await tester.ensureVisible(find.text('Non fatto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Non fatto'));
    await tester.pumpAndSettle();

    expect(_recordsOf('sheet-no-course'), isEmpty);
    expect(find.text('Il ciclo continua: i giorni che restano sono ancora in programma.'),
        findsOneWidget);
    final stored = (await repository.loadReminders()).firstWhere((r) => r.id == 'sheet-no-course');
    expect(stored.isDone, isFalse);
    expect(stored.dueAt, DateTime(2026, 10, 22, 8));
  });

  group('a course under way', () {
    ReminderEntry course(String id) => ReminderEntry(
          id: id,
          petName: 'Dante',
          title: 'Antibiotico',
          kind: EventKind.course,
          dueAt: DateTime(2026, 10, 21, 8),
          courseDurationDays: 4,
          doseTimes: const ['08:00', '20:00'],
          category: ReminderCategory.therapy,
        );

    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<ReminderEntry> stored(String id) async =>
        (await RemindersRepository().loadReminders()).firstWhere((r) => r.id == id);

    testWidgets('«Sì, registra» records today and says the course goes on', (tester) async {
      await RemindersRepository().saveReminder(course('sheet-cure'));
      await _open(tester, course('sheet-cure'));
      expect(find.text('21/10/2026'), findsOneWidget);

      await tapVisible(tester, find.text('Sì, registra'));

      expect(_recordsOf('sheet-cure').single.eventDate, DateTime(2026, 10, 21));
      expect((await stored('sheet-cure')).isDone, isFalse);
      expect(
          find.text('Registrato nello storico di Dante. '
              'Il ciclo continua: i giorni che restano sono ancora in programma.'),
          findsOneWidget);
    });

    testWidgets('«Concludi il ciclo» says how many days go, and only ends it when confirmed',
        (tester) async {
      await RemindersRepository().saveReminder(course('sheet-end'));
      await _open(tester, course('sheet-end'));

      await tapVisible(tester, find.text('Concludi il ciclo'));
      expect(find.text('Dopo oggi restano 3 giorni: non suoneranno più.'), findsOneWidget);
      await tapVisible(tester, find.text('Annulla'));
      expect(find.text('Fatto?'), findsOneWidget);
      expect((await stored('sheet-end')).isDone, isFalse);

      await tapVisible(tester, find.text('Concludi il ciclo'));
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Concludi il ciclo'));
      expect(find.text('Fatto?'), findsNothing);
      expect(find.text('Ciclo concluso.'), findsOneWidget);
      expect((await stored('sheet-end')).isDone, isTrue);
      expect(_recordsOf('sheet-end'), isEmpty);
    });
  });

  testWidgets('"Rimanda" asks when, says when, creates no entry and leaves the reminder open',
      (tester) async {
    final reminder = _reminder('sheet-later', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    await tester.tap(find.text('Rimanda'));
    await tester.pumpAndSettle();
    expect(find.text('Quando vuoi che te lo ricordi?'), findsOneWidget);
    expect(await ReminderCompletionService().postponedUntil(reminder), isNull);

    await tester.tap(find.text('Domani mattina'));
    await tester.pumpAndSettle();

    // Both the choice and "Fatto?" are closed.
    expect(find.text('Quando vuoi che te lo ricordi?'), findsNothing);
    expect(find.text('Fatto?'), findsNothing);
    expect(find.text('Te lo ricordo: gio 22 ott, 09:00.'), findsOneWidget);
    expect(await ReminderCompletionService().postponedUntil(reminder), DateTime(2026, 10, 22, 9));

    expect(_recordsOf('sheet-later'), isEmpty);
    final stored = (await RemindersRepository().loadReminders()).firstWhere((r) => r.id == 'sheet-later');
    expect(stored.isDone, isFalse);
    expect(stored.dueAt, reminder.dueAt);
  });

  testWidgets('"Rimanda" closed without choosing goes back to "Fatto?", nothing postponed',
      (tester) async {
    final reminder = _reminder('sheet-second-thoughts', category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);
    await tester.enterText(find.widgetWithText(TextField, 'Richiamo vaccinale'), 'Trivalente');

    await tester.tap(find.text('Rimanda'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Quando vuoi che te lo ricordi?'), findsNothing);
    expect(find.text('Fatto?'), findsOneWidget);
    // What was typed is still there.
    expect(find.widgetWithText(TextField, 'Trivalente'), findsOneWidget);
    expect(await ReminderCompletionService().postponedUntil(reminder), isNull);
  });

  testWidgets('a non-clinical reminder only asks to tick it, no record fields', (tester) async {
    final reminder = _reminder('sheet-groom', category: ReminderCategory.grooming);
    await RemindersRepository().saveReminder(reminder);
    await _open(tester, reminder);

    expect(find.text('Lo segno come fatto?'), findsOneWidget);
    expect(find.text('Sì, fatto'), findsOneWidget);
    expect(find.text('Quando è successo'), findsNothing);

    await tester.tap(find.text('Sì, fatto'));
    await tester.pumpAndSettle();

    expect(_recordsOf('sheet-groom'), isEmpty);
    expect(find.text('Segnato come fatto.'), findsOneWidget);
  });

  testWidgets('no vaccine is offered for a fish, even if the reminder says vaccine', (tester) async {
    await PetDemoStore.instance.upsert(_fish());
    final reminder = _reminder('sheet-fish', pet: 'Nemo', category: ReminderCategory.vaccine);
    await _open(tester, reminder);

    expect(find.widgetWithText(ChoiceChip, 'Vaccino'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Visita'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Toelettatura'), findsOneWidget);
    // Starts from a category that makes sense for the animal.
    final visit = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Visita'));
    expect(visit.selected, isTrue);
  });
}
