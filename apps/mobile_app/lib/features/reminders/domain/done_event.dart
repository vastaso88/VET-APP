import '../../../shared/date/calendar_days.dart';
import '../data/reminder_answers_store.dart';
import '../data/reminders_repository.dart';
import 'course_doses.dart';
import 'reminder_category.dart';
import 'reminder_completion.dart';

/// An activity that was done and is not an entry of the animal's medical history (visits,
/// exams, vaccines and therapies are: their note is the entry's own). It stays when the
/// reminder it came from is deleted.
///
/// A dose of a course is here whatever it is about, given or not ([answer]): that is how
/// the owner's other phones know of it.
class DoneEvent {
  const DoneEvent({
    required this.id,
    required this.petId,
    required this.reminderId,
    required this.title,
    required this.kind,
    required this.dueOn,
    this.category,
    this.doneAt,
    this.notes = '',
    this.answer,
    this.dose,
  });

  /// What was answered about a dose of [course].
  factory DoneEvent.ofDose(ReminderEntry course, AnsweredOccurrence answer,
          {required String petId}) =>
      DoneEvent(
        id: 'done-${doseKey(course.id, answer.dueAt, answer.dose!)}',
        petId: petId,
        reminderId: course.id,
        title: course.title,
        kind: EventKind.course,
        category: course.category,
        dueOn: dayOnly(answer.dueAt),
        doneAt: answer.answer == DoseAnswer.given ? answer.at : null,
        answer: answer.answer,
        dose: answer.dose,
      );

  /// [reminder] done at [doneAt]; [on] is the day it is about, when not that of the
  /// current occurrence (a day of a course).
  factory DoneEvent.of(
    ReminderEntry reminder, {
    required String petId,
    required DateTime doneAt,
    DateTime? on,
    String notes = '',
  }) {
    final day = dayOnly(on ?? occurrenceDay(reminder));
    return DoneEvent(
      id: idFor(reminder.id, day),
      petId: petId,
      reminderId: reminder.id,
      title: reminder.title,
      kind: reminder.kind,
      category: reminder.category,
      dueOn: day,
      doneAt: doneAt,
      notes: notes,
    );
  }

  /// The same activity of the same day has one id: said twice, it is still one.
  static String idFor(String reminderId, DateTime day) =>
      'done-$reminderId-${isoDate(day).replaceAll('-', '')}';

  /// As long as the database takes.
  static const maxNotes = 1000;

  final String id;
  final String petId;
  final String reminderId;
  final String title;
  final EventKind kind;
  final ReminderCategory? category;

  /// The day it was due.
  final DateTime dueOn;

  /// Null once it was opened again («Segna da fare»): it is not shown, its note waits.
  final DateTime? doneAt;
  final String notes;

  /// Of a dose, what was answered; null for anything else.
  final DoseAnswer? answer;

  /// "HH:mm" of a dose; empty when its course has no hours.
  final String? dose;

  bool get isDone => doneAt != null;

  DoneEvent copyWith({String? notes}) => DoneEvent(
        id: id,
        petId: petId,
        reminderId: reminderId,
        title: title,
        kind: kind,
        category: category,
        dueOn: dueOn,
        doneAt: doneAt,
        notes: notes ?? this.notes,
        answer: answer,
        dose: dose,
      );
}
