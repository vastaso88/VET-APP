import '../../../shared/date/calendar_days.dart';
import '../../notifications/domain/notification_plan.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../../l10n/date_formats.dart';
import '../../reminders/domain/clock_time.dart';
import '../../reminders/domain/memorial_reminders.dart';
import '../../reminders/domain/reminder_calendar.dart';
import '../../reminders/domain/reminder_completion.dart';

/// What Home says about today, read once from the reminders and shared by the
/// header, the strip of days and the block of today, so the three never
/// disagree.
class HomeToday {
  const HomeToday._({
    required this.open,
    required this.todayOpen,
    required this.overdue,
    required this.todayDone,
    required this.next,
  });

  /// Builds it from the reminders as loaded (done ones included) at [now].
  /// Those of animals in Ricordi are left out, as everywhere on Home.
  factory HomeToday.from(
    List<ReminderEntry> loaded,
    List<PetProfile> petsWithMemorial,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final active = remindersOfActivePets(loaded, petsWithMemorial);
    final open = openReminders(active)..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final todayOpen = [
      for (final reminder in open)
        if (reminderActiveOnDay(reminder, today)) reminder,
    ]..sort((a, b) => homeMinuteOfDay(a).compareTo(homeMinuteOfDay(b)));
    // Earlier days not closed yet: they stay in sight, as «in ritardo», until
    // marked «Fatto» (a reminder that reached its time must not just vanish at midnight).
    final overdue = [
      for (final reminder in open)
        if (occurrenceDay(reminder).isBefore(today) && isAwaitingConfirmation(reminder, now))
          reminder,
    ];
    final todayDone = [
      for (final reminder in active)
        if (reminder.isDone && reminderActiveOnDay(reminder, today)) reminder,
    ]..sort((a, b) => homeMinuteOfDay(a).compareTo(homeMinuteOfDay(b)));
    return HomeToday._(
      open: open,
      todayOpen: todayOpen,
      overdue: overdue,
      todayDone: todayDone,
      next: _nextFor(
        todayOpen,
        overdue,
        open,
        now,
        [for (final pet in petsWithMemorial) if (!pet.isMemorial) pet],
      ),
    );
  }

  /// Every open reminder, by due date: what the calendar strip marks.
  final List<ReminderEntry> open;

  /// The open reminders of today, those without a time first, then by time:
  /// what the «Oggi» panel lists and the header line counts.
  final List<ReminderEntry> todayOpen;

  /// Open reminders of earlier days that were never marked done, oldest first.
  final List<ReminderEntry> overdue;

  /// How many things Home counts for today: today's open ones and the overdue.
  int get toDoCount => todayOpen.length + overdue.length;

  /// Today's reminders already closed, by time. A repeating reminder that was done moves
  /// on to its next date, so it is no longer counted here: the number is the
  /// best the stored reminders can tell.
  final List<ReminderEntry> todayDone;

  /// Whether «1 di 3 fatte» can be said. Not with a course under way: a day of it that was
  /// done is written in the animal's history only, and the count would say it was not.
  bool get canCountDone => !todayOpen.any((reminder) => reminder.kind == EventKind.course);

  int get doneToday => todayDone.length;

  /// What heads the block of today; null when there is nothing to do next, or
  /// when what is left is late: the head then counts it and its row says so.
  final ReminderEntry? next;

  /// What there was to do today, done and still open: the late ones count, as in
  /// [toDoCount], so «1 cosa da fare» never stands beside «1 di 1 fatta».
  int get totalToday => doneToday + toDoCount;
}

/// The first open reminder of today, also when its time has already passed
/// (it is still to be done); with nothing left today and nothing late, the
/// first one coming within 24 hours: tomorrow never covers what is late
/// (col-est-navigazione, 24 Dec). When today still has only a running course, no card:
/// tomorrow's activity would sit beside the header's «Oggi: 1 cosa da fare»
/// and today's ring (col-telefono, 9 Dec).
///
/// A course still under way is left out: it is one reminder for all its days,
/// and «Fatto» would close every day still to come. It stays in the «Oggi»
/// list and in the reminders, where its days can be seen. So is a reminder
/// whose animal is not among [pets] (the card shows the animal).
ReminderEntry? _nextFor(
  List<ReminderEntry> todayOpen,
  List<ReminderEntry> overdue,
  List<ReminderEntry> open,
  DateTime now,
  List<PetProfile> pets,
) {
  bool eligible(ReminderEntry reminder) =>
      !keepsRunningWhenNotDone(reminder, now) && petOfReminder(pets, reminder) != null;

  ReminderEntry? best;
  for (final reminder in todayOpen) {
    if (!eligible(reminder)) continue;
    if (best == null || _nowOrder(reminder) < _nowOrder(best)) best = reminder;
  }
  if (best != null) return best;
  if (todayOpen.isNotEmpty || overdue.isNotEmpty) return null;

  final limit = now.add(const Duration(hours: 24));
  for (final reminder in open) {
    if (!eligible(reminder)) continue;
    final due = reminderTime(reminder);
    if (!due.isAfter(now) || due.isAfter(limit)) continue;
    if (best == null || due.isBefore(reminderTime(best))) best = reminder;
  }
  return best;
}

/// Minute of the day «Adesso» orders today's reminders by: an all-day one
/// counts from 09:00, like its notification.
int _nowOrder(ReminderEntry reminder) {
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
