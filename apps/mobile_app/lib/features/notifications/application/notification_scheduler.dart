import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../shared/auth/current_user.dart';
import '../../auth/data/auth_repository_factory.dart';
import '../../dog_walks/data/dog_walks_repository.dart';
import '../../dog_walks/domain/walk_session.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/data/pet_photo_repository.dart';
import '../../pets/domain/pet_models.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/data/reminder_postponement_store.dart';
import '../../reminders/data/reminders_repository.dart';
import '../data/local_notifications_gateway.dart';
import '../data/notification_preferences_store.dart';
import '../domain/memory_notifications.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_time_zone.dart';

/// How long after its time a notification that has not rung still does: beyond, the red
/// marks alone say what waits (ArrivedNotices).
const kLateDelivery = Duration(hours: 2);

/// Keeps the phone's scheduled notifications equal to the current plan:
/// every time reminders, pets, switches, sign-in or permission change, it writes
/// [planNotifications] over what is there and then takes away what is left over. Never the
/// other way round: Android may stop the app at any moment, and between «all cancelled» and
/// «all written again» the phone would have no reminder at all.
class NotificationScheduler {
  NotificationScheduler({
    required LocalNotificationsGateway gateway,
    required Future<List<ReminderEntry>> Function() loadReminders,
    required Future<List<PetProfile>> Function() loadPets,
    required bool Function() isSignedIn,
    required Future<NotificationPreferences> Function() loadPreferences,
    Future<Map<String, List<MemoryWalk>>> Function(List<PetProfile> pets)? loadFavouriteWalks,
    Future<Map<String, List<DateTime>>> Function(List<PetProfile> pets)? loadPhotoDates,
    Future<Map<String, DateTime>> Function(List<ReminderEntry> reminders)? loadPostponements,
    Future<List<AnsweredOccurrence>> Function()? loadAnswers,
    DateTime Function()? now,
    Future<void> Function()? refreshTimeZone,
    this.debounce = const Duration(milliseconds: 400),
  })  : _gateway = gateway,
        _loadReminders = loadReminders,
        _loadPets = loadPets,
        _isSignedIn = isSignedIn,
        _loadPreferences = loadPreferences,
        _loadFavouriteWalks = loadFavouriteWalks ?? _noWalks,
        _loadPhotoDates = loadPhotoDates ?? _noPhotos,
        _loadPostponements = loadPostponements ?? _noPostponements,
        _loadAnswers = loadAnswers ?? _noAnswers,
        _now = now ?? notificationNow,
        _refreshTimeZone = refreshTimeZone;

  static Future<Map<String, List<MemoryWalk>>> _noWalks(List<PetProfile> _) async => const {};
  static Future<Map<String, List<DateTime>>> _noPhotos(List<PetProfile> _) async => const {};
  static Future<Map<String, DateTime>> _noPostponements(List<ReminderEntry> _) async => const {};

  static Future<List<AnsweredOccurrence>> _noAnswers() async => const [];

  static NotificationScheduler? _instance;

  static NotificationScheduler get instance => _instance ??= NotificationScheduler(
        gateway: createPlatformNotificationsGateway(),
        refreshTimeZone: initNotificationTimeZone,
        // Throws when they could not be read: what is on the phone then stays, an empty
        // plan would silence it.
        loadReminders: () => RemindersRepository().loadActiveReminders(),
        // Pets in Ricordi included: their memories are planned (docs/product/17).
        loadPets: () async {
          await PetDemoStore.instance.ensureHydrated();
          return PetDemoStore.instance.list(includeMemorial: true);
        },
        loadFavouriteWalks: _favouriteWalksOfMemories,
        loadPhotoDates: _photoDatesOfMemories,
        loadPostponements: ReminderPostponementStore.instance.forReminders,
        loadAnswers: () async {
          await ReminderAnswersStore.instance.ensureLoaded();
          return ReminderAnswersStore.instance.answers;
        },
        isSignedIn: () => CurrentUser.get() != null,
        loadPreferences: () async {
          await NotificationPreferencesStore.instance.ensureLoaded();
          return NotificationPreferencesStore.instance.preferences;
        },
      );

  final LocalNotificationsGateway _gateway;
  LocalNotificationsGateway get gateway => _gateway;

  /// When the next notifications arrive, earliest first; empty while none may.
  final ValueNotifier<List<DateTime>> arrivals = ValueNotifier(const []);

  final Future<List<ReminderEntry>> Function() _loadReminders;
  final Future<List<PetProfile>> Function() _loadPets;
  final bool Function() _isSignedIn;
  final Future<NotificationPreferences> Function() _loadPreferences;
  final Future<Map<String, List<MemoryWalk>>> Function(List<PetProfile> pets) _loadFavouriteWalks;
  final Future<Map<String, List<DateTime>>> Function(List<PetProfile> pets) _loadPhotoDates;
  final Future<Map<String, DateTime>> Function(List<ReminderEntry> reminders) _loadPostponements;
  final Future<List<AnsweredOccurrence>> Function() _loadAnswers;

