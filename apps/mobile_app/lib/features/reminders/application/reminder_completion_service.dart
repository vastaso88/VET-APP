import 'package:flutter/foundation.dart';

import '../../../l10n/date_formats.dart';
import '../../../l10n/l10n.dart';
import '../../medical_records/data/medical_records_repository.dart';
import '../../pets/data/pet_demo_store.dart';
import '../data/done_events_repository.dart';
import '../data/reminder_answers_store.dart';
import '../data/reminder_postponement_store.dart';
import '../data/reminders_repository.dart';
import '../domain/done_event.dart';
import '../domain/reminder_category.dart';
import '../domain/reminder_completion.dart';
import '../domain/reminder_postponement.dart';

/// "Fatto? Registralo nello storico": what each answer does to the reminder and
/// to the pet's cartella clinica.
///
/// * [confirmDone] - a clinical reminder writes a record (category, type, the
///   real date, the owner's notes); then the reminder moves on (next due date
///   of a repeating one, finished otherwise). A non-clinical one leaves a done event,
///   with the notes, for the calendar of its animal.
///   On a course with days still to come it records that day and nothing else
///   changes.
/// * [concludeCourse] - "Concludi il ciclo": the owner ends a course early.
/// * [dismiss] - "Non fatto": same moving on, no record; a course that has not
///   ended yet stays as it is, every day of it.
/// * [postpone] - "Rimanda": the reminder does not change; a notification rings at
///   the moment the owner chose and the question comes back from then on.
///
/// Nothing here ever completes a reminder by itself: deleting a record later
/// leaves the reminder as it is (it already moved on), so it never "completes
/// again" on its own.
class ReminderCompletionService {
  ReminderCompletionService({
    RemindersRepository? reminders,
    MedicalRecordsRepository? records,
    ReminderPostponementStore? postponements,
    ReminderAnswersStore? answers,
    DoneEventsRepository? events,
    DateTime Function()? now,
  })  : _reminders = reminders ?? RemindersRepository(),
        _records = records ?? MedicalRecordsRepository(),
        _postponements = postponements ?? ReminderPostponementStore.instance,
        _answers = answers ?? ReminderAnswersStore.instance,
        _events = events ?? DoneEventsRepository(),
        _now = now ?? DateTime.now;

  final RemindersRepository _reminders;
  final MedicalRecordsRepository _records;
  final ReminderPostponementStore _postponements;
  final ReminderAnswersStore _answers;
  final DoneEventsRepository _events;
  final DateTime Function() _now;

  /// The entries of a course's day written over by a second «Fatto» of the same day (two
  /// doses a day), by id: [undo] puts them back instead of deleting the first one too.
  final Map<String, MedicalRecordEntry> _writtenOver = {};

  /// The done events written through this service, by reminder: what [undo] takes away. The
  /// second dose of a day is not here, the first one stays.
  final Map<String, String> _writtenEvents = {};

  /// The reminders whose answer, given through this service, is in [_answers].
  final Set<String> _noted = {};

  /// The record written for [reminder]'s current occurrence, or null when its
  /// category is not clinical (nothing is written then).
  ///
  /// The owner sees it done at once, without waiting for the server. There the
  /// record goes first: if it cannot be saved the reminder is as it was again and
  /// the owner can try again; if the reminder then fails to save, trying again
  /// rewrites the same record (its id is fixed, see [completedRecordId]).
  /// Throws [MedicalRecordSaveException] / [ReminderSyncException].
  Future<MedicalRecordEntry?> confirmDone(
    ReminderEntry reminder, {
    required ReminderCategory category,
    required DateTime eventDate,
    String? title,
    String? subtype,
    String notes = '',
  }) async {
    final now = _now();
    MedicalRecordEntry? record;
    final recordCategory = category.recordCategory;
    if (recordCategory != null) {
      record = MedicalRecordEntry(
        id: completedRecordId(reminder, on: courseGoesOn(reminder, now) ? eventDate : null),
        petName: reminder.petName,
        // The reminder's pet by id: two pets may share a name.
        petId: reminder.petId,
        title: (title ?? reminder.title).trim().isEmpty ? reminder.title : (title ?? reminder.title).trim(),
        subtitle: '',
        meta: '',
        badge: '',
        // Stored with the record, so written in the language in use now.
        detailSource: appL10n.medicalRecordSourceFromReminder,
        createdAt: _formatCreatedAt(now),
        category: recordCategory,
        subtype: subtype,
        eventDate: DateTime(eventDate.year, eventDate.month, eventDate.day),
        notes: notes.trim(),
        createdOn: now,
        timeline: const [],
      );
    }
    final entry = record;
    final petId = reminder.petId ?? PetDemoStore.instance.byName(reminder.petName)?.id;
    final event = entry != null || petId == null
        ? null
        : DoneEvent.of(
            reminder.copyWith(category: category),
            petId: petId,
            doneAt: now,
            on: courseGoesOn(reminder, now) ? eventDate : null,
            notes: notes.trim(),
          );

    final confirmed = reminder.copyWith(
      category: category,
      subtype: subtype,
      clearSubtype: subtype == null,
    );
    await _saveAnswered(
      reminder,
      advanceReminder(confirmed, now),
      // The dose of yesterday told today is of yesterday.
      courseGoesOn(reminder, now)
          ? DateTime(eventDate.year, eventDate.month, eventDate.day, now.hour, now.minute)
          : now,
      done: true,
      doneOn: entry?.eventDate,
      first: entry == null
          ? (event == null ? null : () => _noteEvent(reminder, event))
          : () async {
              final sameDay =
                  courseGoesOn(reminder, now) ? await _recordWithId(entry.id) : null;
              await _records.saveRecord(entry);
              if (sameDay != null) _writtenOver[entry.id] = sameDay;
            },
    );
    await _forgetPostponement(reminder);
    return record;
  }

