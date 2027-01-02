import '../../../design_system/atoms/animal_figure.dart';
import '../../../l10n/l10n.dart';
import '../../pets/domain/pet_format.dart';
import '../../pets/domain/pet_models.dart';
import '../../pets/domain/pet_figure.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/course_doses.dart';
import '../../reminders/domain/memorial_reminders.dart';
import '../../../shared/date/calendar_days.dart';
import '../../../l10n/date_formats.dart';
import '../../reminders/domain/clock_time.dart';
import 'memory_notifications.dart';

/// The kinds of phone notification. The first three have their own switch in
/// Impostazioni; [memories] (Ricordi, docs/product/17_ricordi_animali.md) is
/// switched on and off per pet, on that pet's memorial page.
enum NotificationCategory {
  reminders,
  medicines,
  birthdays,
  memories;

  /// The hour was chosen by the owner, so the phone must ring exactly then.
  /// Birthdays and memories come at an hour of the app's own, where a few
  /// minutes more or less change nothing.
  bool get ringsAtChosenTime => this == reminders || this == medicines;
}

class NotificationPreferences {
  const NotificationPreferences({
    this.reminders = true,
    this.medicines = true,
    this.birthdays = true,
  });

  final bool reminders;
  final bool medicines;
  final bool birthdays;

  bool allows(NotificationCategory category) => switch (category) {
        NotificationCategory.reminders => reminders,
        NotificationCategory.medicines => medicines,
        NotificationCategory.birthdays => birthdays,
        // Chosen pet by pet in Ricordi, all off by default: no global switch.
        NotificationCategory.memories => true,
      };

  NotificationPreferences copyWith({bool? reminders, bool? medicines, bool? birthdays}) {
    return NotificationPreferences(
      reminders: reminders ?? this.reminders,
      medicines: medicines ?? this.medicines,
      birthdays: birthdays ?? this.birthdays,
    );
  }
}

/// One notification to put on the phone. [at] is a wall-clock time (what
/// the owner reads on the clock in Italy), turned into a real instant only
/// when scheduled — see notification_time_zone.dart.
class PlannedNotification {
  const PlannedNotification({
    required this.at,
    required this.title,
    required this.body,
    required this.category,
    this.payload,
    this.about,
    this.petId,
    this.figure = AnimalFigure.paw,
  });

  final DateTime at;
  final String title;
  final String body;
  final NotificationCategory category;

  /// The pet it is about, when known: lets the app take that pet's
  /// notifications out of the phone's notification shade the moment it is
  /// moved to Ricordi.
  final String? petId;

  /// The drawn figure next to the words (never the photo): the animal's kind.
  final AnimalFigure figure;

  /// «Fatto» and «Tra 1 ora» in the opened notification: on a reminder that is
  /// due, or due again. Never on a medicine: see [kCoursePayloadPrefix].
  bool get hasActions =>
      category == NotificationCategory.reminders &&
      (payload?.startsWith(kReminderPayloadPrefix) ?? false);

  PlannedNotification withFigure(AnimalFigure figure) => PlannedNotification(
        at: at,
        title: title,
        body: body,
        category: category,
        payload: payload,
        about: about,
        petId: petId,
        figure: figure,
      );

  /// What tapping the notification opens: `reminder:<id>` on the one that
  /// arrives when a reminder is due, or at the moment it was postponed to (it
  /// asks "Fatto?"), nothing otherwise.
  final String? payload;

  /// What it is about when a tap only opens the app ([payload] is null).
  final String? about;

  /// Written in its tag, so that the app knows what each notification in the shade
  /// is about (Android does not give the payload back).
  String? get subject => payload ?? about;

  @override
  String toString() => '$at · $title · $body';
}

/// Start of the payload of a notification that belongs to a reminder.
const kReminderPayloadPrefix = 'reminder:';

/// Start of the payload of a medicine dose: `course:<reminderId>`. A tap opens
/// the course's page, where its days are, and not "Fatto?" (which, for a course
/// under way, is about today only).
const kCoursePayloadPrefix = 'course:';

