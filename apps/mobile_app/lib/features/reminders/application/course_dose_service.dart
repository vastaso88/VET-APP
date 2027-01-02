import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/date/calendar_days.dart';
import '../../medical_records/data/medical_records_repository.dart';
import '../../pets/data/pet_demo_store.dart';
import '../data/done_events_repository.dart';
import '../data/reminder_answers_store.dart';
import '../data/reminders_repository.dart';
import '../domain/course_doses.dart';
import '../domain/done_event.dart';
import '../domain/reminder_completion.dart';
import 'reminder_completion_service.dart';

/// What became of an answer once the account was told.
sealed class DoseSaved {
  const DoseSaved();
}

/// On the account, or kept on this phone until the server is reached.
class DoseKept extends DoseSaved {
  const DoseKept();
}

/// Another phone of the owner had already said it was given, at [givenAt]: that stays.
class DoseAlreadyGiven extends DoseSaved {
  const DoseAlreadyGiven(this.givenAt);

  final DateTime givenAt;
}

/// The server said no: the answer was taken back.
class DoseRefused extends DoseSaved {
  const DoseRefused(this.message);

  final String message;
}

/// The single doses of the courses: each answer is about one of them and can be changed at
/// any time.
///
/// The phone has it at once, the account after: a row of the done events for each dose,
/// which the owner's other phones read ([sync]); for a clinical course also one entry a
/// day in the medical history, with the hours apart from the owner's note. Without network
/// the answer stays and is sent later: a dose that went back to «to do» would invite a
/// second one.
class CourseDoseService {
  CourseDoseService({
    RemindersRepository? reminders,
    MedicalRecordsRepository? records,
    DoneEventsRepository? events,
    ReminderAnswersStore? answers,
    DateTime Function()? now,
  })  : _reminders = reminders ?? RemindersRepository(),
        _records = records ?? MedicalRecordsRepository(),
        _events = events ?? DoneEventsRepository(),
        _answers = answers ?? ReminderAnswersStore.instance,
        _now = now ?? DateTime.now;

  final RemindersRepository _reminders;
  final MedicalRecordsRepository _records;
  final DoneEventsRepository _events;
  final ReminderAnswersStore _answers;
  final DateTime Function() _now;

  /// How far back the answers of the other phones are read.
  static const _lookBack = 120;

  /// One thing at a time towards the account, or the slower of two would win.
  static Future<void> _queue = Future<void>.value();

  CourseDoses dosesOf(ReminderEntry course) => CourseDoses(course,
      now: _now(), answers: _answers.answers, askedFrom: _answers.askedFrom);

  /// Answers about [doses], all of one course: on the phone when this returns, with what
  /// the account says of it in [saved]. [givenAt] only for [DoseAnswer.given].
  Future<({Future<DoseSaved> saved})> answer(List<CourseDose> doses, DoseAnswer answer,
      {DateTime? givenAt}) async {
    final before = {for (final dose in doses) dose.key: _known(dose)};
    await _answers.putDoses([
      for (final dose in doses)
        AnsweredOccurrence.dose(
          reminderId: dose.course.id,
          dueAt: dose.planned,
          dose: dose.time,
          answer: answer,
          at: answer == DoseAnswer.given ? givenAt ?? _now() : dose.planned,
          pending: before[dose.key] == null ? DosePending.first : DosePending.change,
        ),
    ]);
    final course = doses.first.course;
    return (
      saved: _enqueue(() async {
        await _closeOrReopen(course);
        try {
          final given = await _send(course.id);
          final mine = doses.map((dose) => dose.key).toSet();
          final other = given.where((one) => mine.contains(_keyOf(one))).firstOrNull;
          return other == null ? const DoseKept() : DoseAlreadyGiven(other.at);
        } on ReminderSyncException catch (error) {
          if (!error.refused) return const DoseKept();
          await _answers.removeWhere((one) => doses.any((dose) => _isAnswerTo(one, dose)));
          await _answers.putDoses(before.values.nonNulls.toList());
          await _closeOrReopen(course);
          return DoseRefused(error.message);
        }
      })
    );
  }

