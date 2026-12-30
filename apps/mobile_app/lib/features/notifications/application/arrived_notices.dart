import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../shared/auth/current_user.dart';
import '../../../shared/date/calendar_days.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminder_postponement_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/clock_time.dart';
import '../../reminders/domain/reminder_calendar.dart';
import '../../reminders/domain/reminder_completion.dart';
import '../data/local_notifications_gateway.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_time_zone.dart';
import 'notification_scheduler.dart';

/// Something that arrived and waits for the owner: a red mark leads to it.
@immutable
class ArrivedNotice {
  const ArrivedNotice({this.petId, this.reminderId, this.day});

  /// The animal it is about; null when it is not known on this phone.
  final String? petId;

  /// The activity it is about; null for a birthday, a memory, or a notification put in
  /// the shade by an older version, which does not say.
  final String? reminderId;

  /// The day of the calendar the activity is under.
  final DateTime? day;

  @override
  bool operator ==(Object other) =>
      other is ArrivedNotice &&
      other.petId == petId &&
      other.reminderId == reminderId &&
      other.day == day;

  @override
  int get hashCode => Object.hash(petId, reminderId, day);
}

/// What the number on the app's icon is about (owner, 28 Dec: «quando apro l'app non ho
/// nulla che mi guidi a quale sia la notifica segnalata»): the notifications in the shade
/// and the activities whose time has come, each until it is dealt with.
///
/// * an activity, a dose of a course: until it is answered, postponed (the mark comes back
///   at the moment chosen) or deleted (owner, 30 Dec); opening it or tapping its
///   notification takes nothing away;
/// * «Domani: …»: until the activity is opened or answered;
/// * a birthday, a memory: until the animal's page is opened.
///
/// What is dealt with leaves the shade too, and with it the number: Android removes only
/// what is tapped there. Nothing is stored: the shade itself is the memory.
class ArrivedNotices extends ChangeNotifier {
  ArrivedNotices._();

  static final ArrivedNotices instance = ArrivedNotices._();

  LocalNotificationsGateway _gateway = const NoopNotificationsGateway();
  Set<ArrivedNotice> _notices = const {};
  ValueListenable<List<DateTime>>? _arrivals;
  Timer? _nextArrival;

  /// When the marks known from the last reading come, also with the notifications off or
  /// not planned yet.
  List<DateTime> _moments = const [];
  Timer? _debounce;

  /// Each sign-out: an answer asked for before it is thrown away.
  int _session = 0;

  /// Each reading: one overtaken by a newer one says nothing, or the slower of the two
  /// would bring back a mark already gone.
  int _reading = 0;

  /// What was in the shade at the last look.
  List<ShownNotice> _lastShown = const [];

  Set<ArrivedNotice> get notices => _notices;

  int ofPet(String petId) => _notices.where((notice) => notice.petId == petId).length;

  /// Those the page of an animal leads to.
  int get ofPets => _notices.where((notice) => notice.petId != null).length;

  /// Those the calendar leads to.
  int get ofActivities => _notices.where((notice) => notice.reminderId != null).length;

  int about(String reminderId) =>
      _notices.where((notice) => notice.reminderId == reminderId).length;

  int onDay(DateTime day) => _notices
      .where((notice) => notice.day != null && isSameDay(notice.day!, day))
      .length;

  void start(NotificationScheduler scheduler) {
    if (_arrivals != null) return;
    _gateway = scheduler.gateway;
    Listenable.merge([
      RemindersRepository.changes,
      ReminderPostponementStore.instance,
      ReminderAnswersStore.instance,
      PetDemoStore.changes,
    ]).addListener(_refreshSoon);
    _arrivals = scheduler.arrivals..addListener(_waitForNext);
    AppLifecycleListener(onResume: _refreshSoon);
    _refreshSoon();
  }

