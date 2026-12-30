import 'dart:math' as math;

import '../../../shared/date/calendar_days.dart';
import '../../notifications/domain/notification_plan.dart';
import '../data/reminders_repository.dart';
import 'clock_time.dart';

/// How far back an overdue reminder is still asked about on its own when the
/// app opens. Older ones are not forgotten (the list still offers "Fatto?"),
/// but a long-neglected reminder must not greet the owner with a dialog.
const kAutoPromptWindowDays = 7;

/// Pure rules of completing a reminder ("Fatto? Registralo nello storico").
/// Dates are wall-clock local DateTimes; all day arithmetic is calendar-based
/// (see shared/date/calendar_days.dart) so the clock changes of 29/03 and
/// 25/10 never move a day.

/// The day the current occurrence is about: the due day of a one-off or
/// repeating reminder, the last day of a course.
DateTime occurrenceDay(ReminderEntry reminder) {
  final start = DateTime(reminder.dueAt.year, reminder.dueAt.month, reminder.dueAt.day);
  if (reminder.kind == EventKind.course) {
    return addCalendarDays(start, (reminder.courseDurationDays ?? 1) - 1);
  }
  return start;
}

/// The moment from which the reminder is "reached": its time for a one-off or
/// repeating reminder (all-day ones count from 09:00, like their
/// notification), the midnight after the last day for a course.
DateTime completionDueAt(ReminderEntry reminder) {
  if (reminder.kind == EventKind.course) {
    return addCalendarDays(occurrenceDay(reminder), 1);
  }
  return reminderTime(reminder);
}

/// Whether [reminder] is still open: not completed, not closed by "Non fatto".
/// The one rule the reminders list, its calendar, Home's calendar and the pet's
/// Promemoria tab all use, so they never disagree about a reminder's state
/// (collaudo giro 2: the pet tab kept showing closed ones).
bool isOpenReminder(ReminderEntry reminder) => !reminder.isDone;

/// [reminders] that are still open (see [isOpenReminder]).
List<ReminderEntry> openReminders(Iterable<ReminderEntry> reminders) =>
    [for (final reminder in reminders) if (isOpenReminder(reminder)) reminder];

/// Whether "Non fatto" leaves [reminder] as it is: a course whose last day has
/// not ended yet. A course is one reminder with no record of single doses, so
/// closing it would take away every day still to come (collaudo giro 2: one
/// "Non fatto" on a course starting the next day emptied all six days).
bool keepsRunningWhenNotDone(ReminderEntry reminder, DateTime now) =>
    reminder.kind == EventKind.course && completionDueAt(reminder).isAfter(now);

/// A dose given this long before its time still counts as that dose.
const _earlyDose = Duration(hours: 1);

/// Whether «Fatto» on [reminder] is about today only: a course with days, or
/// doses of its last day, still to come. It then records the day and the course
/// goes on; ending it early is a choice of its own («Concludi il ciclo»,
/// collaudo giro 54: one «Fatto» on the first day took away the other three).
bool courseGoesOn(ReminderEntry reminder, DateTime now) {
  if (reminder.kind != EventKind.course) return false;
  final last = occurrenceDay(reminder);
  if (dayOnly(now).isBefore(last)) return true;
  return reminder.doseTimes.map(parseClockTime).nonNulls.any((time) =>
      DateTime(last.year, last.month, last.day, time.hour, time.minute)
          .isAfter(now.add(_earlyDose)));
}

/// The days of a course still to come after today: what «Concludi il ciclo»
/// takes away.
int courseDaysAfterToday(ReminderEntry reminder, DateTime now) {
  final dayBeforeStart = addCalendarDays(dayOnly(reminder.dueAt), -1);
  final from = dayOnly(now).isBefore(dayBeforeStart) ? dayBeforeStart : dayOnly(now);
  return math.max(0, calendarDaysBetween(from, occurrenceDay(reminder)));
}

/// A reminder that reached its time and was neither completed nor dismissed.
bool isAwaitingConfirmation(ReminderEntry reminder, DateTime now) =>
    !reminder.isDone && !completionDueAt(reminder).isAfter(now);