  /// This dose only is waited for at [at]; the others keep their time. On this phone.
  Future<void> move(CourseDose dose, DateTime at) => _answers.putDoses([
        AnsweredOccurrence.moved(
          reminderId: dose.course.id,
          dueAt: dose.planned,
          dose: dose.time,
          movedTo: DateTime(at.year, at.month, at.day, at.hour, at.minute),
        ),
      ]);

  Future<void> undoMove(CourseDose dose, {DateTime? before}) => before == null
      ? _answers.removeWhere(
          (one) => one.movedTo != null && one.isAbout(dose.course.id, dose.planned, dose.time))
      : move(dose, before);

  /// Sends what is still only on this phone and brings what was answered on the others.
  /// Best-effort: what fails is tried again the next time.
  Future<void> sync() => _enqueue(() async {
        try {
          await _answers.ensureLoaded();
          final courses = [
            for (final reminder in await _reminders.loadReminders())
              if (reminder.kind == EventKind.course) reminder,
          ];
          if (courses.isEmpty) return;
          final waiting = {
            for (final one in _answers.answers)
              if (one.pending != null) one.reminderId,
          };
          for (final id in waiting) {
            try {
              await _send(id);
            } on ReminderSyncException catch (error) {
              if (!error.refused) rethrow;
              debugPrint('dose refused: $id');
            }
          }
          await _bring(courses);
        } catch (_) {}
      });

  Future<T> _enqueue<T>(Future<T> Function() task) {
    final done = _queue.then((_) => task());
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }

  AnsweredOccurrence? _known(CourseDose dose) =>
      _answers.answers.where((one) => _isAnswerTo(one, dose)).lastOrNull;

  static bool _isAnswerTo(AnsweredOccurrence one, CourseDose dose) =>
      one.movedTo == null && one.isAbout(dose.course.id, dose.planned, dose.time);

  static String _keyOf(AnsweredOccurrence one) => doseKey(one.reminderId, one.dueAt, one.dose!);

  Future<ReminderEntry?> _course(String id) async => (await _reminders.loadReminders())
      .where((one) => one.id == id && one.kind == EventKind.course)
      .firstOrNull;

  /// A course ends with the answer to its last dose, and is open again when one of them is.
  Future<void> _closeOrReopen(ReminderEntry shown) async {
    try {
      final course = await _course(shown.id);
      if (course == null) return;
      final doses = dosesOf(course.isDone ? course.copyWith(isDone: false) : course);
      final ended = _answers.answers.any((one) => one.reminderId == course.id && one.concluded);
      if (!course.isDone && doses.isOver) {
        await _reminders.saveReminder(course.copyWith(isDone: true));
      } else if (course.isDone && !ended && !doses.isOver) {
        await _reminders.saveReminder(course.copyWith(isDone: false));
      }
    } on ReminderSyncException {
      // Its doses are all answered: it asks nothing more, and closes the next time.
    }
  }

  /// Writes the answers of [courseId] still to be sent. Returns those that another phone
  /// had already given.
  Future<List<AnsweredOccurrence>> _send(String courseId) async {
    final waiting = [
      for (final one in _answers.answers)
        if (one.reminderId == courseId && one.pending != null) one,
    ];
    if (waiting.isEmpty) return const [];
    final course = await _course(courseId);
    final petId =
        course == null ? null : course.petId ?? PetDemoStore.instance.byName(course.petName)?.id;
    if (course == null || petId == null) {
      await _answers.putDoses([for (final one in waiting) one.settled]);
      return const [];
    }

    final elsewhere = <AnsweredOccurrence>[];
    if (waiting.any((one) => one.pending == DosePending.first)) {
      final there = {
        for (final event in await _read(waiting))
          if (event.answer == DoseAnswer.given) event.id: event,
      };
      for (final one in waiting) {
        if (one.pending != DosePending.first) continue;
        final event = there[DoneEvent.ofDose(course, one, petId: petId).id];
        if (event == null || event.doneAt == one.at) continue;
        elsewhere.add(AnsweredOccurrence.dose(
          reminderId: one.reminderId,
          dueAt: one.dueAt,
          dose: one.dose!,
          answer: DoseAnswer.given,
          at: event.doneAt!,
        ));
      }
      await _answers.putDoses(elsewhere);
    }
    final known = elsewhere.map(_keyOf).toSet();
    final mine = [
      for (final one in waiting)
        if (!known.contains(_keyOf(one))) one,
    ];
    for (final one in mine) {
      await _events.record(DoneEvent.ofDose(course, one, petId: petId));
    }
    if (course.effectiveCategory.isClinical) {
      for (final day in {for (final one in mine) dayOnly(one.dueAt)}) {
        await _writeDay(course, petId, day);
      }
    }
    // Changed again while it was on its way: that one still has to go.
    final now = _answers.answers.toSet();
    await _answers.putDoses([
      for (final one in mine)
        if (now.contains(one)) one.settled,
    ]);
    return elsewhere;
  }

