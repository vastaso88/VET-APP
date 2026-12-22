import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_completion.dart';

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
      expect(markers.single.initial, 'L');
    });
  });

  test('a course gives its colour to every day it runs (F4)', () {
    final course = ReminderEntry(
      id: 'c',
      petName: 'Lilla',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(2026, 12, 21, 8),
      courseDurationDays: 4,
    );
    final pets = [_pet('')];
    expect(courseBandColorOnDay([course], pets, DateTime(2026, 12, 22)), isNotNull);
    expect(courseBandColorOnDay([course], pets, DateTime(2026, 12, 24)), isNotNull);
    expect(courseBandColorOnDay([course], pets, DateTime(2026, 12, 25)), isNull);
  });
}