  /// Favourite walks of the pets in Ricordi whose walk memories are on. Read
  /// only when at least one is: nothing is fetched otherwise.
  static Future<Map<String, List<MemoryWalk>>> _favouriteWalksOfMemories(
    List<PetProfile> pets,
  ) async {
    final ids = {
      for (final pet in pets)
        if (pet.isMemorial && pet.memorialWalksReminder) pet.id,
    };
    final ownerId = CurrentUser.get()?.id;
    if (ids.isEmpty || ownerId == null) return const {};
    final walks = await DogWalksRepository().loadWalkSummaries(ownerId);
    final byPet = <String, List<MemoryWalk>>{};
    for (final walk in walks) {
      if (!ids.contains(walk.petId) || !walk.isFavorite) continue;
      if (walk.status != WalkStatus.completed) continue;
      byPet.putIfAbsent(walk.petId, () => []).add(
            MemoryWalk(id: walk.id, startedAt: walk.startedAt.toLocal()),
          );
    }
    return byPet;
  }

  /// Shooting dates of the photos of the pets in Ricordi whose "foto di
  /// questo giorno" is on. A photo without a shooting date is skipped: its
  /// upload day says nothing about the day it shows.
  static Future<Map<String, List<DateTime>>> _photoDatesOfMemories(
    List<PetProfile> pets,
  ) async {
    final byPet = <String, List<DateTime>>{};
    for (final pet in pets) {
      if (!pet.isMemorial || !pet.memorialPhotosReminder) continue;
      final photos = await PetPhotoRepository().list(pet.id);
      byPet[pet.id] = [
        for (final photo in photos)
          if (photo.takenAt != null) photo.takenAt!.toLocal(),
      ];
    }
    return byPet;
  }
  final DateTime Function() _now;

  /// Reads the phone's time zone again (null: not at all, as in tests).
  final Future<void> Function()? _refreshTimeZone;
  final Duration debounce;

  Timer? _debounceTimer;
  Future<void> _queue = Future<void>.value();
  final List<void Function()> _stopListening = [];

  /// Starts following the app's data. Nothing happens where notifications
  /// aren't supported (web).
  void start() {
    if (_gateway is NoopNotificationsGateway || _stopListening.isNotEmpty) return;
    listenTo(Listenable.merge([
      RemindersRepository.changes,
      ReminderPostponementStore.instance,
      ReminderAnswersStore.instance,
      PetDemoStore.changes,
      DogWalksRepository.changes,
      NotificationPreferencesStore.instance,
    ]));
    final authSubscription =
        const AuthRepositoryFactory().create().watchContext().listen((context) {
      // Not for a session that is only being read again: it would silence the phone.
      if (context.user == null && !_isSignedIn()) {
        unawaited(clearAll());
      } else {
        requestResync();
      }
    });
    // Back from the phone's settings the permissions may have changed (the
    // notifications', or the exact alarms': what was scheduled inexact is
    // scheduled again exact), and the 60-day window moves forward.
    final lifecycle = AppLifecycleListener(onResume: _onResume);
    _stopListening
      ..add(() => unawaited(authSubscription.cancel()))
      ..add(lifecycle.dispose);
    requestResync();
  }

  /// Back in the foreground: the phone may have moved to another time zone
  /// meanwhile (a journey), so reminders, which are clock times of the phone's
  /// zone, are planned again in the zone it is in now.
  void _onResume() {
    final refresh = _refreshTimeZone;
    if (refresh == null) return requestResync();
    unawaited(refresh().whenComplete(requestResync));
  }

  /// Re-plans after any tick of [triggers] (debounced: one save bumps
  /// several notifiers).
  void listenTo(Listenable triggers) {
    triggers.addListener(_dataChanged);
    _stopListening.add(() => triggers.removeListener(_dataChanged));
  }

  void stop() {
    _debounceTimer?.cancel();
    for (final stop in _stopListening) {
      stop();
    }
    _stopListening.clear();
  }

  /// Everything is planned again from nothing: at the start, back in the foreground
  /// (time zone, permissions), another account or language.
  void requestResync() {
    _forgetPlan();
    _dataChanged();
  }

  /// The id and the words of what was scheduled at the last plan; null when it is not
  /// known. After a «Fatto» only what differs is touched: writing the whole plan again kept
  /// the phone busy for seconds, with the pages waiting (owner, 30 Dec).
  Map<int, PlannedNotification>? _onPhone;

