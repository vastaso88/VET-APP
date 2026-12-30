import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../shared/date/calendar_days.dart';
import '../../pets/domain/pet_models.dart';
import '../../notifications/domain/notification_plan.dart' show addMonthsClamped, nextBirthday;
import '../../pets/domain/pet_format.dart' show parsePetBirthdayLabel;
import '../data/reminders_repository.dart';

PetProfile? petByName(List<PetProfile> pets, String name) {
  for (final pet in pets) {
    if (pet.name == name) return pet;
  }
  return null;
}

/// True when [reminder] should show a calendar marker on [day]: the exact
/// due date for spot/recurring events, or any day within the course's
/// start..start+duration-1 span for courses (so an ongoing treatment shows
/// as a visible band rather than a single day).
bool reminderActiveOnDay(ReminderEntry reminder, DateTime day) {
  if (reminder.kind == EventKind.course) {
    final start = DateTime(reminder.dueAt.year, reminder.dueAt.month, reminder.dueAt.day);
    final end = addCalendarDays(start, (reminder.courseDurationDays ?? 1) - 1);
    return !day.isBefore(start) && !day.isAfter(end);
  }
  // Done: its series has ended, or it is the copy of one day (see CalendarActivities).
  if (reminder.kind == EventKind.recurring && !reminder.isDone) {
    return _recurringOccursOn(reminder, day);
  }
  return isSameDay(reminder.dueAt, day);
}

/// Whether a repeating reminder has an occurrence on [day]: its next due date
/// and every interval after it, until the series ends. The one rule the Home
/// strip, the month view and the day lists use, so they show the same days.
bool _recurringOccursOn(ReminderEntry reminder, DateTime day) {
  final start = dayOnly(reminder.dueAt);
  final target = dayOnly(day);
  if (target.isBefore(start)) return false;
  final unit = reminder.intervalUnit;
  final step = reminder.intervalValue ?? 0;
  if (unit == null || step <= 0) return isSameDay(start, target);

  final lastDay = reminder.recurrenceEnd == RecurrenceEnd.onDate && reminder.recurrenceEndDate != null
      ? dayOnly(reminder.recurrenceEndDate!)
      : null;
  if (lastDay != null && target.isAfter(lastDay)) return false;
  final maxCount =
      reminder.recurrenceEnd == RecurrenceEnd.afterOccurrences ? reminder.occurrenceCount : null;

  if (unit == IntervalUnit.days) {
    final gap = calendarDaysBetween(start, target);
    if (gap % step != 0) return false;
    return maxCount == null || gap ~/ step < maxCount;
  }
  for (var index = 0; maxCount == null || index < maxCount; index++) {
    final at = dayOnly(addMonthsClamped(start, step * index, anchorDay: reminder.anchorDay));
    if (at.isAfter(target)) return false;
    if (at == target) return true;
  }
  return false;
}

/// One activity of a day of the calendar. What it is ([kind]) is told by the shape
/// of its sign, whose it is by the [color] (widgets/kind_sign.dart); both are also
/// said in words, in the list of the day and by the screen reader.
class DayMarker {
  const DayMarker(
      {required this.color, required this.kind, this.petName = '', this.pet, this.done = false});

  /// The colour of the animal, as stored.
  final Color color;

  /// Null for the birthday of an animal, which is not a reminder.
  final EventKind? kind;
  final String petName;

  /// Whose face it wears; null when the animal is not known here.
  final PetProfile? pet;
  final bool done;
}

/// Whether a reminder was done on a day (see CalendarActivities.doneOn).
typedef DoneOnDay = bool Function(ReminderEntry reminder, DateTime day);

bool _doneAtAll(ReminderEntry reminder, DateTime _) => reminder.isDone;

/// The animal [reminder] is about: by id, or by name for one just created on
/// this phone (it has no id yet).
PetProfile? petOfReminder(List<PetProfile> pets, ReminderEntry reminder) {
  final id = reminder.petId;
  if (id != null) {
    for (final pet in pets) {
      if (pet.id == id) return pet;
    }
  }
  return petByName(pets, reminder.petName);
}

/// Whether [reminder] is about [pet]: by id (two pets may share a name), by
/// name only for a reminder that has no id yet. What the pet's Promemoria tab
/// and the reminders list's pet filter show.
bool reminderIsOfPet(ReminderEntry reminder, PetProfile pet) {
  final id = reminder.petId;
  if (id != null) return id == pet.id;
  return reminder.petName == pet.name;
}

