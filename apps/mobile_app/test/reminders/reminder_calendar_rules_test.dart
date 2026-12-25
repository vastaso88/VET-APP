import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_completion.dart';
import 'package:vet_app_mobile/shared/date/calendar_days.dart';

ReminderEntry _recurring(
  DateTime due, {
  IntervalUnit unit = IntervalUnit.days,
  int step = 7,
  RecurrenceEnd? end,
  int? count,
  DateTime? endDate,
  int? anchor,
}) =>
    ReminderEntry(
      id: 'r',
      petName: 'Lilla',
      title: 'Controllo',
      kind: EventKind.recurring,
      dueAt: due,
      intervalUnit: unit,
      intervalValue: step,
      recurrenceEnd: end,
      occurrenceCount: count,
      recurrenceEndDate: endDate,
      anchorDay: anchor,
    );

PetProfile _pet(String birth) => PetProfile(
      id: 'p',
      avatarEmoji: 'L',
      accentColor: AppColors.primary,
      identityColor: AppIdentityColors.amber,
      name: 'Lilla',
      species: 'Gatto',
      breed: '',
      birthDateLabel: birth,
      sex: 'Femmina',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
    );

void main() {
  group('a repeating reminder shows on every one of its days (F7)', () {
    test('weekly: every 7th day, not the days between, not before', () {
      final r = _recurring(DateTime(2026, 12, 22, 9));
      expect(reminderActiveOnDay(r, DateTime(2026, 12, 22)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2026, 12, 29)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2027, 1, 12)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2026, 12, 23)), isFalse);
      expect(reminderActiveOnDay(r, DateTime(2026, 12, 15)), isFalse);
    });

    test('it stops after its occurrences and at its last day', () {
      final counted = _recurring(DateTime(2026, 12, 1),
          end: RecurrenceEnd.afterOccurrences, count: 3);
      expect(reminderActiveOnDay(counted, DateTime(2026, 12, 15)), isTrue);
      expect(reminderActiveOnDay(counted, DateTime(2026, 12, 22)), isFalse);
      final dated = _recurring(DateTime(2026, 12, 1),
          end: RecurrenceEnd.onDate, endDate: DateTime(2026, 12, 10));
      expect(reminderActiveOnDay(dated, DateTime(2026, 12, 8)), isTrue);
      expect(reminderActiveOnDay(dated, DateTime(2026, 12, 15)), isFalse);
    });

    test('monthly from the 31st keeps its day: 31 Jan, 28 Feb, 31 Mar', () {
      final r = _recurring(DateTime(2027, 1, 31, 9),
          unit: IntervalUnit.months, step: 1, anchor: 31);
      expect(reminderActiveOnDay(r, DateTime(2027, 2, 28)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2027, 3, 31)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2027, 3, 28)), isFalse);
      expect(reminderActiveOnDay(r, DateTime(2027, 4, 30)), isTrue);
    });

    test('completing it moves to the next due date and keeps the anchor day', () {
      var r = _recurring(DateTime(2027, 1, 31, 9),
          unit: IntervalUnit.months, step: 1, anchor: 31);
      r = advanceReminder(r, DateTime(2027, 1, 31, 10));
      expect(r.dueAt, DateTime(2027, 2, 28, 9));
      r = advanceReminder(r, DateTime(2027, 2, 28, 10));
      expect(r.dueAt, DateTime(2027, 3, 31, 9));
      r = advanceReminder(r, DateTime(2027, 3, 31, 10));
      expect(r.dueAt, DateTime(2027, 4, 30, 9));
      r = advanceReminder(r, DateTime(2027, 4, 30, 10));
      expect(r.dueAt, DateTime(2027, 5, 31, 9));
    });

    test('the notifications follow the same days', () {
      final r = _recurring(DateTime(2027, 1, 31, 9),
          unit: IntervalUnit.months, step: 1, anchor: 31);
      final days = reminderOccurrences(r, DateTime(2027, 4, 30, 23))
          .map((d) => d.day)
          .toList();
      expect(days, [31, 28, 31, 30]);
    });

    test('without an anchor the old behaviour holds (the day of the due date)', () {
      final r = _recurring(DateTime(2027, 2, 28, 9), unit: IntervalUnit.months, step: 1);
      expect(reminderActiveOnDay(r, DateTime(2027, 3, 28)), isTrue);
      expect(reminderActiveOnDay(r, DateTime(2027, 3, 31)), isFalse);
    });
  });

  group('birthdays in the calendar (F2)', () {
    test('only from the first birthday on, and not for animals in Ricordi', () {
      final pets = [_pet('22 dic 2020')];
      expect(petsWithBirthdayOn(pets, DateTime(2026, 12, 22)), hasLength(1));
      expect(petsWithBirthdayOn(pets, DateTime(2020, 12, 22)), isEmpty);
      expect(petsWithBirthdayOn(pets, DateTime(2026, 12, 23)), isEmpty);
    });

    test('a day with a birthday counts one more activity', () {
      final pets = [_pet('22 dic 2020')];
      final markers = activityMarkersForDay(const [], pets, DateTime(2026, 12, 22));
      expect(markers, hasLength(1));
      expect(markers.single.petName, 'Lilla');
      expect(markers.single.kind, isNull, reason: 'a birthday is none of the three kinds');
    });
  });

  group('the bars of the courses in a week', () {
    final monday = DateTime(2026, 12, 21);
    final week = [for (var i = 0; i < 7; i++) addCalendarDays(monday, i)];
    ReminderEntry course(String id, DateTime from, int days) => ReminderEntry(
          id: id,
          petName: 'Lilla',
          title: id,
          kind: EventKind.course,
          dueAt: from,
          courseDurationDays: days,
        );

    /// One line per place: `(` begins, `)` ends, `=` goes on, `o` both, `.` none.
    List<String> drawn(List<CalendarDay> days) => [
          for (var place = 0; place < days.first.courses.length; place++)
            [
              for (final day in days)
                switch (day.courses[place]) {
                  null => '.',
                  CourseSpan(starts: true, ends: true) => 'o',
                  CourseSpan(starts: true) => '(',
                  CourseSpan(ends: true) => ')',
                  _ => '=',
                },
            ].join(),
        ];

    test('it is on every day it runs, round only where it begins and ends', () {
      final days = calendarWeek([course('a', DateTime(2026, 12, 21, 8), 4)], const [], week);
      expect(drawn(days), ['(==)...']);
      expect([for (final day in days) day.markers.length], [1, 1, 1, 1, 0, 0, 0]);
    });

    test('over two weeks it goes on to the edge and starts again from it', () {
      final reminders = [course('a', DateTime(2026, 12, 25), 6)];
      expect(drawn(calendarWeek(reminders, const [], week)), ['....(==']);
      final next = [for (final day in week) addCalendarDays(day, 7)];
      expect(drawn(calendarWeek(reminders, const [], next)), ['==)....']);
    });

    test('two at once keep their own place; one after the other share it', () {
      final days = calendarWeek([
        course('a', DateTime(2026, 12, 21), 3),
        course('b', DateTime(2026, 12, 22), 5),
        course('c', DateTime(2026, 12, 25), 1),
      ], const [], week);
      expect(drawn(days), ['(=).o..', '.(===).']);
    });

    test('a third one at the same time is counted, not lost', () {
      final days = calendarWeek([
        for (final id in ['a', 'b', 'c']) course(id, monday, 2),
      ], const [], week);
      expect(days.first.courses, hasLength(2));
      expect(days.first.coursesLeftOut, 1);
      expect(days.first.markers, hasLength(3));
    });
  });
}
