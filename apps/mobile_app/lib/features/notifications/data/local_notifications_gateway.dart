import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../pets/application/birthday_scene.dart';
import '../../../design_system/island/island_scene_calendar.dart';
import '../../../design_system/tokens/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../phone_surfaces/domain/island_pictures.dart';
import '../../settings/data/festive_backgrounds_store.dart';
import '../../territory/domain/territory.dart';
import '../application/notification_taps.dart';
import '../domain/notification_plan.dart';
import '../domain/notification_time_zone.dart';
import 'exact_alarms.dart';

/// What the scheduler needs from the phone's notification system — a seam
/// so tests can use a fake and the web build a no-op.
abstract class LocalNotificationsGateway {
  /// Whether notifications can be shown at all (OS permission granted).
  Future<bool> canNotify();

  /// Removes scheduled notifications not shown yet.
  Future<void> cancelPending();

  /// The ids of those scheduled that have not rung yet, late ones included.
  Future<Set<int>> pending();

  /// Rings one of those at once, instead of when it was scheduled.
  Future<void> ringNow(int id, PlannedNotification notification);

  /// Removes one of those scheduled; what is in the shade stays.
  Future<void> cancelScheduled(int id);

  /// Removes scheduled ones and those already in the notification shade
  /// (logout: no pet names left on the screen).
  Future<void> cancelAll();

  /// Removes from the notification shade those already shown about [petId]
  /// (moved to Ricordi: no vaccine or dose left on the screen).
  Future<void> cancelShownForPet(String petId);

  /// The app's notices about an animal now in the notification shade: they are the
  /// number on the app's icon.
  Future<List<ShownNotice>> shown();

  Future<void> cancelShown(ShownNotice notice);

  Future<void> schedule(int id, PlannedNotification notification);
}

/// A notification in the shade, as its tag tells it (see [notificationTag]).
@immutable
class ShownNotice {
  const ShownNotice({required this.id, required this.tag});

  final int id;
  final String tag;

  /// Null when it is not about an animal of the app.
  String? get petId {
    if (!tag.startsWith(_petTagPrefix)) return null;
    final end = tag.indexOf('#');
    return tag.substring(_petTagPrefix.length, end == -1 ? null : end);
  }

  /// [PlannedNotification.subject]; null on one put there by build 59 or older.
  String? get subject {
    final start = tag.indexOf('#');
    return start == -1 ? null : tag.substring(start + 1);
  }
}

const _petTagPrefix = 'pet:';

/// Android tag of a notification: the animal and what it is about.
String? notificationTag(PlannedNotification notification) {
  final petId = notification.petId, subject = notification.subject;
  if (petId == null && subject == null) return null;
  return '$_petTagPrefix${petId ?? ''}${subject == null ? '' : '#$subject'}';
}

/// Web (and any platform without local notifications): nothing to schedule.
class NoopNotificationsGateway implements LocalNotificationsGateway {
  const NoopNotificationsGateway();

  @override
  Future<bool> canNotify() async => false;

  @override
  Future<void> cancelPending() async {}

  @override
  Future<Set<int>> pending() async => const {};

  @override
  Future<void> ringNow(int id, PlannedNotification notification) async {}

  @override
  Future<void> cancelScheduled(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> cancelShownForPet(String petId) async {}

  @override
  Future<List<ShownNotice>> shown() async => const [];

  @override
  Future<void> cancelShown(ShownNotice notice) async {}

  @override
  Future<void> schedule(int id, PlannedNotification notification) async {}
}

LocalNotificationsGateway createPlatformNotificationsGateway() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return const NoopNotificationsGateway();
  }
  // Initialised at once, not at the first schedule: a tap on a notification
  // that launched the app must be seen even if nothing gets scheduled. The
  // shell waits for that reading (at most a few seconds) before it asks about
  // the reminders that fell due, so the tapped one is asked first.
  final gateway = FlutterLocalNotificationsGateway();
  NotificationTaps.instance.readingLaunch(
    gateway.ensureInitialized().timeout(const Duration(seconds: 5)),
  );
  return gateway;
}