/// One marker per activity of [day]: what Home and the reminders calendar count.
/// An activity whose animal is not known here still counts.
List<DayMarker> activityMarkersForDay(
  List<ReminderEntry> reminders,
  List<PetProfile> pets,
  DateTime day, {
  DoneOnDay doneOn = _doneAtAll,
}) {
  return [
    for (final reminder in reminders)
      if (reminderActiveOnDay(reminder, day))
        DayMarker(
          color: reminderColor(reminder, pets),
          kind: reminder.kind,
          petName: (petOfReminder(pets, reminder)?.name ?? reminder.petName).trim(),
          pet: petOfReminder(pets, reminder),
          done: doneOn(reminder, day),
        ),
    for (final pet in petsWithBirthdayOn(pets, day))
      DayMarker(color: pet.identityColor, kind: null, petName: pet.name.trim()),
  ];
}

/// The colour of the animal [reminder] is about, as stored.
Color reminderColor(ReminderEntry reminder, List<PetProfile> pets) =>
    petOfReminder(pets, reminder)?.identityColor ?? AppColors.secondary;

/// The animals whose birthday falls on [day] (from their first one on; those in
/// Ricordi are left out): shown in the calendars next to the reminders, with no
/// «Fatto» since there is nothing to confirm.
List<PetProfile> petsWithBirthdayOn(List<PetProfile> pets, DateTime day) {
  final target = dayOnly(day);
  return [
    for (final pet in pets)
      if (!pet.isMemorial && _isBirthdayOn(pet, target)) pet,
  ];
}

bool _isBirthdayOn(PetProfile pet, DateTime day) {
  final birth = parsePetBirthdayLabel(pet.birthDateLabel);
  if (birth == null || day.year <= birth.year) return false;
  return nextBirthday(birth, day) == day;
}

/// The part of a course that falls on one day.
class CourseSpan {
  const CourseSpan(
      {required this.color,
      required this.starts,
      required this.ends,
      this.pet,
      this.done = false});

  /// The colour of the animal, as stored.
  final Color color;

  /// The course begins, or ends, on that day; otherwise it goes on from the day
  /// before, or into the next one.
  final bool starts;
  final bool ends;

  /// Whose face stands where the bar begins.
  final PetProfile? pet;

  /// That day of the course was done.
  final bool done;
}

/// A day as the calendars draw it.
class CalendarDay {
  const CalendarDay({required this.markers, this.courses = const []});

  /// One for each activity, courses included.
  final List<DayMarker> markers;

  /// The bars of the courses, one place for each: the same course keeps its place
  /// on all its days, so that it reads as one bar. Null where none runs. All the
  /// days of one week have as many places.
  final List<CourseSpan?> courses;

  /// The activities with a sign of their own.
  List<DayMarker> get signs =>
      [for (final marker in markers) if (marker.kind != EventKind.course) marker];

  /// The courses that found no place: they are only counted.
  int get coursesLeftOut =>
      markers.length - signs.length - courses.nonNulls.length;
}

/// More courses than these on the same day are only counted.
const _coursePlaces = 2;

/// What each of [days], the days of one week in order, shows.
List<CalendarDay> calendarWeek(
  List<ReminderEntry> reminders,
  List<PetProfile> pets,
  List<DateTime> days, {
  DoneOnDay doneOn = _doneAtAll,
}) {
  final courses = [
    for (final reminder in reminders)
      if (reminder.kind == EventKind.course &&
          days.any((day) => reminderActiveOnDay(reminder, day)))
        reminder,
  ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  final places = <List<ReminderEntry>>[];
  for (final course in courses) {
    final free = places
        .where((place) => !days.any(
            (day) => reminderActiveOnDay(place.last, day) && reminderActiveOnDay(course, day)))
        .firstOrNull;
    if (free != null) {
      free.add(course);
    } else if (places.length < _coursePlaces) {
      places.add([course]);
    }
  }

  CourseSpan? span(List<ReminderEntry> place, DateTime day) {
    for (final course in place) {
      if (!reminderActiveOnDay(course, day)) continue;
      return CourseSpan(
        color: reminderColor(course, pets),
        starts: !reminderActiveOnDay(course, addCalendarDays(day, -1)),
        ends: !reminderActiveOnDay(course, addCalendarDays(day, 1)),
        pet: petOfReminder(pets, course),
        done: doneOn(course, day),
      );
    }
    return null;
  }

  return [
    for (final day in days)
      CalendarDay(
        markers: activityMarkersForDay(reminders, pets, day, doneOn: doneOn),
        courses: [for (final place in places) span(place, day)],
      ),
  ];
}