/// Start of [PlannedNotification.about] on the one of the evening before.
const kTomorrowSubjectPrefix = 'tomorrow:';

/// [PlannedNotification.about] of a birthday and of its heads-up.
const kBirthdaySubject = 'birthday';

/// The id each notification of [plan] is given on the phone: the same for the
/// same notification at every re-plan, different between notifications. Android
/// keys what a tap opens by this id and rewrites it when another notification
/// arrives with the same one: ids by position in the plan let a notification
/// already in the shade open another reminder after a re-plan.
List<int> notificationIds(List<PlannedNotification> plan) {
  final used = <int>{};
  return [
    for (final notification in plan) _freeId(_stableHash(_identity(notification)), used),
  ];
}

String _identity(PlannedNotification n) => [
      n.category.name,
      n.petId ?? '',
      n.payload ?? '',
      n.at.toIso8601String(),
      n.title,
    ].join('|');

/// FNV-1a over the UTF-16 code units, 31 bits (Android ids are positive ints).
int _stableHash(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    // × 16777619, in shifts: no product beyond 2^53 where ints are doubles (web).
    hash = (hash + (hash << 1) + (hash << 4) + (hash << 7) + (hash << 8) + (hash << 24)) &
        0xffffffff;
  }
  return hash & 0x7fffffff;
}

int _freeId(int id, Set<int> used) {
  var candidate = id;
  while (!used.add(candidate)) {
    candidate = (candidate + 1) & 0x7fffffff;
  }
  return candidate;
}

/// Start of the payload of a memory notification (Ricordi):
/// `memory:<petId>:birthday`, `memory:<petId>:walk:<walkId>`,
/// `memory:<petId>:photos`.
const kMemoryPayloadPrefix = 'memory:';

/// Memory notifications arrive at 10:00: not on waking up, not in the
/// evening (doc 17 §5.1).
const kMemoryNotificationHour = 10;

/// When an all-day reminder rings (never shown as its time), like a course
/// without dose times, and birthdays.
const kDefaultNotificationHour = 9;

/// The evening before a visit or vaccine, "Domani: ..." arrives at this hour.
const kDayBeforeHour = 18;

/// How far ahead repeating reminders and courses are expanded. The plan is
/// rebuilt every time the app opens or the data changes, so this only
/// limits what is waiting on the phone if the app stays closed for long.
const kPlanHorizon = Duration(days: 60);

/// Upper bound on scheduled notifications (the earliest ones are kept):
/// far below Android's per-app alarm limit (500) and iOS's 64.
const kMaxPlannedNotifications = 64;

