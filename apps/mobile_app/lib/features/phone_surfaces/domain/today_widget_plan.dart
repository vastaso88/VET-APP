import '../../../l10n/date_formats.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/date/calendar_days.dart';
import '../../notifications/domain/notification_plan.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/memorial_reminders.dart';
import '../../reminders/domain/reminder_calendar.dart';
import '../../reminders/domain/reminder_completion.dart';
import '../../pets/domain/pet_figure.dart';
import 'island_pictures.dart';
import 'scene_days.dart';

/// How many days the «Oggi» widget can go on by itself while the app is closed.
/// After them it says to open the app, rather than that there is nothing to do.
const todayWidgetDays = 7;

/// What the «Oggi» widget may show in the coming days, as TodayWidgetPlan.kt
/// reads it:
///  - `until`: the first day it knows nothing about;
///  - `days`: the first open reminder of each day, with its hour, title, animal
///    and drawn figure. Nothing else of a reminder leaves the app: no note, no
///    category, no id;
///  - `courses`: the days with a medicine course and nothing else, where the
///    widget only says to open the app.
///
/// The same choice as the «next» of Home (home_today.dart): the first of today,
/// also when its hour has passed, or what comes within 24 hours; no animals in
/// Ricordi, no medicine course.
Map<String, Object> todayWidgetPlan({
  required List<ReminderEntry> reminders,
  required List<PetProfile> petsWithMemorial,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final until = addCalendarDays(today, todayWidgetDays);
  final pets = [for (final pet in petsWithMemorial) if (!pet.isMemorial) pet];
  final open = openReminders(remindersOfActivePets(reminders, petsWithMemorial))
    ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

  final first = <String, ({DateTime at, ReminderEntry reminder, PetProfile pet})>{};
  final courses = <String>{};
  for (final reminder in open) {
    final pet = petOfReminder(pets, reminder);
    if (pet == null) continue;
    if (reminder.kind == EventKind.course) {
      for (var index = 0; index < todayWidgetDays; index++) {
        final day = addCalendarDays(today, index);
        if (reminderActiveOnDay(reminder, day)) courses.add(isoDay(day));
      }
      continue;
    }
    for (final at in reminderOccurrences(reminder, until)) {
      if (at.isBefore(today) || !at.isBefore(until)) continue;
      final best = first[isoDay(at)];
      if (best == null || at.isBefore(best.at)) {
        first[isoDay(at)] = (at: at, reminder: reminder, pet: pet);
      }
    }
  }
  return {
    'until': isoDay(until),
    'days': {
      for (final day in first.keys.toList()..sort()) day: _entry(first[day]!),
    },
    'courses': [...courses.where((day) => !first.containsKey(day))]..sort(),
  };
}

Map<String, Object> _entry(({DateTime at, ReminderEntry reminder, PetProfile pet}) item) {
  final (:at, :reminder, :pet) = item;
  final l10n = appL10n;
  final time = reminder.isAllDay ? l10n.remindersAllDay : formatDisplayTime(at.hour, at.minute);
  return {
    'minute': at.hour * 60 + at.minute,
    'when': time,
    'tomorrow': l10n.homeNowTomorrow(time),
    'title': reminder.title,
    'pet': pet.name,
    'figure': resourceName(animalFigureOf(pet.species, pet.breed)),
  };
}