  /// One «Fatto» ticks more than one of the stores.
  void _refreshSoon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 60), () => unawaited(refresh()));
  }

  /// With the app open too, the mark comes when the notification does.
  void _waitForNext() {
    _nextArrival?.cancel();
    if (_arrivals == null) return;
    final now = notificationNow();
    final next = [..._arrivals!.value, ..._moments].where((at) => at.isAfter(now)).fold<DateTime?>(
        null, (first, at) => first == null || at.isBefore(first) ? at : first);
    if (next == null) return;
    _nextArrival = Timer(next.difference(now) + const Duration(seconds: 3), () {
      _waitForNext();
      unawaited(refresh());
    });
  }

  Future<void> refresh() async {
    final session = _session, reading = ++_reading;
    if (CurrentUser.get() == null) return;
    try {
      final reminders = await RemindersRepository().loadActiveReminders();
      await PetDemoStore.instance.ensureHydrated();
      await ReminderAnswersStore.instance.ensureLoaded();
      final postponedUntil = await ReminderPostponementStore.instance.forReminders(reminders);
      ({Set<ArrivedNotice> notices, List<ShownNotice> dealtWith}) reads(List<ShownNotice> shown) =>
          readNotices(
            shown: shown,
            reminders: reminders,
            pets: PetDemoStore.instance.list(includeMemorial: true),
            postponedUntil: postponedUntil,
            answers: ReminderAnswersStore.instance.answers,
            now: notificationNow(),
          );
      bool overtaken() => session != _session || reading != _reading;
      if (overtaken()) return;
      _moments = momentsOfNotices(reminders, postponedUntil, notificationNow());
      _waitForNext();
      // At once with what the shade held a moment ago: right after a «Fatto» the phone is
      // busy planning the notifications again and answers after seconds.
      _set(reads(_lastShown).notices);
      final shown = await _gateway.shown();
      if (overtaken()) return;
      final read = reads(_lastShown = shown);
      _set(read.notices);
      for (final notice in read.dealtWith) {
        await _gateway.cancelShown(notice);
      }
    } catch (_) {
      // The activities could not be read, or the phone does not answer: what was
      // known stays, nothing leaves the shade, and it is read again in a while.
      if (session == _session && _arrivals != null) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(minutes: 1), () => unawaited(refresh()));
      }
    }
  }

  /// The page of the activity is open.
  Future<void> openedReminder(String id) => _opened((notice) => switch (notice.subject) {
        final subject? => subject == '$kTomorrowSubjectPrefix$id',
        null => false,
      });

  /// The page of the animal is open, or that of its memories.
  Future<void> openedPet(String petId) => _opened((notice) =>
      notice.petId == petId &&
      switch (notice.subject) {
        null || kBirthdaySubject => true,
        final subject => subject.startsWith(kMemoryPayloadPrefix),
      });

  Future<void> _opened(bool Function(ShownNotice notice) seen) async {
    if (_arrivals == null) return;
    // The mark goes now, the shade when the phone answers.
    _lastShown = [
      for (final notice in _lastShown)
        if (!seen(notice)) notice,
    ];
    unawaited(refresh());
    try {
      for (final notice in await _gateway.shown()) {
        if (seen(notice)) await _gateway.cancelShown(notice);
      }
    } catch (_) {
      // It stays until it is swiped away.
    }
    await refresh();
  }

  void _set(Set<ArrivedNotice> notices) {
    if (setEquals(notices, _notices)) return;
    _notices = notices;
    notifyListeners();
  }

  /// Sign-out: the shade is emptied by [NotificationScheduler.clearAll].
  void clear() {
    _session++;
    _lastShown = const [];
    _debounce?.cancel();
    _nextArrival?.cancel();
    _moments = const [];
    _set(const {});
  }

  @visibleForTesting
  void debugShow(Set<ArrivedNotice> notices) => _set(notices);

  @visibleForTesting
  set debugGateway(LocalNotificationsGateway gateway) => _gateway = gateway;
}