/// Whether the app should ask about [reminder] by itself right now: clinical,
/// reached and recently (see [kAutoPromptWindowDays]).
///
/// A postponed one ("Rimanda") is never asked about before [snoozedUntil]; from
/// then on it is, whatever it is about and whatever its due date: the owner chose
/// that moment, so the window of days counts from it.
bool shouldAutoPrompt(ReminderEntry reminder, DateTime now, {DateTime? snoozedUntil}) {
  if (reminder.isDone) return false;
  bool isRecent(DateTime since) => calendarDaysBetween(since, now) <= kAutoPromptWindowDays;
  if (snoozedUntil != null) {
    if (snoozedUntil.isAfter(now)) return false;
    if (isRecent(snoozedUntil)) return true;
  }
  if (!reminder.effectiveCategory.isClinical) return false;
  return isAwaitingConfirmation(reminder, now) && isRecent(completionDueAt(reminder));
}

/// The id of the record a completed occurrence writes. Built from the
/// reminder and the occurrence's day, so confirming the same occurrence twice
/// (a retry, a second tap) updates the same record instead of adding another.
/// It is also the link between the two: the id says which reminder made it.
///
/// [on] is the day recorded of a course that goes on (see [courseGoesOn]): one
/// entry for each day.
String completedRecordId(ReminderEntry reminder, {DateTime? on}) {
  final day = on ?? occurrenceDay(reminder);
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return 'reminder-${reminder.id}-${day.year}$month$date';
}

/// The day proposed as "when it happened": the occurrence's day, or today when
/// that is still ahead (completed early).
DateTime defaultEventDay(ReminderEntry reminder, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = occurrenceDay(reminder);
  return day.isAfter(today) ? today : day;
}

/// The due date after the current occurrence of a repeating reminder, or null
/// when the series ends there (and for anything that does not repeat).
/// Months keep the day of the month (clamped to short months) starting from the
/// current due date, so a monthly reminder started on the 31st settles on the
/// 28th after February - the rule of [addMonthsClamped].
DateTime? nextDueAfter(ReminderEntry reminder) {
  final unit = reminder.intervalUnit;
  final step = reminder.intervalValue ?? 0;
  if (reminder.kind != EventKind.recurring || unit == null || step <= 0) return null;

  if (reminder.recurrenceEnd == RecurrenceEnd.afterOccurrences &&
      (reminder.occurrenceCount ?? 0) <= 1) {
    return null;
  }
  final due = reminder.dueAt;
  final next = unit == IntervalUnit.months
      ? addMonthsClamped(due, step, anchorDay: reminder.anchorDay)
      : DateTime(due.year, due.month, due.day + step, due.hour, due.minute);

  final lastDay = reminder.recurrenceEnd == RecurrenceEnd.onDate ? reminder.recurrenceEndDate : null;
  if (lastDay != null &&
      DateTime(next.year, next.month, next.day)
          .isAfter(DateTime(lastDay.year, lastDay.month, lastDay.day))) {
    return null;
  }
  return next;
}

/// What a reminder becomes once its current occurrence is dealt with (done or
/// dismissed): a repeating one moves to its next due date after [now] (past
/// ones in between are skipped, not asked about one by one; each skipped one
/// counts against an occurrence limit), a course with days still to come stays
/// as it is, everything else is finished.
ReminderEntry advanceReminder(ReminderEntry reminder, DateTime now) {
  if (courseGoesOn(reminder, now)) return reminder;
  if (reminder.kind != EventKind.recurring) return reminder.copyWith(isDone: true);

  var current = reminder;
  // A daily reminder neglected for years is the worst case: bounded, then closed.
  for (var step = 0; step < 5000; step++) {
    final next = nextDueAfter(current);
    if (next == null) return current.copyWith(isDone: true);
    final remaining = current.recurrenceEnd == RecurrenceEnd.afterOccurrences
        ? (current.occurrenceCount ?? 1) - 1
        : null;
    current = current.copyWith(dueAt: next, occurrenceCount: remaining);
    // An all-day one lasts until its day ends: today's is still to come.
    final ahead = current.isAllDay
        ? !dayOnly(current.dueAt).isBefore(dayOnly(now))
        : current.dueAt.isAfter(now);
    if (ahead) return current;
  }
  return current.copyWith(isDone: true);
}
