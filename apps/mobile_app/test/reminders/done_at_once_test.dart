import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/medical_records/data/medical_records_repository.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';

/// The owner, 28/12: «noto lentezza nell'accettare l'attività fatta». The tick does
/// not wait for the server any more; what the server refuses comes back.

final _now = DateTime(2026, 12, 28, 18, 55);

ReminderEntry _vaccine(String id) => ReminderEntry(
      id: id,
      petName: 'Thor',
      petId: 'thor',
      title: 'Vaccino',
      kind: EventKind.spot,
      dueAt: DateTime(2026, 12, 28, 9),
      category: ReminderCategory.vaccine,
    );

/// Answers only when told to.
class _SlowRecords extends MedicalRecordsRepository {
  final asked = Completer<void>();
  final answer = Completer<void>();

  @override
  Future<void> saveRecord(MedicalRecordEntry record) {
    asked.complete();
    return answer.future;
  }
}

void main() {
  final reminders = RemindersRepository();
  final answers = ReminderAnswersStore.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    answers.debugReset();
  });

  Future<ReminderEntry> stored(String id) async =>
      (await reminders.loadReminders()).firstWhere((r) => r.id == id);

  Future<void> done(ReminderEntry reminder, MedicalRecordsRepository records) =>
      ReminderCompletionService(reminders: reminders, records: records, now: () => _now)
          .confirmDone(reminder, category: ReminderCategory.vaccine, eventDate: _now);

  test('it is done on the phone while the server has not answered yet', () async {
    final vaccine = _vaccine('slow');
    await reminders.saveReminder(vaccine);
    final records = _SlowRecords();
    var told = 0;
    void tick() => told++;
    RemindersRepository.changes.addListener(tick);
    addTearDown(() => RemindersRepository.changes.removeListener(tick));

    final saving = done(vaccine, records);
    await records.asked.future;
    expect((await stored('slow')).isDone, isTrue);
    expect(answers.answers.single.reminderId, 'slow');
    expect(told, 1);

    records.answer.complete();
    await saving;
    expect((await stored('slow')).isDone, isTrue);
  });

  test('refused by the server, it is to do again and says so', () async {
    final vaccine = _vaccine('refused');
    await reminders.saveReminder(vaccine);
    final records = _SlowRecords();

    final saving = done(vaccine, records);
    final failed = expectLater(saving, throwsStateError);
    await records.asked.future;
    records.answer.completeError(StateError('offline'));
    await failed;
    expect((await stored('refused')).isDone, isFalse);
    expect(answers.answers, isEmpty);
  });

  test('two changes of the same reminder reach the server in their order', () async {
    final vaccine = _vaccine('twice');
    await reminders.saveReminder(vaccine);
    final slow = Completer<void>();
    final order = <String>[];

    final first = reminders.saveReminder(vaccine.copyWith(isDone: true), first: () async {
      await slow.future;
      order.add('done');
    });
    final second = reminders.saveReminder(vaccine, first: () async => order.add('undone'));
    await pumpEventQueue();
    expect(order, isEmpty);
    expect((await stored('twice')).isDone, isFalse);

    slow.complete();
    await Future.wait([first, second]);
    expect(order, ['done', 'undone']);
  });

  test('a refusal does not take away what was changed after it', () async {
    final vaccine = _vaccine('later');
    await reminders.saveReminder(vaccine);
    final slow = Completer<void>();

    final refused =
        reminders.saveReminder(vaccine.copyWith(isDone: true), first: () => slow.future);
    final failed = expectLater(refused, throwsStateError);
    final changed = reminders.saveReminder(vaccine.copyWith(category: ReminderCategory.other));
    slow.completeError(StateError('offline'));
    await failed;
    await changed;
    expect((await stored('later')).category, ReminderCategory.other);
  });
}