/// The moments of [today] and later when a mark comes by itself: an activity's time, a dose
/// of today, the moment something was postponed to.
@visibleForTesting
List<DateTime> momentsOfNotices(
        List<ReminderEntry> reminders, Map<String, DateTime> postponedUntil, DateTime now) =>
    [
      for (final reminder in openReminders(reminders)) ...[
        if (postponedUntil[reminder.id] case final until?) until,
        if (reminder.kind != EventKind.course)
          completionDueAt(reminder)
        else if (reminderActiveOnDay(reminder, dayOnly(now)))
          for (final time in reminder.doseTimes.map(parseClockTime).nonNulls)
            DateTime(now.year, now.month, now.day, time.hour, time.minute),
      ],
    ];

/// What waits for the owner, and what of the [shown] has been dealt with already.
/// [reminders] are those of the animals not in Ricordi, done ones included.
({Set<ArrivedNotice> notices, List<ShownNotice> dealtWith}) readNotices({
  required List<ShownNotice> shown,
  required List<ReminderEntry> reminders,
  required List<PetProfile> pets,
  required Map<String, DateTime> postponedUntil,
  required List<AnsweredOccurrence> answers,
  required DateTime now,
}) {
  final today = dayOnly(now), tomorrow = addCalendarDays(today, 1);
  final open = {for (final reminder in openReminders(reminders)) reminder.id: reminder};
  // The phone rings at the minute: a due time with seconds has come when its minute has,
  // or the notification would leave the shade in the seconds between the two.
  final endOfMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute, 59, 999);

  /// The doses of today whose time has come were all answered.
  bool answeredToday(ReminderEntry course) {
    final given = answers
        .where((answer) => answer.reminderId == course.id && isSameDay(answer.at, now))
        .length;
    return given > 0 && given >= _dosesCome(course, now);
  }

  // Postponed, it waits from the moment chosen, also when its own time is still ahead.
  bool waits(ReminderEntry reminder) {
    final until = postponedUntil[reminder.id];
    if (until != null && until.isAfter(endOfMinute)) return false;
    if (reminder.kind == EventKind.course && keepsRunningWhenNotDone(reminder, now)) {
      if (!reminderActiveOnDay(reminder, today)) return false;
      return (until != null && isSameDay(until, now)) ||
          (_dosesCome(reminder, now) > 0 && !answeredToday(reminder));
    }
    return until != null || isAwaitingConfirmation(reminder, endOfMinute);
  }
  ArrivedNotice about(ReminderEntry reminder, DateTime day) => ArrivedNotice(
        petId: petOfReminder(pets, reminder)?.id,
        reminderId: reminder.id,
        day: day,
      );

  /// Null when it has been dealt with.
  ArrivedNotice? read(ShownNotice notice) {
    final subject = notice.subject;
    String? idAfter(String prefix) =>
        subject != null && subject.startsWith(prefix) ? subject.substring(prefix.length) : null;

    if (idAfter(kTomorrowSubjectPrefix) case final id?) {
      final reminder = open[id];
      return reminder != null && isSameDay(reminder.dueAt, tomorrow)
          ? about(reminder, tomorrow)
          : null;
    }
    if (idAfter(kCoursePayloadPrefix) ?? idAfter(kReminderPayloadPrefix) case final id?) {
      final reminder = open[id];
      if (reminder == null) return null;
      if (reminder.kind == EventKind.course && keepsRunningWhenNotDone(reminder, now)) {
        if (postponedUntil[id]?.isAfter(endOfMinute) ?? false) return null;
        return waits(reminder) || !answeredToday(reminder) ? about(reminder, today) : null;
      }
      return waits(reminder) ? about(reminder, today) : null;
    }
    return ArrivedNotice(petId: notice.petId);
  }

  final notices = {
    for (final reminder in open.values)
      if (waits(reminder)) about(reminder, today),
  };
  final dealtWith = <ShownNotice>[];
  for (final notice in shown) {
    final arrived = read(notice);
    arrived == null ? dealtWith.add(notice) : notices.add(arrived);
  }
  return (notices: notices, dealtWith: dealtWith);
}

int _dosesCome(ReminderEntry course, DateTime now) => course.doseTimes
    .map(parseClockTime)
    .nonNulls
    .where((time) => time.hour * 60 + time.minute <= now.hour * 60 + now.minute)
    .length;
