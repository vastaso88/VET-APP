import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// Collaudo giro 54: the page of a reminder says when it is and whether it is
/// done, and a done one can be opened again.

DateTime _in(int days, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour, minute);
}

ReminderEntry _reminder(
  String id, {
  DateTime? dueAt,
  bool isDone = false,
  EventKind kind = EventKind.spot,
  int? days,
  ReminderCategory category = ReminderCategory.other,
}) =>
    ReminderEntry(
      id: id,
      petName: 'Moka',
      title: 'Prova',
      kind: kind,
      dueAt: dueAt ?? _in(1),
      isDone: isDone,
      courseDurationDays: days,
      category: category,
    );

ReminderEntry _saved(List<ReminderEntry> all, String id) => all.singleWhere((r) => r.id == id);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, ReminderEntry reminder) async {
    await RemindersRepository().saveReminder(reminder);
    addTearDown(() => RemindersRepository().deleteReminder(reminder.id));
    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: AppRouter.scaffoldMessengerKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: ReminderDetailPage(reminder: reminder),
    ));
    await tester.pumpAndSettle();
  }

  String longDay(DateTime day) =>
      formatAppWeekdayDayMonth(day, withYear: day.year != DateTime.now().year);

  testWidgets('it says the day, the date and the time, besides «domani»', (tester) async {
    final day = _in(1, 18, 30);
    await pump(tester, _reminder('dettaglio-ora', dueAt: day));
    expect(find.text('${longDay(day)} · 18:30\ndomani'), findsOneWidget);
    expect(find.text('Da fare'), findsOneWidget);
  });

  testWidgets('without a time it says «tutto il giorno»', (tester) async {
    await pump(tester, _reminder('dettaglio-giorno'));
    expect(find.text('${longDay(_in(1))} · tutto il giorno\ndomani'), findsOneWidget);
  });

  testWidgets('a course says its first and last day', (tester) async {
    await pump(tester, _reminder('dettaglio-ciclo', kind: EventKind.course, dueAt: _in(0), days: 3));
    final withYear = _in(2).year != DateTime.now().year;
    expect(
      find.text('${formatAppShortDay(_in(0), withYear: withYear)} – '
          '${formatAppShortDay(_in(2), withYear: withYear)}'),
      findsOneWidget,
    );
    expect(find.text('Giorno 1 di 3'), findsOneWidget);
  });

  testWidgets('one of an earlier day still open is late', (tester) async {
    await pump(tester, _reminder('dettaglio-ritardo', dueAt: _in(-2)));
    expect(find.text('In ritardo'), findsOneWidget);
  });

  testWidgets('each thing has one button', (tester) async {
    await pump(tester, _reminder('dettaglio-pulsanti'));
    expect(find.text('Modifica'), findsNothing);
    expect(find.byTooltip('Modifica'), findsOneWidget);
    expect(find.text('Indietro'), findsNothing);
    expect(find.text('Fatto'), findsOneWidget);
  });

  testWidgets('a done one says so and can be opened again', (tester) async {
    await pump(tester, _reminder('dettaglio-fatto', dueAt: _in(0), isDone: true));
    expect(find.text('Fatto'), findsOneWidget); // The state: no button to do it twice.
    expect(find.text('Da fare'), findsNothing);

    await tester.ensureVisible(find.text('Segna da fare'));
    await tester.tap(find.text('Segna da fare'));
    await tester.pumpAndSettle();

    expect(_saved(await RemindersRepository().loadReminders(), 'dettaglio-fatto').isDone, isFalse);
    expect(find.text('Da fare'), findsOneWidget);
    expect(find.text('Segna da fare'), findsNothing);
    expect(find.text('Di nuovo da fare.'), findsOneWidget);
  });

  testWidgets('opened again, it says that what is in the history stays', (tester) async {
    final reminder = _reminder('dettaglio-storico',
        dueAt: _in(0), category: ReminderCategory.vaccine);
    await RemindersRepository().saveReminder(reminder);
    final record = await ReminderCompletionService()
        .confirmDone(reminder, category: ReminderCategory.vaccine, eventDate: _in(0));
    addTearDown(() => MedicalRecordsRepository().deleteRecord(record!.id));

    await pump(tester, reminder.copyWith(isDone: true));
    await tester.ensureVisible(find.text('Segna da fare'));
    await tester.tap(find.text('Segna da fare'));
    await tester.pumpAndSettle();
    expect(find.text('Di nuovo da fare. Nello storico resta la voce già registrata.'),
        findsOneWidget);
    expect(MedicalRecordsRepository.previewRecords.any((r) => r.id == record!.id), isTrue);
  });

  group('undo right after the answer', () {
    test('the reminder is as before and its record is gone', () async {
      final reminder = _reminder('annulla', dueAt: _in(0), category: ReminderCategory.vaccine);
      await RemindersRepository().saveReminder(reminder);
      addTearDown(() => RemindersRepository().deleteReminder(reminder.id));
      final service = ReminderCompletionService();
      final record = await service.confirmDone(reminder,
          category: ReminderCategory.vaccine, eventDate: _in(0));
      expect(_saved(await RemindersRepository().loadReminders(), 'annulla').isDone, isTrue);

      await service.undo(reminder, written: record);
      expect(_saved(await RemindersRepository().loadReminders(), 'annulla').isDone, isFalse);
      expect(MedicalRecordsRepository.previewRecords.any((r) => r.id == record!.id), isFalse);
    });

    test('a recurring one goes back to the date it was due', () async {
      final reminder = ReminderEntry(
        id: 'annulla-ricorrente',
        petName: 'Moka',
        title: 'Prova',
        kind: EventKind.recurring,
        dueAt: _in(0, 9),
        intervalUnit: IntervalUnit.days,
        intervalValue: 7,
        recurrenceEnd: RecurrenceEnd.afterOccurrences,
        occurrenceCount: 4,
      );
      await RemindersRepository().saveReminder(reminder);
      addTearDown(() => RemindersRepository().deleteReminder(reminder.id));
      final service = ReminderCompletionService();
      await service.dismiss(reminder);
      await service.undo(reminder);
      final back = _saved(await RemindersRepository().loadReminders(), reminder.id);
      expect(back.dueAt, reminder.dueAt);
      expect(back.occurrenceCount, 4);
    });

    test('one deleted meanwhile does not come back', () async {
      final reminder = _reminder('annulla-eliminato');
      await RemindersRepository().saveReminder(reminder);
      await RemindersRepository().deleteReminder(reminder.id);
      await ReminderCompletionService().undo(reminder);
      final all = await RemindersRepository().loadReminders();
      expect(all.any((r) => r.id == reminder.id), isFalse);
    });
  });
}
