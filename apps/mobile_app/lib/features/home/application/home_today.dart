import '../../../shared/date/calendar_days.dart';
import '../../notifications/domain/notification_plan.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../../l10n/date_formats.dart';
import '../../../l10n/l10n.dart';
import '../../reminders/domain/clock_time.dart';
import '../../reminders/domain/course_doses.dart';
import '../../reminders/domain/memorial_reminders.dart';
import '../../reminders/domain/reminder_calendar.dart';
import '../../reminders/domain/reminder_completion.dart';

/// One line of today: a reminder, or a single dose of a course.
class HomeItem {
  const HomeItem(this.reminder, {required this.done, this.dose});

  /// For a repeating reminder done today, which has moved on to its next date, a copy with
  /// the date it had: open the real one by its id. Of a dose, its course.
  final ReminderEntry reminder;
  final CourseDose? dose;

  /// Dealt with. Of a dose: answered, whatever the answer ([given]).
  final bool done;

  bool get given => done && (dose == null || dose!.state == DoseState.given);

  /// Its time has come and it waits for «Fatto».
  bool waits(DateTime now) =>
      dose?.waits(now) ?? (!done && !reminderTime(reminder).isAfter(now));

  /// Where it stands on the way of the sun.
  int get arcMinute => dose == null ? homeArcMinute(reminder) : _minuteOf(dose!.at);

  /// Where it stands in the list, the same before and after its answer.
  int get listMinute => dose == null
      ? homeMinuteOfDay(reminder)
      : dose!.hasTime
          ? _minuteOf(dose!.planned)
          : 0;

  static int _minuteOf(DateTime at) => at.hour * 60 + at.minute;

  String get timeLabel {
    final one = dose;
    if (one == null) return homeTimeLabel(reminder);
    return one.hasTime ? formatDisplayTime(one.planned.hour, one.planned.minute) : '';
  }
}

/// The doses of the days before today nobody answered about, course by course.
typedef HomePastDoses = ({ReminderEntry course, List<CourseDose> doses});

/// What Home says about today, read once from the reminders and shared by the
/// header and the block of today, so the two never disagree.
class HomeToday {
  const HomeToday._({
    required this.open,
    required this.items,
    required this.overdue,
    required this.pastDoses,
    required this.next,
  });