  Future<List<DoneEvent>> _read(List<AnsweredOccurrence> waiting) async {
    final days = [for (final one in waiting) dayOnly(one.dueAt)]..sort();
    try {
      return await _events.load(from: days.first);
    } catch (_) {
      throw ReminderSyncException(appL10n.remindersSyncErrorBody);
    }
  }

  /// The entry of that day in the medical history, with the hours of its doses. Nothing of
  /// what the owner wrote or attached there is touched.
  Future<void> _writeDay(ReminderEntry course, String petId, DateTime day) async {
    final doses = dosesOf(course).on(day);
    final now = _now();
    try {
      await _records.saveDoseDay(
        MedicalRecordEntry(
          id: completedRecordId(course, on: day),
          petName: course.petName,
          petId: petId,
          title: course.title,
          subtitle: '',
          meta: dosesMeta(doses),
          badge: '',
          // Stored with the record, so written in the language in use now.
          detailSource: appL10n.medicalRecordSourceFromReminder,
          createdAt: recordCreatedAtLabel(now),
          category: course.effectiveCategory.recordCategory!,
          subtype: course.subtype,
          eventDate: day,
          createdOn: now,
          timeline: const [],
        ),
        given: doses.any((dose) => dose.state == DoseState.given),
      );
    } on MedicalRecordSaveException catch (error) {
      throw ReminderSyncException(error.message);
    }
  }

  /// The account knows better than this phone, but for what has not been sent yet. What the
  /// account does not have takes nothing away.
  Future<void> _bring(List<ReminderEntry> courses) async {
    final byId = {for (final course in courses) course.id: course};
    final from = addCalendarDays(dayOnly(_now()), -_lookBack);
    final here = {
      for (final one in _answers.answers)
        if (one.dose != null && one.movedTo == null) _keyOf(one): one,
    };
    final news = <AnsweredOccurrence>[];
    for (final event in await _events.load(from: from)) {
      final course = byId[event.reminderId];
      final answer = event.answer, dose = event.dose;
      if (course == null || answer == null || dose == null) continue;
      // Of before the doses were told apart: it says only the day.
      if (dose.isEmpty && course.doseTimes.isNotEmpty) continue;
      final planned = _plannedAt(course, event.dueOn, dose);
      if (planned == null) continue;
      final at = event.doneAt ?? planned;
      final known = here[doseKey(course.id, planned, dose)];
      if (known != null &&
          (known.pending != null || (known.answer == answer && known.at == at))) {
        continue;
      }
      news.add(AnsweredOccurrence.dose(
          reminderId: course.id, dueAt: planned, dose: dose, answer: answer, at: at));
    }
    await _answers.putDoses(news);
    for (final id in {for (final one in news) one.reminderId}) {
      await _closeOrReopen(byId[id]!);
    }
  }

  static DateTime? _plannedAt(ReminderEntry course, DateTime day, String dose) {
    if (dose.isEmpty) return CourseDoses(course, now: day).on(day).firstOrNull?.planned;
    final hour = int.tryParse(dose.substring(0, 2)), minute = int.tryParse(dose.substring(3));
    return hour == null || minute == null
        ? null
        : DateTime(day.year, day.month, day.day, hour, minute);
  }
}
