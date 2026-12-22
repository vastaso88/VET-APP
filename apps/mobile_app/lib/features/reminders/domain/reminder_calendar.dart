import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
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
  if (reminder.kind == EventKind.recurring) return _recurringOccursOn(reminder, day);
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

enum MarkerShape { dot, pill }

class DayMarker {
  const DayMarker({required this.color, required this.shape, this.initial = ''});
  final Color color;
  final MarkerShape shape;

  /// First letter of the animal's name; empty when the marker has no letter.
  final String initial;
}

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

/// One marker per activity of [day], with the animal's initial: what Home and
/// the reminders calendar count. An activity whose animal is not known here
/// still counts.
List<DayMarker> activityMarkersForDay(
  List<ReminderEntry> reminders,
  List<PetProfile> pets,
  DateTime day,
) {
  return [
    for (final reminder in reminders)
      if (reminderActiveOnDay(reminder, day)) _activityMarker(reminder, petOfReminder(pets, reminder)),
    for (final pet in petsWithBirthdayOn(pets, day))
      DayMarker(
        color: pet.identityColor,
        shape: MarkerShape.dot,
        initial: pet.name.trim().isEmpty ? '' : pet.name.trim().characters.first.toUpperCase(),
      ),
  ];
}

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

DayMarker _activityMarker(ReminderEntry reminder, PetProfile? pet) {
  final name = (pet?.name ?? reminder.petName).trim();
  return DayMarker(
    color: pet?.identityColor ?? AppColors.secondary,
    shape: reminder.kind == EventKind.course ? MarkerShape.pill : MarkerShape.dot,
    initial: name.isEmpty ? '' : name.characters.first.toUpperCase(),
  );
}

/// The colour of the course running on [day], for the continuous band under the
/// day's number (it stays visible when the day has more activities and its mark
/// shows only how many); null when no course runs that day.
Color? courseBandColorOnDay(List<ReminderEntry> reminders, List<PetProfile> pets, DateTime day) {
  for (final reminder in reminders) {
    if (reminder.kind == EventKind.course && reminderActiveOnDay(reminder, day)) {
      return AppIdentityColors.shown(petOfReminder(pets, reminder)?.identityColor ?? AppColors.secondary);
    }
  }
  return null;
}

/// The band itself: full width of its day, so that neighbouring days of one
/// course read as one continuous strip.
class DayBand extends StatelessWidget {
  const DayBand({super.key, required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 3,
        child: color == null ? null : ColoredBox(color: color!),
      );
}

/// The mark of a day: one activity shows the animal's initial in a ring of its
/// colour (round, or longer for a course), more than one how many they are.
/// Never the colour alone: the letter, the number and the shape say it too.
class DayMark extends StatelessWidget {
  const DayMark({super.key, required this.markers, this.size});

  final List<DayMarker> markers;

  /// Height of the mark; by default it grows with the text it holds.
  final double? size;

  /// What a mark takes at the text size in use, within what a calendar column
  /// can take at 320 px.
  static double sizeOf(BuildContext context) =>
      math.min(MediaQuery.textScalerOf(context).scale(12) * 1.9, 34);

  @override
  Widget build(BuildContext context) {
    final height = size ?? sizeOf(context);
    final single = markers.length == 1 ? markers.single : null;
    final initial = single?.initial ?? '';
    final counted = initial.isEmpty;
    final course = single?.shape == MarkerShape.pill && !counted;
    return Container(
      width: course ? height * 1.3 : height,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: course ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: course ? BorderRadius.circular(height * 0.28) : null,
        // A count is a filled badge, so it is not read as a day number (12 or 2).
        color: counted ? AppColors.secondaryStrong : AppColors.secondarySoft,
        border: Border.all(
          color: counted ? AppColors.secondaryStrong : AppIdentityColors.shown(single!.color),
          width: counted ? 1 : 2,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          counted ? '${markers.length}' : initial,
          maxLines: 1,
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: 12,
            height: 1,
            fontWeight: FontWeight.w700,
            color: counted ? AppColors.surface : AppColors.text,
          ),
        ),
      ),
    );
  }
}

/// The same mark next to the animal's name (a filter, a legend).
class PetInitialMark extends StatelessWidget {
  const PetInitialMark({super.key, required this.pet});

  final PetProfile pet;

  @override
  Widget build(BuildContext context) {
    final name = pet.name.trim();
    return ExcludeSemantics(
      child: DayMark(
        markers: [
          DayMarker(
            color: pet.identityColor,
            shape: MarkerShape.dot,
            initial: name.isEmpty ? '' : name.characters.first.toUpperCase(),
          ),
        ],
      ),
    );
  }
}