  /// Builds it from the reminders as loaded (done ones included) at [now] and the
  /// [answers], which alone know of a repeating one that has moved on and of the doses of
  /// a course. Those of animals in Ricordi are left out, as everywhere on Home.
  factory HomeToday.from(
    List<ReminderEntry> loaded,
    List<PetProfile> petsWithMemorial,
    DateTime now, {
    List<AnsweredOccurrence> answers = const [],
    DateTime? askedFrom,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    List<AnsweredOccurrence> answersOf(ReminderEntry reminder) => [
          for (final answer in answers)
            if (answer.reminderId == reminder.id && isSameDay(answer.at, now)) answer,
        ];
    final active = remindersOfActivePets(loaded, petsWithMemorial);
    final courses = [
      for (final reminder in active)
        if (reminder.kind == EventKind.course)
          CourseDoses(reminder, now: now, answers: answers, askedFrom: askedFrom),
    ];
    final open = openReminders(active)..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    // Earlier days not closed yet: they stay in sight, as «in ritardo», until
    // marked «Fatto» (a reminder that reached its time must not just vanish at midnight).
    final overdue = [
      for (final reminder in open)
        if (reminder.kind != EventKind.course &&
            occurrenceDay(reminder).isBefore(today) &&
            isAwaitingConfirmation(reminder, now))
          reminder,
    ];
    final pastDoses = [
      for (final course in courses)
        if (course.pastOpen case final doses when doses.isNotEmpty)
          (course: course.course, doses: doses),
    ];
    // In order of time, done or not: a row never moves under the finger.
    final items = [
      for (final course in courses)
        for (final dose in course.today)
          if (dose.state != DoseState.unasked)
            HomeItem(course.course, dose: dose, done: dose.isAnswered),
      for (final reminder in open)
        if (reminder.kind != EventKind.course && reminderActiveOnDay(reminder, today))
          HomeItem(reminder, done: false),
      for (final reminder in active)
        if (reminder.kind != EventKind.course)
          if (_doneToday(reminder, answersOf(reminder), today) case final done?)
            HomeItem(done, done: true),
    ];
    final order = {for (final (index, item) in items.indexed) item: index};
    items.sort((a, b) {
      final byTime = a.listMinute.compareTo(b.listMinute);
      return byTime != 0 ? byTime : order[a]!.compareTo(order[b]!);
    });
    return HomeToday._(
      open: open,
      items: items,
      overdue: overdue,
      pastDoses: pastDoses,
      next: _nextFor(
        [for (final item in items) if (!item.done) item],
        overdue.isNotEmpty || pastDoses.isNotEmpty,
        open,
        now,
        [for (final pet in petsWithMemorial) if (!pet.isMemorial) pet],
      ),
    );
  }

  /// [reminder] as it was done today, given today's [answers] about it; null when it was
  /// not. One of an earlier day ticked today belongs to that day, not to today (owner,
  /// 30 Dec), unless the owner said it was done today. One done on a day that was not its
  /// own stands at the time it was done.
  static ReminderEntry? _doneToday(
    ReminderEntry reminder,
    List<AnsweredOccurrence> answers,
    DateTime today,
  ) {
    // A single event opened again is to be done, whatever was answered before.
    if (!reminder.isDone && reminder.kind == EventKind.spot) return null;
    if (answers.isEmpty) {
      return reminder.isDone && reminderActiveOnDay(reminder, today) ? reminder : null;
    }
    final answer = answers.where((answer) => answer.done).lastOrNull;
    if (answer == null || dayOnly(answer.doneOn ?? answer.dueAt).isBefore(today)) return null;
    return reminder.copyWith(
      isDone: true,
      dueAt: isSameDay(answer.dueAt, today) ? answer.dueAt : answer.at,
    );
  }

  /// Every open reminder, by due date.
  final List<ReminderEntry> open;

  /// All of today, done and to do, those without a time first, then by time.
  final List<HomeItem> items;

  /// Open reminders of earlier days that were never marked done, oldest first.
  final List<ReminderEntry> overdue;

  final List<HomePastDoses> pastDoses;

  Iterable<HomeItem> get toDo => items.where((item) => !item.done);

  /// How many things Home counts for today: today's open ones and the late ones, the
  /// doses of the days before once for each course.
  int get toDoCount => toDo.length + overdue.length + pastDoses.length;

  /// What was done today; a dose not given, or not remembered, is not.
  int get doneToday => items.where((item) => item.given).length;

  /// Nothing waits any more, but not all of it was given.
  bool get allMarked => toDoCount == 0 && items.any((item) => !item.given);

  /// How many wait for an answer now.
  int toMarkCount(DateTime now) =>
      items.where((item) => item.waits(now)).length + overdue.length + pastDoses.length;

  /// The time of the next one still to come today, when it has one.
  String? nextTime(DateTime now) => toDo
      .where((item) => !item.waits(now) && item.timeLabel.isNotEmpty)
      .map((item) => item.timeLabel)
      .firstOrNull;

  /// What heads the block of today; null when there is nothing to do next, or
  /// when what is left is late: the head then counts it and its row says so.
  final ReminderEntry? next;

  /// What there was to do today, done and still open: the late ones count, as in
  /// [toDoCount], so «1 cosa da fare» never stands beside «1 di 1 fatta».
  int get totalToday => items.length + overdue.length + pastDoses.length;
}

/// The first open reminder of today, also when its time has already passed
/// (it is still to be done); with nothing left today and nothing late, the
/// first one coming within 24 hours: tomorrow never covers what is late
/// (col-est-navigazione, 24 Dec). When today still has only a running course, no card:
/// tomorrow's activity would sit beside the header's «Oggi: 1 cosa da fare»
/// and today's ring (col-telefono, 9 Dec).
///
/// Nor when a dose comes first: the doses stay in the list, each with its own circle, and
/// «Prossimo» would not be true. Nor for a reminder whose animal is not among [pets] (the
/// card shows the animal).
ReminderEntry? _nextFor(
  List<HomeItem> toDo,
  bool late,
  List<ReminderEntry> open,
  DateTime now,
  List<PetProfile> pets,
) {
  bool eligible(ReminderEntry reminder) =>
      reminder.kind != EventKind.course && petOfReminder(pets, reminder) != null;

  HomeItem? first;
  for (final item in toDo) {
    if (item.dose == null && !eligible(item.reminder)) continue;
    if (first == null || item.arcMinute < first.arcMinute) first = item;
  }
  if (first != null && first.dose == null) return first.reminder;
  if (toDo.isNotEmpty || late) return null;

  final limit = now.add(const Duration(hours: 24));
  ReminderEntry? best;
  for (final reminder in open) {
    if (!eligible(reminder)) continue;
    final due = reminderTime(reminder);
    if (!due.isAfter(now) || due.isAfter(limit)) continue;
    if (best == null || due.isBefore(reminderTime(best))) best = reminder;
  }
  return best;
}

/// «Oggi: 3 cose da fare»; with nothing left «tutto fatto», or «tutto segnato» when a dose
/// was not given.
String homeTodayLineOf(AppLocalizations l10n, HomeToday today) => today.toDoCount > 0
    ? l10n.homeTodayLine(today.toDoCount)
    : today.allMarked
        ? l10n.homeTodayAllMarked
        : today.doneToday > 0
            ? l10n.homeTodayAllDone
            : l10n.homeTodayLine(0);

/// Minute of the day «Adesso» orders today's reminders by, and where they stand on the
/// way of the sun: an all-day one counts from 09:00, like its notification.
int homeArcMinute(ReminderEntry reminder) {
  if (reminder.doseTimes.isNotEmpty) return homeMinuteOfDay(reminder);
  final due = reminderTime(reminder);
  return due.hour * 60 + due.minute;
}

/// Where the activity falls in the day; those without a time come first.
int homeMinuteOfDay(ReminderEntry reminder) {
  if (reminder.doseTimes.isNotEmpty) {
    final first = parseClockTime(reminder.doseTimes.first);
    if (first != null) return first.hour * 60 + first.minute;
  }
  if (reminder.isAllDay) return 0;
  return reminder.dueAt.hour * 60 + reminder.dueAt.minute;
}

/// "11:00", the dose times of a course, or nothing for an all-day activity.
String homeTimeLabel(ReminderEntry reminder) {
  if (reminder.doseTimes.isNotEmpty) return formatDoseTimesForDisplay(reminder.doseTimes);
  if (reminder.isAllDay) return '';
  return formatDisplayTime(reminder.dueAt.hour, reminder.dueAt.minute);
}

/// Whether [reminder] falls on the day after [now] (for «Domani, 08:00»).
bool homeIsTomorrow(ReminderEntry reminder, DateTime now) =>
    isSameDay(reminder.dueAt, addCalendarDays(DateTime(now.year, now.month, now.day), 1));
