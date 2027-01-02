import '../../../shared/date/calendar_days.dart';
import '../../notifications/domain/notification_plan.dart' show doseTimesOf;
import '../data/reminder_answers_store.dart';
import '../data/reminders_repository.dart';
import 'clock_time.dart';
import 'reminder_completion.dart';

/// Where a single dose of a course stands.
enum DoseState {
  /// Its time has not come: nothing to say about it yet, it can only be moved.
  ahead,

  /// From shortly before its time on, until the owner answers.
  open,
  given,
  notGiven,

  /// «Non ricordo».
  unknown,

  /// Nothing was answered and nothing is asked: it came before the course was entered,
  /// before the app kept the single doses, or the course was ended.
  unasked,
}

/// A dose of a course: entered once with its course, then an event of its own, with its
/// day, its time and its answer (owner, 2 January 2027).
class CourseDose {
  const CourseDose({
    required this.course,
    required this.planned,
    required this.time,
    required this.state,
    required this.opensAt,
    this.movedTo,
    this.givenAt,
  });

  final ReminderEntry course;

  /// Its day and time in the course: what it is known by, also once moved.
  final DateTime planned;

  /// "HH:mm"; empty for a course without hours, which has one dose a day.
  final String time;
  final DoseState state;

  /// From when it can be answered about.
  final DateTime opensAt;

  /// This dose only: moved, or put off («Ricordamelo più tardi»).
  final DateTime? movedTo;

  /// When it was given, as the owner said.
  final DateTime? givenAt;

  /// When it is waited for.
  DateTime get at => movedTo ?? planned;
  DateTime get day => dayOnly(planned);
  bool get hasTime => time.isNotEmpty;
  bool get isOpen => state == DoseState.open;
  bool get isToCome => state == DoseState.ahead;
  bool get isAnswered =>
      state == DoseState.given || state == DoseState.notGiven || state == DoseState.unknown;

  /// Its time has come and nobody answered.
  bool waits(DateTime now) => isOpen && !at.isAfter(now);

  /// Near enough to its time that «Fatta» can only mean now. Later the app would have to
  /// guess the hour, and asks.
  bool isNow(DateTime now) =>
      isOpen && (hasTime ? !now.isAfter(at.add(kDoseJustNow)) : isSameDay(planned, now));

  /// Told apart from every other: «`course`-20270102-0800».
  String get key => doseKey(course.id, planned, time);
}

/// How long before its time a dose can be marked.
const kDoseWindow = Duration(hours: 1);

/// How long after its time one tap still means «now». It was an hour until build 68: a
/// dose given on time and marked 26 minutes later took the wrong hour (owner, 2 Jan).
const kDoseJustNow = Duration(minutes: 15);

String doseKey(String courseId, DateTime planned, String time) => [
      courseId,
      isoDate(planned).replaceAll('-', ''),
      if (time.isNotEmpty) time.replaceAll(':', ''),
    ].join('-');

/// When a reminder made by the form was entered: its id says it. Null for any other.
DateTime? reminderEnteredAt(ReminderEntry reminder) {
  final micros = int.tryParse(RegExp(r'^promemoria-(\d{16})$').firstMatch(reminder.id)?.group(1) ?? '');
  return micros == null ? null : DateTime.fromMicrosecondsSinceEpoch(micros);
}

/// The doses of one course as they stand [now]: the only place that settles it, for Home,
/// the calendars, the notifications, the red marks and the phone's widget.
class CourseDoses {
  CourseDoses(
    this.course, {
    required this.now,
    Iterable<AnsweredOccurrence> answers = const [],
    this.askedFrom,
  })  : _times = doseTimesOf(course),
        _answers = [
          for (final answer in answers)
            if (answer.reminderId == course.id && !answer.concluded) answer,
        ];

  final ReminderEntry course;
  final DateTime now;

  /// The days before this one are not asked about: the app did not keep the doses then.
  final DateTime? askedFrom;
  final List<({int hour, int minute})> _times;
  final List<AnsweredOccurrence> _answers;