/// Android, through flutter_local_notifications. What the owner gave an hour to
/// (see [NotificationCategory.ringsAtChosenTime]) rings exactly then, with the
/// phone asleep too, when the access to exact alarms is there (SCHEDULE_EXACT_ALARM,
/// see [ExactAlarms] and AndroidManifest.xml). Without it, and for birthdays and
/// memories, the alarm is inexact: Android may deliver it up to an hour late.
class FlutterLocalNotificationsGateway implements LocalNotificationsGateway {
  FlutterLocalNotificationsGateway({
    FlutterLocalNotificationsPlugin? plugin,
    ExactAlarms exactAlarms = const ExactAlarms(),
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _exactAlarms = exactAlarms;

  final FlutterLocalNotificationsPlugin _plugin;
  final ExactAlarms _exactAlarms;
  Future<void>? _initializing;

  Future<void> ensureInitialized() => _ensureInitialized();

  Future<void> _ensureInitialized() {
    // A failed start-up is not kept: the next call tries again, instead of every
    // later schedule() reusing the same failure for the rest of the run.
    return _initializing ??= _initialize().catchError((Object error) {
      _initializing = null;
      throw error;
    });
  }

  Future<void> _initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_quokka'),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );
    // The tap that started the app (it was closed): the callback above only
    // covers taps while it runs. Best-effort: not being able to read it must
    // never stop notifications from being scheduled.
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final response = launch!.notificationResponse;
        if (response != null) _onResponse(response);
      }
    } catch (error) {
      debugPrint('Notification launch details unavailable: $error');
    }
  }

  void _onResponse(NotificationResponse response) {
    NotificationTaps.instance.add(response.payload, action: response.actionId);
    if (response.actionId != null) unawaited(_removeAnswered(response.id));
  }

  /// A tap on a button leaves the notification in the shade: the plugin takes
  /// away only those without a tag, and ours have the animal's.
  Future<void> _removeAnswered(int? id) async {
    if (id == null) return;
    try {
      for (final shown in await _plugin.getActiveNotifications()) {
        if (shown.id == id) await _plugin.cancel(id: id, tag: shown.tag);
      }
    } catch (_) {
      // It stays until it is swiped away.
    }
  }

  @override
  Future<bool> canNotify() async {
    try {
      return (await Permission.notification.status).isGranted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelPending() async {
    await _ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
  }

  @override
  Future<Set<int>> pending() async {
    await _ensureInitialized();
    return {for (final request in await _plugin.pendingNotificationRequests()) request.id};
  }

  @override
  Future<void> ringNow(int id, PlannedNotification notification) async {
    await cancelScheduled(id);
    await _withPictures(notification, (details) => _plugin.show(
          id: id,
          title: notification.title,
          body: notification.body,
          payload: notification.payload,
          notificationDetails: details,
        ));
  }

  @override
  Future<void> cancelScheduled(int id) async {
    await _ensureInitialized();
    // Those shown carry a tag ([notificationTag]): without it only the alarm goes.
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }

  @override
  Future<void> cancelShownForPet(String petId) async {
    for (final notice in await shown()) {
      if (notice.petId == petId) await cancelShown(notice);
    }
  }

  @override
  Future<List<ShownNotice>> shown() async {
    await _ensureInitialized();
    return [
      for (final active in await _plugin.getActiveNotifications())
        if ((active.id, active.tag) case (final id?, final tag?))
          if (tag.startsWith(_petTagPrefix)) ShownNotice(id: id, tag: tag),
    ];
  }

  @override
  Future<void> cancelShown(ShownNotice notice) =>
      _plugin.cancel(id: notice.id, tag: notice.tag);

  @override
  Future<void> schedule(int id, PlannedNotification notification) async {
    await _ensureInitialized();
    if (notification.category.ringsAtChosenTime && await _exactAlarms.allowed()) {
      try {
        await _schedule(id, notification, AndroidScheduleMode.exactAllowWhileIdle);
        return;
      } on PlatformException catch (error) {
        // Taken back between the check and the call: late is better than never.
        if (error.code != 'exact_alarms_not_permitted') rethrow;
      }
    }
    await _schedule(id, notification, AndroidScheduleMode.inexactAllowWhileIdle);
  }

  Future<void> _schedule(
    int id,
    PlannedNotification notification,
    AndroidScheduleMode mode,
  ) =>
      _withPictures(notification, (details) => _plugin.zonedSchedule(
            id: id,
            scheduledDate: notificationInstant(notification.at),
            title: notification.title,
            body: notification.body,
            payload: notification.payload,
            androidScheduleMode: mode,
            notificationDetails: details,
          ));

  /// [put] with how [notification] looks.
  Future<void> _withPictures(
    PlannedNotification notification,
    Future<void> Function(NotificationDetails details) put,
  ) async {
    final channel = _channels[notification.category]!;
    // A memory is a quiet thought, not an alert: no pop-up over the screen.
    final gentle = notification.category == NotificationCategory.memories;
    final l10n = appL10n;
    NotificationDetails details({required bool pictures}) => NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: gentle ? Importance.defaultImportance : Importance.high,
          priority: gentle ? Priority.defaultPriority : Priority.high,
          tag: notificationTag(notification),
          color: AppColors.brandDeep,
          largeIcon: pictures
              ? DrawableResourceAndroidBitmap(facePictureOf(notification.figure))
              : null,
          // Opened: the landscape of the day it arrives, not of today.
          styleInformation: pictures
              ? BigPictureStyleInformation(
                  // No holiday around the memory of an animal that is gone.
                  DrawableResourceAndroidBitmap(
                      stripPictureOf(_sceneOn(notification.at, holidays: !gentle))),
                  summaryText: notification.body,
                )
              : null,
          actions: notification.hasActions
              ? [
                  // Both open the app: only there is the account signed in.
                  AndroidNotificationAction(NotificationTaps.doneAction, l10n.homeNowDone,
                      showsUserInterface: true),
                  AndroidNotificationAction(
                      NotificationTaps.postponeAction, l10n.remindersPostponeOneHour,
                      showsUserInterface: true),
                ]
              : null,
        ),
      );
    try {
      await put(details(pictures: true));
    } on PlatformException catch (error) {
      // A picture the phone does not find must never cost the reminder.
      if (!const {'invalid_large_icon', 'invalid_big_picture'}.contains(error.code)) rethrow;
      await put(details(pictures: false));
    }
  }

  static IslandScene _sceneOn(DateTime day, {required bool holidays}) => islandSceneFor(
        day,
        countryCode: currentTerritory().countryCode,
        holidays: holidays && FestiveBackgroundsStore.instance.enabled,
        birthday: isBirthdayOfAPet(day),
      );

  /// One Android channel per category, so the owner can also silence one
  /// kind from the phone's own settings.
  static Map<NotificationCategory, ({String id, String name, String description})>
      get _channels {
    final l10n = appL10n;
    return {
      NotificationCategory.reminders: (
        id: 'reminders',
        name: l10n.notificationsChannelRemindersName,
        description: l10n.notificationsChannelRemindersDescription,
      ),
      NotificationCategory.medicines: (
        id: 'medicines',
        name: l10n.notificationsChannelMedicinesName,
        description: l10n.notificationsCategoryMedicines,
      ),
      NotificationCategory.birthdays: (
        id: 'birthdays',
        name: l10n.notificationsCategoryBirthdays,
        description: l10n.notificationsChannelBirthdaysDescription,
      ),
      NotificationCategory.memories: (
        id: 'memories',
        name: l10n.notificationsChannelMemoriesName,
        description: l10n.notificationsChannelMemoriesDescription,
      ),
    };
  }
}
