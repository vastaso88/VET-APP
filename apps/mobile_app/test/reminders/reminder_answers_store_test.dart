import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';

/// The owner, 25/12: a repeating activity done today is still seen on Home. It has
/// moved to its next date, so today's answers are kept apart, on the phone.

final _now = DateTime(2026, 12, 25, 10, 15);

final _weekly = ReminderEntry(
  id: 'weekly',
  petName: 'Thor',
  petId: 'thor',
  title: 'Vitamine',
  kind: EventKind.recurring,
  dueAt: DateTime(2026, 12, 25, 9),
  intervalUnit: IntervalUnit.days,
  intervalValue: 7,
  category: ReminderCategory.other,
);

class _Repository extends RemindersRepository {
  bool fails = false;
  ReminderEntry saved = _weekly;

  /// What the store knew when the save told the pages.
  int known = -1;

  @override
  Future<void> saveReminder(ReminderEntry reminder, {Future<void> Function()? first}) async {
    known = _store.answers.length;
    if (fails) throw ReminderSyncException('offline');
    saved = reminder;
  }

  @override
  Future<List<ReminderEntry>> loadReminders() async => [saved];
}

final _store = ReminderAnswersStore.instance;

void main() {
  late _Repository repository;
  late ReminderCompletionService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _store.debugReset();
    repository = _Repository();
    service = ReminderCompletionService(reminders: repository, now: () => _now);
  });

  Future<void> done() =>
      service.confirmDone(_weekly, category: ReminderCategory.other, eventDate: _now);

  test('«Fatto» is noted before the reminder moves on, with the date it had', () async {
    await done();
    expect(repository.known, 1);
    expect(repository.saved.dueAt, DateTime(2027, 1, 1, 9));
    final answer = _store.answers.single;
    expect((answer.reminderId, answer.dueAt, answer.at, answer.done),
        ('weekly', DateTime(2026, 12, 25, 9), _now, true));
  });

  test('«Annulla» takes it back, a save that fails too', () async {
    await done();
    await service.undo(_weekly);
    expect(_store.answers, isEmpty);

    repository.fails = true;
    await expectLater(done(), throwsA(isA<ReminderSyncException>()));
    expect(_store.answers, isEmpty);
  });

  test('«Annulla» of an answer that noted nothing leaves the earlier ones', () async {
    await done();
    await ReminderCompletionService(reminders: repository, now: () => _now).undo(_weekly);
    expect(_store.answers, hasLength(1));
  });

  test('«Non fatto» is noted as such', () async {
    await service.dismiss(_weekly);
    expect(_store.answers.single.done, isFalse);
  });

  test('it is there again when the app is reopened, and stays about a year', () async {
    await done();
    _store.debugReset();
    await _store.ensureLoaded();
    expect(_store.answers.single.dueAt, _weekly.dueAt);

    await _store.add(AnsweredOccurrence(
        reminderId: 'other',
        dueAt: DateTime(2026, 12, 26, 8),
        at: DateTime(2026, 12, 26, 8),
        done: true));
    expect(_store.answers.map((answer) => answer.reminderId), ['weekly', 'other']);

    await _store.add(AnsweredOccurrence(
        reminderId: 'later',
        dueAt: DateTime(2028, 1, 30, 11),
        at: DateTime(2028, 1, 30, 11),
        done: true));
    expect(_store.answers.map((answer) => answer.reminderId), ['later']);
  });

  test('on the phone there are only ids and dates; sign-out leaves nothing', () async {
    await done();
    final phone = await SharedPreferences.getInstance();
    final kept = jsonDecode(phone.getString(ReminderAnswersStore.storageKey)!) as List<dynamic>;
    expect((kept.single as Map<String, dynamic>).keys, {'id', 'due', 'at', 'done'});
    await _store.clear();
    expect(phone.getString(ReminderAnswersStore.storageKey), isNull);
  });
}