  late final DateTime firstDay = dayOnly(course.dueAt);
  late final DateTime lastDay = occurrenceDay(course);

  /// Half of the shortest gap between two doses, at most [kDoseWindow]: with drops every
  /// hour, the next one is not «a little early».
  late final Duration _early = () {
    var shortest = kDoseWindow * 2;
    for (final (index, time) in _times.indexed) {
      final next = _times[(index + 1) % _times.length];
      var gap = (next.hour - time.hour) * 60 + next.minute - time.minute;
      if (gap <= 0) gap += 24 * 60;
      if (Duration(minutes: gap) < shortest) shortest = Duration(minutes: gap);
    }
    return shortest ~/ 2;
  }();

  final Map<DateTime, List<CourseDose>> _days = {};

  /// Those of [day], by time; none outside the course.
  List<CourseDose> on(DateTime day) => _days[dayOnly(day)] ??= _on(dayOnly(day));

  List<CourseDose> get today => on(now);

  /// Every dose, from the first day to the last.
  Iterable<CourseDose> get all sync* {
    for (var day = firstDay; !day.isAfter(lastDay); day = addCalendarDays(day, 1)) {
      yield* on(day);
    }
  }

  /// Those of the days before today still to answer about.
  List<CourseDose> get pastOpen => [
        for (var day = firstDay;
            day.isBefore(dayOnly(now)) && !day.isAfter(lastDay);
            day = addCalendarDays(day, 1))
          for (final dose in on(day))
            if (dose.isOpen) dose,
      ];

  /// Nothing left to wait for.
  bool get isOver => !all.any((dose) => dose.isOpen || dose.isToCome);

  CourseDose? find(DateTime day, String time) =>
      on(day).where((dose) => dose.time == time).firstOrNull;

  /// The dose before and the one after [dose], in the whole course.
  ({DateTime? before, DateTime? after}) around(CourseDose dose) {
    DateTime? before, after;
    for (final day in [addCalendarDays(dose.day, -1), dose.day, addCalendarDays(dose.day, 1)]) {
      for (final other in on(day)) {
        if (other.planned.isBefore(dose.planned)) before = other.at;
        if (after == null && other.planned.isAfter(dose.planned)) after = other.at;
      }
    }
    return (before: before, after: after);
  }