/// Everything to notify from [now] on, earliest first, at most [maxCount].
/// Pure: same input, same plan — the scheduler cancels and re-schedules it
/// whole on every change.
List<PlannedNotification> planNotifications({
  required List<ReminderEntry> reminders,
  required List<PetProfile> pets,
  required DateTime now,
  NotificationPreferences preferences = const NotificationPreferences(),
  Duration horizon = kPlanHorizon,
  int maxCount = kMaxPlannedNotifications,
  Map<String, List<MemoryWalk>> favouriteWalksByPet = const {},
  Map<String, List<DateTime>> photoDatesByPet = const {},
  Map<String, DateTime> postponedUntilByReminder = const {},
  List<AnsweredOccurrence> answers = const [],
}) {
  // A calendar horizon: `now.add(Duration)` would count 24-hour days and slip an
  // hour across the summer-time change.
  final until = addCalendarDays(now, horizon.inDays);
  final planned = <PlannedNotification>[];
  final postponed = <PlannedNotification>[];

  // Everything about a pet in Ricordi stops: its reminders, courses and
  // ordinary birthday (doc 17 §4). Only the memories chosen for it remain.
  for (final reminder in remindersOfActivePets(reminders, pets)) {
    if (reminder.isDone) continue;
    final petId = reminder.petId ?? _petIdByName(pets, reminder.petName);
    final own = reminder.kind == EventKind.course
        ? _courseNotifications(reminder, now, until, petId, answers).toList()
        : _eventNotifications(reminder, now, until, petId).toList();
    final postponedUntil = postponedUntilByReminder[reminder.id];
    // The doses are put off one by one (CourseDose.movedTo).
    if (postponedUntil != null && reminder.kind != EventKind.course) {
      final again = _postponedNotification(reminder, postponedUntil, petId);
      // Not twice in the same minute: a daily reminder postponed to tomorrow at
      // its own hour would ring there anyway.
      own.removeWhere((n) => n.payload == again.payload && n.at == again.at);
      // Nor before the moment chosen: put off at 8:30, what was due at 9 waits for it.
      final due = reminderTime(reminder);
      own.removeWhere((n) => !n.at.isAfter(due) && n.at.isBefore(postponedUntil));
      postponed.add(again);
    }
    planned.addAll(own);
  }
  for (final pet in pets) {
    if (pet.isMemorial) {
      planned.addAll(memoryNotifications(
        pet,
        now: now,
        until: until,
        favouriteWalks: favouriteWalksByPet[pet.id] ?? const [],
        photoDates: photoDatesByPet[pet.id] ?? const [],
      ));
    } else {
      planned.addAll(_birthdayNotifications(pet, now));
    }
  }

  List<PlannedNotification> earliest(List<PlannedNotification> all, int count) {
    final allowed = all
        .where((n) => preferences.allows(n.category) && n.at.isAfter(now))
        .toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return allowed.length > count ? allowed.sublist(0, count) : allowed;
  }

  // A moment the owner picked ("Rimanda") is never the one left out, however far
  // ahead: the horizon does not apply to it and the others make room under the cap.
  final kept = earliest(postponed, maxCount);
  final figures = {for (final pet in pets) pet.id: animalFigureOf(pet.species, pet.breed)};
  return [
    for (final notification in [...earliest(planned, maxCount - kept.length), ...kept])
      notification.withFigure(figures[notification.petId] ?? AnimalFigure.paw),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

/// When [reminder] rings on its day: its own time, or [kDefaultNotificationHour]
/// when it is all day.
DateTime reminderTime(ReminderEntry reminder) {
  final dueAt = reminder.dueAt;
  if (reminder.isAllDay) {
    return DateTime(dueAt.year, dueAt.month, dueAt.day, kDefaultNotificationHour);
  }
  return dueAt;
}

/// Occurrences of a spot or recurring reminder up to [until]: the due date
/// itself, then every interval after it, until the series ends.
List<DateTime> reminderOccurrences(ReminderEntry reminder, DateTime until) {
  final first = reminderTime(reminder);
  final step = reminder.intervalValue ?? 0;
  if (reminder.kind != EventKind.recurring || reminder.intervalUnit == null || step <= 0) {
    return first.isAfter(until) ? const [] : [first];
  }

  final lastDay = reminder.recurrenceEnd == RecurrenceEnd.onDate ? reminder.recurrenceEndDate : null;
  final maxCount =
      reminder.recurrenceEnd == RecurrenceEnd.afterOccurrences ? reminder.occurrenceCount : null;
  final occurrences = <DateTime>[];
  // 5000 bounds a daily series started years ago; the loop otherwise ends
  // at [until] or at the end of the series.
  for (var index = 0; index < 5000; index++) {
    if (maxCount != null && index >= maxCount) break;
    final at = reminder.intervalUnit == IntervalUnit.months
        ? addMonthsClamped(first, step * index, anchorDay: reminder.anchorDay)
        : DateTime(first.year, first.month, first.day + step * index, first.hour, first.minute);
    if (at.isAfter(until)) break;
    if (lastDay != null && dayOnly(at).isAfter(dayOnly(lastDay))) break;
    occurrences.add(at);
  }
  return occurrences;
}

/// [date] moved by [months], kept on the same day of the month or, when that
/// month is shorter, on its last day (31 Jan + 1 month = 28/29 Feb).
///
/// With [anchorDay] (the day the series started on) the series returns to that
/// day whenever the month is long enough: 31 Jan, 28 Feb, 31 Mar, never stuck on 28.
DateTime addMonthsClamped(DateTime date, int months, {int? anchorDay}) {
  final firstOfTarget = DateTime(date.year, date.month + months);
  final lastDay = DateTime(firstOfTarget.year, firstOfTarget.month + 1, 0).day;
  final wanted = anchorDay != null && anchorDay > date.day ? anchorDay : date.day;
  final day = wanted > lastDay ? lastDay : wanted;
  return DateTime(firstOfTarget.year, firstOfTarget.month, day, date.hour, date.minute);
}

String? _petIdByName(List<PetProfile> pets, String name) {
  final normalized = name.trim().toLowerCase();
  for (final pet in pets) {
    if (!pet.isMemorial && pet.name.trim().toLowerCase() == normalized) {
      return pet.id;
    }
  }
  return null;
}

Iterable<PlannedNotification> _eventNotifications(
  ReminderEntry reminder,
  DateTime now,
  DateTime until,
  String? petId,
) sync* {
  final l10n = appL10n;
  for (final at in reminderOccurrences(reminder, until)) {
    final time = formatDisplayTime(at.hour, at.minute);
    yield PlannedNotification(
      at: at,
      title: reminder.title,
      body: reminder.isAllDay
          ? l10n.notificationsReminderTodayAllDayBody(reminder.petName)
          : l10n.notificationsReminderTodayBody(reminder.petName, time),
      category: NotificationCategory.reminders,
      payload: '$kReminderPayloadPrefix${reminder.id}',
      petId: petId,
    );
    yield PlannedNotification(
      at: DateTime(at.year, at.month, at.day - 1, kDayBeforeHour),
      title: l10n.notificationsReminderTomorrowTitle(reminder.title),
      body: reminder.isAllDay
          ? reminder.petName
          : l10n.notificationsReminderTomorrowBody(reminder.petName, time),
      category: NotificationCategory.reminders,
      about: '$kTomorrowSubjectPrefix${reminder.id}',
      petId: petId,
    );
  }
}

/// The switch in Impostazioni [reminder]'s notifications answer to.
NotificationCategory reminderNotificationCategory(ReminderEntry reminder) =>
    reminder.kind == EventKind.course
        ? NotificationCategory.medicines
        : NotificationCategory.reminders;

/// "Rimanda": the reminder once more, at the moment the owner chose. Tapping it
/// asks "Fatto?" like the one that came when it was due.
PlannedNotification _postponedNotification(ReminderEntry reminder, DateTime at, String? petId) {
  return PlannedNotification(
    at: at,
    title: reminder.title,
    body: appL10n.notificationsReminderPostponedBody(reminder.petName),
    category: reminderNotificationCategory(reminder),
    payload: '$kReminderPayloadPrefix${reminder.id}',
    petId: petId,
  );
}

/// The hours of [course]'s doses on each of its days, earliest first; without any, the
/// one hour it rings at.
List<({int hour, int minute})> doseTimesOf(ReminderEntry course) {
  final times = course.doseTimes.map(parseClockTime).nonNulls.toList()
    ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
  if (times.isNotEmpty) return times;
  final start = reminderTime(course);
  return [(hour: start.hour, minute: start.minute)];
}

/// What a tap on a dose's notification is about: `course:<id>:<yyyymmdd>:<HHmm>`, the
/// last part only with hours; before 2 January 2027 `course:<id>` alone.
String dosePayload(CourseDose dose) => [
      '$kCoursePayloadPrefix${dose.course.id}',
      isoDate(dose.planned).replaceAll('-', ''),
      if (dose.hasTime) dose.time.replaceAll(':', ''),
    ].join(':');

({String id, DateTime? day, String time})? parseCoursePayload(String? payload) {
  if (payload == null || !payload.startsWith(kCoursePayloadPrefix)) return null;
  final parts = payload.substring(kCoursePayloadPrefix.length).split(':');
  if (parts.first.isEmpty) return null;
  final time = parts.length > 2 && parts[2].length == 4 ? parts[2] : '';
  return (
    id: parts.first,
    day: parts.length > 1 ? DateTime.tryParse(parts[1]) : null,
    time: time.isEmpty ? '' : '${time.substring(0, 2)}:${time.substring(2)}',
  );
}

/// One notification for each dose still to be answered about, at its time or at the one
/// it was moved to. A tap opens that dose.
Iterable<PlannedNotification> _courseNotifications(
  ReminderEntry course,
  DateTime now,
  DateTime until,
  String? petId,
  List<AnsweredOccurrence> answers,
) sync* {
  final l10n = appL10n;
  final doses = CourseDoses(course, now: now, answers: answers);
  final days = calendarDaysBetween(doses.firstDay, doses.lastDay) + 1;
  for (var day = 0; day < days; day++) {
    final date = addCalendarDays(doses.firstDay, day);
    if (date.isAfter(until)) return;
    for (final dose in doses.on(date)) {
      // Already given, a little early: ringing for it would invite a second one.
      if (!(dose.isOpen || dose.isToCome) || dose.at.isAfter(until)) continue;
      yield PlannedNotification(
        at: dose.at,
        title: l10n.notificationsMedicineTitle(course.petName),
        body: dose.hasTime
            ? l10n.notificationsMedicineDoseBody(
                course.title, formatDisplayTime(dose.planned.hour, dose.planned.minute))
            : l10n.notificationsMedicineDayBody(course.title, day + 1, days),
        category: NotificationCategory.medicines,
        payload: dosePayload(dose),
        petId: petId,
      );
    }
  }
}

/// The birthday itself and the heads-up a week before. The heads-up is
/// purely informative on purpose: pointing it at products or shops would
/// make it marketing, which needs the owner's marketing consent
/// (docs/compliance/04).
Iterable<PlannedNotification> _birthdayNotifications(PetProfile pet, DateTime now) sync* {
  final birth = parsePetBirthdayLabel(pet.birthDateLabel);
  if (birth == null) return;
  final today = dayOnly(now);
  if (birth.isAfter(today)) return;
  final l10n = appL10n;

  final birthday = nextBirthday(birth, today);
  final years = birthday.year - birth.year;
  if (years >= 1) {
    yield PlannedNotification(
      at: DateTime(birthday.year, birthday.month, birthday.day, kDefaultNotificationHour),
      title: l10n.notificationsBirthdayTitle(pet.name),
      body: l10n.notificationsBirthdayBody(years),
      category: NotificationCategory.birthdays,
      about: kBirthdaySubject,
      petId: pet.id,
    );
  }

  // The next birthday at least a week away, so the heads-up is still ahead.
  final upcoming = nextBirthday(birth, DateTime(today.year, today.month, today.day + 7));
  final headsUp = DateTime(upcoming.year, upcoming.month, upcoming.day - 7, kDefaultNotificationHour);
  yield PlannedNotification(
    at: headsUp,
    title: l10n.notificationsBirthdayUpcomingTitle,
    body: l10n.notificationsBirthdayUpcomingBody(pet.name),
    category: NotificationCategory.birthdays,
    about: kBirthdaySubject,
    petId: pet.id,
  );
}

/// The first birthday on or after [from] (both are dates, no time), for a pet
/// born on [birth]. Someone born on 29 February celebrates on 28 February in
/// years that have no 29th.
DateTime nextBirthday(DateTime birth, DateTime from) {
  final thisYear = _birthdayIn(birth, from.year);
  return thisYear.isBefore(dayOnly(from)) ? _birthdayIn(birth, from.year + 1) : thisYear;
}

/// [birth]'s day and month in [year]; DateTime(2027, 2, 29) would silently
/// roll over to 1 March, so the day is clamped to the month's last day.
DateTime _birthdayIn(DateTime birth, int year) {
  final lastDay = DateTime(year, birth.month + 1, 0).day;
  return DateTime(year, birth.month, birth.day > lastDay ? lastDay : birth.day);
}
