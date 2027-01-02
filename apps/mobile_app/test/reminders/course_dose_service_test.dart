import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/reminders/application/course_dose_service.dart';
import 'package:vet_app_mobile/features/reminders/data/done_events_repository.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/course_doses.dart';
import 'package:vet_app_mobile/features/reminders/domain/done_event.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';

/// The rows of the account, shared by the owner's phones.
class _Account extends DoneEventsRepository {
  final Map<String, DoneEvent> rows = {};
  bool offline = false;
  bool refuses = false;

  void _reach() {
    if (offline) throw const ReminderSyncException('offline');
  }

  @override
  Future<List<DoneEvent>> load({String? petId, DateTime? from}) async {
    _reach();
    return rows.values.toList();
  }

  @override
  Future<void> record(DoneEvent event) async {
    _reach();
    if (refuses) throw const ReminderSyncException('no', refused: true);
    rows[event.id] = event;
  }
}

void main() {
  late _Account account;
  late DateTime now;
  late CourseDoseService service;
  final reminders = RemindersRepository();
  final store = ReminderAnswersStore.instance;
  var count = 0;
  late String id;

  ReminderEntry course({ReminderCategory category = ReminderCategory.therapy, int days = 2}) =>
      ReminderEntry(
        id: id,
        petId: 'moka',
        petName: 'Moka',
        title: 'antibiotico',
        kind: EventKind.course,
        dueAt: DateTime(2027, 1, 2),
        courseDurationDays: days,
        doseTimes: const ['08:00', '20:00'],
        category: category,
      );

  List<CourseDose> today() => service.dosesOf(course()).today;
  List<DoseState> states() => [for (final dose in today()) dose.state];
  Future<DoseSaved> say(CourseDose dose, DoseAnswer answer, {DateTime? at}) async =>
      (await service.answer([dose], answer, givenAt: at)).saved;
  Future<ReminderEntry> stored() async =>
      (await reminders.loadReminders()).firstWhere((one) => one.id == id);
  MedicalRecordEntry? record(int day) => MedicalRecordsRepository.previewRecords
      .where((one) => one.id == 'reminder-$id-2027010$day')
      .firstOrNull;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store.debugReset();
    id = 'service-${count++}';
    account = _Account();
    now = DateTime(2027, 1, 2, 8, 5);
    service = CourseDoseService(events: account, now: () => now);
    await store.ensureLoaded();
    await reminders.saveReminder(course());
  });

  test('a dose is on the phone at once, then on the account and in the history', () async {
    final result = await service.answer([today().first], DoseAnswer.given);
    expect(states(), [DoseState.given, DoseState.ahead]);
    expect(await result.saved, isA<DoseKept>());
    expect(account.rows['done-$id-20270102-0800']!.doneAt, now);
    expect(record(2)!.meta, 'doses:08:00=08:05');
    expect(store.answers.single.pending, isNull);
  });

  test('the second one only adds its hour: the note and the title stay', () async {
    await say(today().first, DoseAnswer.given);
    await MedicalRecordsRepository()
        .updateRecordDetails(record(2)!.copyWith(notes: 'ha mangiato poco'));
    now = DateTime(2027, 1, 2, 20, 2);
    await say(today().last, DoseAnswer.given);
    expect(record(2)!.meta, 'doses:08:00=08:05;20:00=20:02');
    expect(record(2)!.notes, 'ha mangiato poco');
  });

  test('«Annulla» takes the entry away, unless the owner wrote in it', () async {
    await say(today().first, DoseAnswer.given);
    await say(today().first, DoseAnswer.reopened);
    expect(states().first, DoseState.open);
    expect(record(2), isNull);
    expect(account.rows['done-$id-20270102-0800']!.doneAt, isNull);

    await say(today().first, DoseAnswer.given);
    await MedicalRecordsRepository().updateRecordDetails(record(2)!.copyWith(notes: 'nota'));
    await say(today().first, DoseAnswer.reopened);
    expect(record(2)!.notes, 'nota');
  });

  test('a dose not given writes nothing in the history', () async {
    await say(today().first, DoseAnswer.notGiven);
    expect(record(2), isNull);
    expect(account.rows.values.single.answer, DoseAnswer.notGiven);
  });

  test('the course closes with the answer to its last dose and opens again with it', () async {
    for (final (day, hour) in [(2, 8), (2, 20), (3, 8)]) {
      now = DateTime(2027, 1, day, hour);
      await say(today()[hour == 8 ? 0 : 1], DoseAnswer.given);
      expect((await stored()).isDone, isFalse);
    }
    now = DateTime(2027, 1, 3, 20);
    final last = today().last;
    await say(last, DoseAnswer.notGiven);
    expect((await stored()).isDone, isTrue);
    await say(last, DoseAnswer.reopened);
    expect((await stored()).isDone, isFalse);
  });

  test('without network it stays and goes later', () async {
    account.offline = true;
    expect(await say(today().first, DoseAnswer.given), isA<DoseKept>());
    expect(states().first, DoseState.given);
    expect(store.answers.single.pending, DosePending.first);
    expect(account.rows, isEmpty);

    account.offline = false;
    await service.sync();
    expect(account.rows, hasLength(1));
    expect(store.answers.single.pending, isNull);
  });

  test('refused, it is taken back and said', () async {
    account.refuses = true;
    expect(await say(today().first, DoseAnswer.given), isA<DoseRefused>());
    expect(states().first, DoseState.open);
    expect(store.answers, isEmpty);
  });

  test('a server that is down is not a no: the dose does not go back to «to do»', () {
    for (final code in ['42501', '23514', '22001']) {
      expect(DoneEventsRepository.isRefusal(code), isTrue, reason: code);
    }
    for (final code in ['500', '503', '401', 'PGRST301', '57014', '53300', null]) {
      expect(DoneEventsRepository.isRefusal(code), isFalse, reason: '$code');
    }
  });

  test('already given from another phone: that one stays', () async {
    final there = DateTime(2027, 1, 2, 8, 1);
    account.rows['done-$id-20270102-0800'] = DoneEvent.ofDose(
      course(),
      AnsweredOccurrence.dose(
          reminderId: id,
          dueAt: DateTime(2027, 1, 2, 8),
          dose: '08:00',
          answer: DoseAnswer.given,
          at: there),
      petId: 'moka',
    );
    final saved = await say(today().first, DoseAnswer.given);
    expect(saved, isA<DoseAlreadyGiven>());
    expect(today().first.givenAt, there);
    expect(account.rows['done-$id-20270102-0800']!.doneAt, there);
  });

  test('what another phone answered comes here, also taken back', () async {
    DoneEvent event(DoseAnswer answer) => DoneEvent.ofDose(
        course(),
        AnsweredOccurrence.dose(
            reminderId: id,
            dueAt: DateTime(2027, 1, 2, 8),
            dose: '08:00',
            answer: answer,
            at: DateTime(2027, 1, 2, 8)),
        petId: 'moka');
    for (final (said, state) in [
      (DoseAnswer.given, DoseState.given),
      (DoseAnswer.reopened, DoseState.open),
      (DoseAnswer.unknown, DoseState.unknown),
    ]) {
      account.rows['x'] = event(said);
      await service.sync();
      expect(states().first, state);
    }
    // A row that is not there takes nothing away.
    account.rows.clear();
    await service.sync();
    expect(states().first, DoseState.unknown);
  });

  test('changed while the first answer was on its way: the last one wins', () async {
    final dose = today().first;
    final first = await service.answer([dose], DoseAnswer.given, givenAt: DateTime(2027, 1, 2, 8));
    final second =
        await service.answer([dose], DoseAnswer.given, givenAt: DateTime(2027, 1, 2, 7, 50));
    await Future.wait([first.saved, second.saved]);
    expect(today().first.givenAt, DateTime(2027, 1, 2, 7, 50));
    expect(account.rows.values.single.doneAt, DateTime(2027, 1, 2, 7, 50));
    expect(store.answers.single.pending, isNull);
  });

  test('moved: only that dose, and back', () async {
    final dose = today().last;
    await service.move(dose, DateTime(2027, 1, 2, 21));
    expect(today().last.movedTo, DateTime(2027, 1, 2, 21));
    await service.undoMove(dose);
    expect(today().last.movedTo, isNull);
  });

  test('«Non ricordo» for all the days before', () async {
    now = DateTime(2027, 1, 3, 12);
    store.debugAskedFrom = null;
    final past = service.dosesOf(course()).pastOpen;
    expect(past, hasLength(2));
    await (await service.answer(past, DoseAnswer.unknown)).saved;
    expect(service.dosesOf(course()).pastOpen, isEmpty);
    expect(account.rows, hasLength(2));
  });
}