  /// Goes up each time the plan must start from nothing: a plan already on its way then
  /// does not count as known.
  int _forgotten = 0;

  void _forgetPlan() {
    _forgotten++;
    _onPhone = null;
  }

  static bool _same(PlannedNotification a, PlannedNotification b) =>
      a.at == b.at &&
      a.title == b.title &&
      a.body == b.body &&
      a.category == b.category &&
      a.payload == b.payload &&
      a.about == b.about &&
      a.petId == b.petId &&
      a.figure == b.figure;

  void _dataChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(_enqueue(_resync)));
  }

  /// Runs after any resync already in progress, never alongside it.
  Future<void> resync() {
    _forgetPlan();
    return _enqueue(_resync);
  }

  /// A pet was just moved to Ricordi: its notifications already in the shade
  /// go away now, and the plan is rebuilt without it.
  Future<void> forgetPet(String petId) {
    requestResync();
    return _enqueue(() => _gateway.cancelShownForPet(petId));
  }

  /// Logout: removes every notification, scheduled or already shown.
  Future<void> clearAll() {
    _debounceTimer?.cancel();
    _forgetPlan();
    return _enqueue(_gateway.cancelAll);
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final next = _queue.then((_) => task()).catchError((Object _) {
      // A failed platform call must not break the queue: the next change
      // re-plans everything anyway.
    });
    _queue = next;
    return next;
  }

  Future<void> _resync() async {
    final before = _onPhone, forgotten = _forgotten;
    // Known again only when this plan is on the phone whole.
    _onPhone = null;
    if (!_isSignedIn()) {
      await _gateway.cancelAll();
      return;
    }
    if (!await _gateway.canNotify()) {
      await _gateway.cancelPending();
      arrivals.value = const [];
      return;
    }

    final pets = await _loadPets();
    // A memory source that cannot be read (offline) must not stop the rest.
    Future<Map<String, T>> orEmpty<T>(Future<Map<String, T>> Function() load) async {
      try {
        return await load();
      } catch (_) {
        return const {};
      }
    }

    final reminders = await _loadReminders();
    final now = _now();
    final preferences = await _loadPreferences();
    final walks = await orEmpty(() => _loadFavouriteWalks(pets));
    final photos = await orEmpty(() => _loadPhotoDates(pets));
    final postponements = await orEmpty(() => _loadPostponements(reminders));
    final answers = await _loadAnswers();
    List<PlannedNotification> planFrom(DateTime from) => planNotifications(
          reminders: reminders,
          pets: pets,
          now: from,
          preferences: preferences,
          favouriteWalksByPet: walks,
          photoDatesByPet: photos,
          postponedUntilByReminder: postponements,
          answers: answers,
        );
    final plan = planFrom(now);
    arrivals.value = [for (final notification in plan) notification.at];
    final ids = notificationIds(plan);
    final pending = await _gateway.pending();
    final wanted = ids.toSet();
    lastScheduleFailures = 0;
    for (var index = 0; index < plan.length; index++) {
      final old = before?[ids[index]];
      if (old != null && _same(old, plan[index]) && pending.contains(ids[index])) continue;
      // One notification the system refuses must not drop the ones after it.
      try {
        await _gateway.schedule(ids[index], plan[index]);
      } catch (error) {
        lastScheduleFailures++;
        lastScheduleError = error;
        debugPrint('Could not schedule notification ${plan[index]}: $error');
      }
    }
    // Those whose time has come and that never rang (Android may be late by an hour, or have
    // stopped them): now, instead of being thrown away with the old plan as until build 64.
    final late = [
      for (final one in planFrom(now.subtract(kLateDelivery)))
        if (!one.at.isAfter(now)) one,
    ];
    for (final (index, id) in notificationIds(late).indexed) {
      if (!pending.contains(id) || !wanted.add(id)) continue;
      // In its own minute the phone is about to ring by itself.
      if (now.difference(late[index].at) < _ownMinute) continue;
      try {
        await _gateway.ringNow(id, late[index]);
      } catch (error) {
        debugPrint('Could not show late notification ${late[index]}: $error');
      }
    }
    for (final id in pending) {
      if (!wanted.contains(id)) await _gateway.cancelScheduled(id);
    }
    // One refused is tried again with the next plan, like before.
    if (lastScheduleFailures == 0 && forgotten == _forgotten) {
      _onPhone = {for (var index = 0; index < plan.length; index++) ids[index]: plan[index]};
    }
  }

  static const _ownMinute = Duration(seconds: 90);

  /// How many notifications of the last re-plan the system refused, and the
  /// last reason (null when it never happened). For diagnosis and tests.
  int lastScheduleFailures = 0;
  Object? lastScheduleError;
}