  /// The mark on the animal's calendar never stands between the owner and «Fatto»: should
  /// the server refuse it or not answer, the reminder is done all the same.
  Future<void> _noteEvent(ReminderEntry reminder, DoneEvent event) async {
    try {
      await _recordEvent(reminder, event);
    } catch (error) {
      debugPrint('done event not recorded: $error');
    }
  }

  Future<void> _recordEvent(ReminderEntry reminder, DoneEvent event) async {
    final already = reminder.kind == EventKind.course &&
        (await _eventsOf(event.petId)).any((one) => one.id == event.id && one.isDone);
    await _events.record(event);
    if (already) {
      _writtenEvents.remove(reminder.id);
    } else {
      _writtenEvents[reminder.id] = event.id;
    }
  }

  /// Unread, nothing is known to be there.
  Future<List<DoneEvent>> _eventsOf(String petId) async {
    try {
      return await _events.load(petId: petId);
    } catch (_) {
      return const [];
    }
  }

  /// Saves [after] with the answer about [before] noted first: the save tells the
  /// pages at once, and Home would lose sight of what was just done.
  /// [first]: see [RemindersRepository.saveReminder].
  Future<void> _saveAnswered(ReminderEntry before, ReminderEntry after, DateTime at,
      {required bool done, DateTime? doneOn, Future<void> Function()? first}) async {
    await _answers.add(AnsweredOccurrence(
        reminderId: before.id, dueAt: before.dueAt, at: at, done: done, doneOn: doneOn));
    _noted.add(before.id);
    try {
      await _reminders.saveReminder(after, first: first);
    } catch (_) {
      await _forgetAnswer(before);
      rethrow;
    }
  }

  Future<void> _forgetAnswer(ReminderEntry reminder) async {
    if (_noted.remove(reminder.id)) await _answers.removeLast(reminder.id);
  }

  /// "Non fatto": the occurrence is closed without a record. Returns false when
  /// the reminder stays as it was: a course that has not ended yet keeps all
  /// its days (see [keepsRunningWhenNotDone]); after its last day it closes.
  Future<bool> dismiss(ReminderEntry reminder) async {
    final now = _now();
    if (keepsRunningWhenNotDone(reminder, now)) {
      // The dose of now was answered: its red mark goes.
      await _answers.add(AnsweredOccurrence(
          reminderId: reminder.id, dueAt: reminder.dueAt, at: now, done: false));
      await _forgetPostponement(reminder);
      return false;
    }
    await _saveAnswered(reminder, advanceReminder(reminder, now), now, done: false);
    await _forgetPostponement(reminder);
    return true;
  }

  /// "Concludi il ciclo": the days left go, at the owner's request. The days
  /// already recorded stay in the Storico.
  Future<void> concludeCourse(ReminderEntry course) async {
    await _saveAnswered(course, course.copyWith(isDone: true), _now(), done: true);
    await _forgetPostponement(course);
  }

  /// "Annulla" right after an answer: [before] is the reminder as it was, [written]
  /// the record the answer added, which goes too (or back to what it was before, see
  /// [_writtenOver]). Nothing to do for a reminder
  /// deleted meanwhile.
  Future<void> undo(ReminderEntry before, {MedicalRecordEntry? written}) async {
    await _forgetAnswer(before);
    if (written != null) {
      final earlier = _writtenOver.remove(written.id);
      earlier == null
          ? await _records.deleteRecord(written.id)
          : await _records.saveRecord(earlier);
    }
    if (_writtenEvents.remove(before.id) case final event?) {
      await _events.takeBack(event, forGood: true);
    }
    final all = await _reminders.loadReminders();
    if (all.any((reminder) => reminder.id == before.id)) await _reminders.saveReminder(before);
  }

  /// Throws [MedicalRecordSaveException] when the history cannot be read: writing over an
  /// entry without knowing it would make «Annulla» delete it.
  Future<MedicalRecordEntry?> _recordWithId(String id) async {
    try {
      return (await _records.loadRecords()).where((record) => record.id == id).firstOrNull;
    } catch (_) {
      throw MedicalRecordSaveException(appL10n.medicalSaveFailed);
    }
  }

  /// "Segna da fare": [reminder] is open again. What it left in the pet's history
  /// stays, being the owner's to delete; returns whether there is any.
  Future<bool> reopen(ReminderEntry reminder) async {
    await _answers.removeLast(reminder.id);
    await _reminders.saveReminder(reminder.copyWith(isDone: false));
    await _events.takeBack(DoneEvent.idFor(reminder.id, occurrenceDay(reminder)));
    if (!reminder.effectiveCategory.isClinical) return false;
    try {
      final records = await _records.loadRecords();
      return records.any((record) => record.id.startsWith('reminder-${reminder.id}-'));
    } catch (_) {
      // The reminder is open: that the history could not be read changes nothing.
      return false;
    }
  }

  /// "Rimanda": the owner is reminded at [until]. Neither the reminder's date nor
  /// its state changes; NotificationScheduler follows the store and schedules the
  /// notification.
  Future<void> postpone(ReminderEntry reminder, DateTime until) =>
      _postponements.save(reminder, toMinute(until), now: _now());

  /// Until when the question about [reminder]'s current occurrence is on hold.
  Future<DateTime?> postponedUntil(ReminderEntry reminder) => _postponements.load(reminder);

  Future<void> _forgetPostponement(ReminderEntry reminder) => _postponements.forget(reminder);

  static String _formatCreatedAt(DateTime date) {
    final months = appShortMonths();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hour:$minute';
  }
}
