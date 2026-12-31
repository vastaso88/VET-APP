import '../../../shared/date/calendar_days.dart';
import '../data/reminder_answers_store.dart';
import '../data/reminders_repository.dart';
import '../domain/reminder_completion.dart';

/// What the calendar draws: the open reminders and what was done, which stays on its
/// day with a tick (owner, 25 Dec). «Non fatto» leaves nothing.
///
/// A reminder keeps only its current state, so the days already done come from the
/// [answers] kept on this phone and from the ids of what they left on the account, which
/// every phone of the owner reads: the entries of the animal's history for the clinical
/// ones (see [completedRecordId]), the done events for the others (DoneEvent.idFor).
class CalendarActivities {
  const CalendarActivities._(this.entries, this._courseDays);

  factory CalendarActivities.of(
    List<ReminderEntry> loaded, {
    required DateTime now,
    List<AnsweredOccurrence> answers = const [],
    Iterable<String> recordIds = const [],
  }) {
    final today = dayOnly(now);
    final answersById = <String, List<AnsweredOccurrence>>{};
    for (final answer in answers) {
      (answersById[answer.reminderId] ??= []).add(answer);
    }
    final recordedById = <String, Set<DateTime>>{};
    for (final id in recordIds) {
      final done = parseDoneId(id);
      if (done != null) (recordedById[done.reminderId] ??= {}).add(done.day);
    }

    final open = <ReminderEntry>[];
    final done = <ReminderEntry>[];
    final courseDays = <String, Set<DateTime>>{};
    for (final reminder in loaded) {
      if (!reminder.isDone) open.add(reminder);
      final given = answersById[reminder.id] ?? const <AnsweredOccurrence>[];
      final recorded = recordedById[reminder.id] ?? const <DateTime>{};
      switch (reminder.kind) {
        case EventKind.spot:
          if (reminder.isDone && (given.isEmpty || given.last.done)) done.add(reminder);
        case EventKind.recurring:
          final due = dayOnly(reminder.dueAt);
          final last = given.lastOrNull;
          final dismissed = last != null && !last.done && isSameDay(last.dueAt, due);
          final days = {
            ...recorded,
            for (final answer in given)
              if (answer.done) dayOnly(answer.dueAt),
            // The last one of a series that has ended.
            if (reminder.isDone && !dismissed) due,
            // Opened again, or moved there by the owner: it is to be done.
          }..removeWhere((day) => !reminder.isDone && day == due);
          done.addAll([
            for (final day in days)
              reminder.copyWith(
                isDone: true,
                dueAt: DateTime(
                    day.year, day.month, day.day, reminder.dueAt.hour, reminder.dueAt.minute),
              ),
          ]);
        case EventKind.course:
          final doses = <DateTime, int>{};
          for (final answer in given.where((answer) => answer.done)) {
            doses.update(dayOnly(answer.at), (count) => count + 1, ifAbsent: () => 1);
          }
          final daily = reminder.doseTimes.isEmpty ? 1 : reminder.doseTimes.length;
          courseDays[reminder.id] = {
            for (final MapEntry(:key, :value) in doses.entries)
              if (value >= daily) key,
            // Recorded from another phone: how many times is not known.
            ...recorded.where((day) => !doses.containsKey(day)),
          };
          if (!reminder.isDone) break;
          if (given.isNotEmpty && !given.last.done) break;
          // Ended early («Concludi il ciclo»): the days after that were not done.
          final lastDay = given.isEmpty ? today : dayOnly(given.last.at);
          final length = calendarDaysBetween(dayOnly(reminder.dueAt), lastDay) + 1;
          if (length < 1) break;
          done.add(length < (reminder.courseDurationDays ?? 1)
              ? reminder.copyWith(courseDurationDays: length)
              : reminder);
      }
    }
    int byTime(ReminderEntry a, ReminderEntry b) => a.dueAt.compareTo(b.dueAt);
    return CalendarActivities._([...open..sort(byTime), ...done..sort(byTime)], courseDays);
  }

  /// `reminder-<id>-<yyyymmdd>` (an entry of the history) or `done-<id>-<yyyymmdd>`.
  static final _doneId = RegExp(r'^(?:reminder|done)-(.+)-(\d{8})$');

  /// The reminder and the day such an id is about; null for any other id.
  static ({String reminderId, DateTime day})? parseDoneId(String id) {
    final match = _doneId.firstMatch(id);
    return match == null
        ? null
        : (reminderId: match.group(1)!, day: DateTime.parse(match.group(2)!));
  }

  /// Those to do first, then those done ([ReminderEntry.isDone]): of a repeating one, a
  /// copy for each day it was done, with that date. Open the real one by its id.
  final List<ReminderEntry> entries;

  final Map<String, Set<DateTime>> _courseDays;

  /// Whether [reminder], one of [entries], was done on [day]: a course under way has its
  /// days done one by one.
  bool doneOn(ReminderEntry reminder, DateTime day) =>
      reminder.isDone ||
      (reminder.kind == EventKind.course &&
          (_courseDays[reminder.id]?.contains(dayOnly(day)) ?? false));
}
