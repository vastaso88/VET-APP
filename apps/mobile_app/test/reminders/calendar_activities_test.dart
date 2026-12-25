import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/reminders/application/calendar_activities.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';

/// The owner, 25/12: in the calendar what was done is not deleted, it gets a tick.

final _now = DateTime(2026, 12, 25, 10, 15);

DateTime _day(int day, [int hour = 0]) => DateTime(2026, 12, day, hour);

ReminderEntry _entry(EventKind kind, DateTime due,
        {bool done = false, int? days, List<String> doses = const []}) =>
    ReminderEntry(
      id: 'one',
      petName: 'Luna',
      title: 'Vitamine',
      kind: kind,
      dueAt: due,
      intervalUnit: kind == EventKind.recurring ? IntervalUnit.days : null,
      intervalValue: kind == EventKind.recurring ? 7 : null,
      courseDurationDays: days,
      doseTimes: doses,
    ).copyWith(isDone: done);

AnsweredOccurrence _answer(DateTime due, {DateTime? at, bool done = true}) =>
    AnsweredOccurrence(reminderId: 'one', dueAt: due, at: at ?? due, done: done);

/// The days of December with the reminder, and whether each is done.
Map<int, bool> _december(ReminderEntry reminder,
    {List<AnsweredOccurrence> answers = const [], List<String> records = const []}) {
  final activities =
      CalendarActivities.of([reminder], now: _now, answers: answers, recordIds: records);
  return {
    for (var day = 1; day <= 31; day++)
      for (final entry in activities.entries)
        if (reminderActiveOnDay(entry, _day(day))) day: activities.doneOn(entry, _day(day)),
  };
}

void main() {
  group('a single event', () {
    test('stays on its day once done', () {
      expect(_december(_entry(EventKind.spot, _day(10, 9))), {10: false});
      expect(_december(_entry(EventKind.spot, _day(10, 9), done: true)), {10: true});
    });

    test('answered «Non fatto» goes', () {
      expect(
        _december(_entry(EventKind.spot, _day(10, 9), done: true),
            answers: [_answer(_day(10, 9), done: false)]),
        isEmpty,
      );
    });
  });

  group('a recurring one', () {
    final next = _entry(EventKind.recurring, _day(28, 9));

    test('keeps the days done, from the answers of this phone and from the history', () {
      expect(
        _december(next, answers: [
          _answer(_day(14, 9)),
          _answer(_day(21, 9), done: false),
        ], records: [
          'reminder-one-20261207', 'reminder-one-20261214', 'reminder-other-20261201', 'one', //
        ]),
        {7: true, 14: true, 28: false},
      );
    });

    test('put back to a day already done, is to be done there', () {
      expect(_december(next, records: ['reminder-one-20261228']), {28: false});
    });

    test('ended keeps its last day and has no more after it', () {
      final ended = _entry(EventKind.recurring, _day(14, 9), done: true);
      expect(_december(ended, answers: [_answer(_day(7, 9))]), {7: true, 14: true});
      expect(_december(ended, answers: [_answer(_day(7, 9)), _answer(_day(14, 9), done: false)]),
          {7: true});
    });
  });

  group('a course', () {
    test('under way has a tick on the days with all their doses', () {
      final course = _entry(EventKind.course, _day(22, 8), days: 5, doses: ['08:00', '20:00']);
      expect(
        _december(course, answers: [
          _answer(_day(22, 8), at: _day(22, 9)),
          _answer(_day(22, 8), at: _day(22, 21)),
          _answer(_day(22, 8), at: _day(23, 9)),
        ], records: [
          'reminder-one-20261223', 'reminder-one-20261224', //
        ]),
        {22: true, 23: false, 24: true, 25: false, 26: false},
      );
    });

    test('done has them all; ended early, up to the day it was ended', () {
      final course = _entry(EventKind.course, _day(20, 8), days: 9, done: true);
      expect(_december(_entry(EventKind.course, _day(10, 8), days: 3, done: true)),
          {10: true, 11: true, 12: true});
      expect(_december(course, answers: [_answer(_day(20, 8), at: _day(22, 12))]),
          {20: true, 21: true, 22: true});
      // Ended on another phone: never a day still to come.
      expect(_december(course).keys, [20, 21, 22, 23, 24, 25]);
    });

    test('ended before it began, or answered «Non fatto», goes', () {
      expect(_december(_entry(EventKind.course, _day(28, 8), days: 3, done: true)), isEmpty);
      expect(
        _december(_entry(EventKind.course, _day(10, 8), days: 3, done: true),
            answers: [_answer(_day(10, 8), at: _day(14, 8), done: false)]),
        isEmpty,
      );
    });
  });
}
