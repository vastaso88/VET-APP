import 'dart:math' as math;

import '../../../l10n/date_formats.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/date/calendar_days.dart';
import '../../home/application/home_today.dart';
import '../../notifications/domain/notification_plan.dart';
import '../../pets/domain/pet_figure.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/reminder_calendar.dart';
import 'island_pictures.dart';
import 'scene_days.dart';

/// How many days the «Oggi» widget can go on by itself while the app is closed.
/// After them it says to open the app, rather than that there is nothing to do.
const todayWidgetDays = 7;

/// How far ahead the widget looks for what comes after today, and how much of it.
const _aheadDays = 30;
const _aheadRows = 5;

/// More rows than anyone scrolls on a home screen.
const _mostRows = 30;

/// What the «Oggi» widget shows on each of the coming days, as TodayWidgetPlan.kt reads
/// it:
///  - `until`: the first day it knows nothing about;
///  - `days`: for each day its line («Oggi: 3 cose da fare»), how many things there are
///    to do and the rows: first the late ones, then those of the day, then the next ones.
///
/// The things to do of a day are exactly those of Home ([HomeToday]) on that day, late
/// ones included: the widget can never say that there is nothing while Home lists
/// something (owner, 2026-12-28: a late antiparasitic was missing). The days after today
/// are as they will be if nothing is marked in the meantime.
///
/// Of a reminder only the time, the title, the animal and its drawn figure leave the app:
/// no note, no category, no id. A medicine course never gives its name.
Map<String, Object> todayWidgetPlan({
  required List<ReminderEntry> reminders,
  required List<PetProfile> petsWithMemorial,
  required DateTime now,
  List<AnsweredOccurrence> answers = const [],
  DateTime? askedFrom,
}) {
  final today = dayOnly(now);
  final pets = [for (final pet in petsWithMemorial) if (!pet.isMemorial) pet];
  return {
    'until': isoDay(addCalendarDays(today, todayWidgetDays)),
    'days': {
      for (var index = 0; index < todayWidgetDays; index++)
        isoDay(addCalendarDays(today, index)): _day(
          HomeToday.from(
            reminders,
            petsWithMemorial,
            index == 0 ? now : addCalendarDays(today, index),
            answers: answers,
            askedFrom: askedFrom,
          ),
          addCalendarDays(today, index),
          pets,
        ),
    },
  };
}

Map<String, Object> _day(HomeToday home, DateTime day, List<PetProfile> pets) {
  final l10n = appL10n;
  final count = home.toDoCount;
  final rows = [
    for (final reminder in home.overdue)
      _row(reminder, pets, kind: 'late', when: l10n.homeOverdueLabel),
    for (final (:course, :doses) in home.pastDoses)
      _row(course, pets, kind: 'late', when: l10n.dosesPast(doses.length)),
    for (final item in home.toDo)
      _row(
        item.reminder,
        pets,
        kind: 'today',
        when: item.timeLabel.isEmpty ? l10n.homeNowAllDay : item.timeLabel,
        minute: item.arcMinute,
      ),
    for (final (:at, :reminder) in _ahead(home, day))
      _row(
        reminder,
        pets,
        kind: 'next',
        when: isSameDay(at, addCalendarDays(day, 1))
            ? l10n.homeNowTomorrow(_timeOf(reminder))
            : formatAppShortDay(at),
      ),
  ];
  return {
    'line': homeTodayLineOf(l10n, home),
    'count': count,
    'rows': rows.sublist(0, math.min(rows.length, _mostRows)),
  };
}

String _timeOf(ReminderEntry reminder) {
  final time = homeTimeLabel(reminder);
  return time.isEmpty ? appL10n.homeNowAllDay : time;
}

/// What comes after [day], the soonest first: each reminder once, and none that is
/// already among the things to do.
List<({DateTime at, ReminderEntry reminder})> _ahead(HomeToday home, DateTime day) {
  final listed = {
    for (final reminder in home.overdue) reminder.id,
    for (final (:course, doses: _) in home.pastDoses) course.id,
    for (final item in home.toDo) item.reminder.id,
  };
  final last = addCalendarDays(day, _aheadDays);
  final found = <({DateTime at, ReminderEntry reminder})>[];
  for (final reminder in home.open) {
    if (listed.contains(reminder.id)) continue;
    // Of a course (one that has not begun) this is the first day.
    for (final at in reminderOccurrences(reminder, last)) {
      if (!dayOnly(at).isAfter(day)) continue;
      found.add((at: at, reminder: reminder));
      break;
    }
  }
  found.sort((a, b) => a.at.compareTo(b.at));
  return found.sublist(0, math.min(found.length, _aheadRows));
}

Map<String, Object> _row(
  ReminderEntry reminder,
  List<PetProfile> pets, {
  required String kind,
  required String when,
  int? minute,
}) {
  final pet = petOfReminder(pets, reminder);
  return {
    'kind': kind,
    'when': when,
    'title': reminder.kind == EventKind.course ? appL10n.medCatTherapyOne : reminder.title,
    'pet': pet?.name ?? reminder.petName,
    'figure': pet == null ? 'paw' : resourceName(animalFigureOf(pet.species, pet.breed)),
    if (minute != null) 'minute': minute,
  };
}
