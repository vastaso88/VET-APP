import '../../../shared/date/calendar_days.dart';
import '../../medical_records/data/medical_records_repository.dart';
import '../../medical_records/domain/history_event.dart';
import '../../medical_records/domain/pet_condition.dart';
import '../../pets/domain/pet_models.dart';
import '../data/reminder_answers_store.dart';
import '../data/reminders_repository.dart';
import '../domain/done_event.dart';
import '../domain/reminder_calendar.dart';
import '../domain/reminder_category.dart';
import '../domain/reminder_completion.dart';
import 'calendar_activities.dart';

/// Something of an animal's past, as its calendar tells it: where its note is kept and
/// what can be opened from it.
class PastActivity {
  const PastActivity({required this.day, this.reminder, this.record, this.condition, this.event});

  final DateTime day;

  /// The reminder it came from, while there still is one.
  final ReminderEntry? reminder;

  /// Its entry in the medical history: the note is the entry's own.
  final MedicalRecordEntry? record;
  final PetConditionEntry? condition;

  /// Its row on the account; null for one ticked on this phone before the account kept them.
  final DoneEvent? event;

  String get title =>
      record?.title ?? condition?.name ?? event?.title ?? reminder?.title ?? '';
  String get notes => record?.notes ?? condition?.notes ?? event?.notes ?? '';
}

/// The calendar of one animal, future and past (owner, 30 Dec): its reminders, what was
/// done even if the reminder is no longer there, and its medical history. Each thing is
/// there once, however many places know about it.
class PetCalendar {
  PetCalendar._(this.entries, this._activities, this._pastById, this._records, this._events);

  factory PetCalendar.of({
    required PetProfile pet,
    required List<ReminderEntry> reminders,
    required DateTime now,
    List<AnsweredOccurrence> answers = const [],
    Iterable<MedicalRecordEntry> records = const [],
    Iterable<PetConditionEntry> conditions = const [],
    Iterable<DoneEvent> events = const [],
    DateTime? askedFrom,
  }) {
    final recordsById = {
      for (final record in records)
        if (recordIsOfPet(record, pet)) record.id: record,
    };
    final eventsById = {
      for (final event in events)
        if (event.petId == pet.id) event.id: event,
    };
    final activities = CalendarActivities.of(
      [for (final reminder in reminders) if (reminderIsOfPet(reminder, pet)) reminder],
      now: now,
      answers: answers,
      askedFrom: askedFrom,
      recordIds: [
        ...recordsById.keys,
        for (final event in eventsById.values) if (event.isDone) event.id,
      ],
    );

    /// Whether what [id] says (`reminder-…` or `done-…`) is already in the calendar as a
    /// day of its reminder.
    bool shown(String id) {
      final done = CalendarActivities.parseDoneId(id);
      return done != null &&
          activities.entries.any((entry) =>
              entry.id == done.reminderId &&
              reminderActiveOnDay(entry, done.day) &&
              // A course is one bar, whatever the ticks on its days.
              (entry.kind == EventKind.course || entry.isDone));
    }

    final past = <String, PastActivity>{};
    final extra = <ReminderEntry>[];
    void add(String id, PastActivity activity, {ReminderCategory? category}) {
      past[id] = activity;
      extra.add(ReminderEntry(
        id: id,
        petName: pet.name,
        petId: pet.id,
        title: activity.title,
        kind: EventKind.spot,
        dueAt: activity.day,
        allDay: true,
        isDone: true,
        category: category ?? ReminderCategory.other,
      ));
    }

    for (final item in buildHistoryEvents(records: recordsById.values, conditions: conditions)) {
      final day = item.date;
      final record = item.record;
      if (day == null || (record != null && shown(record.id))) continue;
      final category = item.category;
      add(
        'past-${item.id}',
        PastActivity(day: day, record: record, condition: item.condition),
        category: category == null ? null : ReminderCategory.fromRecordCategory(category),
      );
    }
    for (final event in eventsById.values) {
      if (!event.isDone || shown(event.id)) continue;
      // A dose is under its course, or in the day's entry of the history.
      if ((event.dose ?? '').isNotEmpty) {
        final day = isoDate(event.dueOn).replaceAll('-', '');
        if (recordsById.containsKey('reminder-${event.reminderId}-$day') ||
            shown('done-${event.reminderId}-$day')) {
          continue;
        }
      }
      // Opened again, or moved back there: it is to be done.
      if (activities.entries.any((entry) =>
          entry.id == event.reminderId &&
          !entry.isDone &&
          isSameDay(occurrenceDay(entry), event.dueOn))) {
        continue;
      }
      add('past-event:${event.id}', PastActivity(day: event.dueOn, event: event),
          category: event.category);
    }
    return PetCalendar._(
        [...activities.entries, ...extra], activities, past, recordsById, eventsById);
  }

  /// What the calendar draws; those of the past only are made up from the history.
  final List<ReminderEntry> entries;

  final CalendarActivities _activities;
  final Map<String, PastActivity> _pastById;
  final Map<String, MedicalRecordEntry> _records;
  final Map<String, DoneEvent> _events;

  bool doneOn(ReminderEntry entry, DateTime day) => _activities.doneOn(entry, day);

  /// What is known of [entry], one of [entries], done on [day].
  PastActivity past(ReminderEntry entry, DateTime day) {
    final known = _pastById[entry.id];
    if (known != null) return known;
    final on = entry.kind == EventKind.course ? dayOnly(day) : occurrenceDay(entry);
    return PastActivity(
      day: on,
      reminder: entry,
      record: _records[completedRecordId(entry, on: on)],
      event: _events[DoneEvent.idFor(entry.id, on)] ??
          // Of a course the note is on one of the doses of the day.
          (entry.kind == EventKind.course
              ? _events.values
                  .where((event) =>
                      event.reminderId == entry.id &&
                      isSameDay(event.dueOn, on) &&
                      event.notes.isNotEmpty)
                  .firstOrNull
              : null),
    );
  }
}

/// What [answers] say was done, for the account (see DoneEventsRepository.fillOnce). The
/// clinical ones are already in the medical history.
List<DoneEvent> doneEventsOnThisPhone(
  List<ReminderEntry> reminders,
  List<AnsweredOccurrence> answers,
  List<PetProfile> pets,
) {
  final byId = {for (final reminder in reminders) reminder.id: reminder};
  return [
    for (final answer in answers)
      if (byId[answer.reminderId] case final reminder?)
        if (answer.done && answer.dose == null && !reminder.effectiveCategory.isClinical)
          if (petOfReminder(pets, reminder) case final pet?)
            DoneEvent.of(
              reminder,
              petId: pet.id,
              doneAt: answer.at,
              on: dayOnly(reminder.kind == EventKind.course ? answer.at : answer.dueAt),
            ),
  ];
}