  List<CourseDose> _on(DateTime day) {
    if (day.isBefore(firstDay) || day.isAfter(lastDay)) return const [];
    final planned = [
      for (final time in _times) DateTime(day.year, day.month, day.day, time.hour, time.minute),
    ];
    String timeOf(int index) => course.doseTimes.isEmpty
        ? ''
        : formatClockTime(_times[index].hour, _times[index].minute);

    final answered = List<AnsweredOccurrence?>.filled(planned.length, null);
    final moved = List<DateTime?>.filled(planned.length, null);
    final strays = <AnsweredOccurrence>[], older = <AnsweredOccurrence>[];
    for (final answer in _answers) {
      if (answer.dose == null) {
        if (isSameDay(answer.at, day)) older.add(answer);
        continue;
      }
      if (!isSameDay(answer.dueAt, day)) continue;
      final index = [for (var i = 0; i < planned.length; i++) timeOf(i)].indexOf(answer.dose!);
      if (answer.movedTo != null) {
        if (index != -1) moved[index] = answer.movedTo;
      } else if (index == -1) {
        strays.add(answer);
      } else {
        answered[index] = answer;
      }
    }
    // The hours of the course were changed after a dose was answered: it is still that
    // dose, now the nearest one.
    for (final stray in strays) {
      if (stray.answer == DoseAnswer.reopened) continue;
      int? nearest;
      for (var i = 0; i < planned.length; i++) {
        if (answered[i] != null) continue;
        if (nearest == null ||
            planned[i].difference(stray.dueAt).abs() <
                planned[nearest].difference(stray.dueAt).abs()) {
          nearest = i;
        }
      }
      if (nearest != null) answered[nearest] = stray;
    }
    // Before 2 January 2027 an answer did not say which dose it was about: each goes to
    // the first one that had come WHEN it was given. What is left over was the same dose
    // said twice, and never ticks one still to come.
    for (final answer in older) {
      for (var i = 0; i < planned.length; i++) {
        if (answered[i] == null && !answer.at.isBefore(planned[i].subtract(_early))) {
          answered[i] = answer;
          break;
        }
      }
    }

    final entered = reminderEnteredAt(course);
    return [
      for (var i = 0; i < planned.length; i++)
        () {
          final at = planned[i];
          final movedTo = moved[i];
          // Without an hour it is a thing of the whole day.
          final opensAt = course.doseTimes.isEmpty
              ? day
              : (movedTo != null && movedTo.isBefore(at) ? movedTo : at).subtract(_early);
          final answer = answered[i];
          final asked = !course.isDone &&
              (entered == null || !at.isBefore(entered)) &&
              (isSameDay(at, now) || askedFrom == null || !at.isBefore(dayOnly(askedFrom!)));
          final state = switch (answer?.kind) {
            DoseAnswer.given => DoseState.given,
            DoseAnswer.notGiven => DoseState.notGiven,
            DoseAnswer.unknown => DoseState.unknown,
            // Opened again by the owner: asked about, whenever it was.
            DoseAnswer.reopened when !course.isDone =>
              now.isBefore(opensAt) ? DoseState.ahead : DoseState.open,
            _ when !asked => DoseState.unasked,
            _ => now.isBefore(opensAt) ? DoseState.ahead : DoseState.open,
          };
          return CourseDose(
            course: course,
            planned: at,
            time: timeOf(i),
            state: state,
            opensAt: opensAt,
            movedTo: movedTo,
            givenAt: state == DoseState.given ? answer!.at : null,
          );
        }(),
    ];
  }
}

/// The day and time [hour]:[minute] says about [dose], whose own may be near midnight: the
/// nearest to it that [allowed] accepts; null when none does.
DateTime? doseMoment(CourseDose dose, int hour, int minute, bool Function(DateTime at) allowed) {
  if (!dose.hasTime) {
    // Of the whole day: no hour of its own to be near to.
    final at = DateTime(dose.planned.year, dose.planned.month, dose.planned.day, hour, minute);
    return allowed(at) ? at : null;
  }
  final near = [
    for (final shift in const [0, -1, 1])
      DateTime(dose.planned.year, dose.planned.month, dose.planned.day + shift, hour, minute),
  ].where(allowed).toList()
    ..sort((a, b) => a
        .difference(dose.planned)
        .abs()
        .compareTo(b.difference(dose.planned).abs()));
  final found = near.firstOrNull;
  return found == null || found.difference(dose.planned).abs() > const Duration(hours: 18)
      ? null
      : found;
}

/// The doses of a day as its entry of the medical history keeps them, apart from the
/// owner's note: `doses:08:00=08:05;20:00=-;14:00=?`.
const _metaPrefix = 'doses:';

String dosesMeta(List<CourseDose> doses) =>
    _metaPrefix +
    [
      for (final dose in doses)
        if (dose.isAnswered)
          '${dose.time}=${switch (dose.state) {
            DoseState.given => formatClockTime(dose.givenAt!.hour, dose.givenAt!.minute),
            DoseState.notGiven => '-',
            _ => '?',
          }}',
    ].join(';');

/// What [dosesMeta] wrote; empty for any other text.
List<({String time, DoseAnswer answer, String givenAt})> parseDosesMeta(String meta) {
  if (!meta.startsWith(_metaPrefix)) return const [];
  return [
    for (final part in meta.substring(_metaPrefix.length).split(';'))
      if (part.contains('='))
        (
          time: part.substring(0, part.indexOf('=')),
          answer: switch (part.substring(part.indexOf('=') + 1)) {
            '-' => DoseAnswer.notGiven,
            '?' => DoseAnswer.unknown,
            _ => DoseAnswer.given,
          },
          givenAt: part.substring(part.indexOf('=') + 1),
        ),
  ];
}
