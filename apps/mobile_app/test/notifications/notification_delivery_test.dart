import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/features/notifications/application/notification_scheduler.dart';
import 'package:vet_app_mobile/features/notifications/application/notification_taps.dart';
import 'package:vet_app_mobile/features/notifications/data/local_notifications_gateway.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/notifications/presentation/reminder_notification_permission.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/settings/data/festive_backgrounds_store.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import 'notification_test_data.dart';

/// A plugin whose start-up and scheduling can be made to fail.
class _FakePlugin extends Fake implements FlutterLocalNotificationsPlugin {
  int initializeFailures = 0;
  bool launchDetailsThrow = false;
  int initializeCalls = 0;
  final List<int> scheduledIds = [];
  final List<String?> payloads = [];
  final List<AndroidNotificationDetails> details = [];
  Set<int> refusedIds = {};
  bool refusesPictures = false;
  DidReceiveNotificationResponseCallback? onResponse;
  List<ActiveNotification> shown = [];
  final List<(int, String?)> cancelled = [];

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async => shown;

  @override
  Future<void> cancel({required int id, String? tag}) async => cancelled.add((id, tag));

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) async {
    initializeCalls++;
    onResponse = onDidReceiveNotificationResponse;
    if (initializeFailures > 0) {
      initializeFailures--;
      throw PlatformException(code: 'invalid_icon');
    }
    return true;
  }

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async {
    if (launchDetailsThrow) throw PlatformException(code: 'boom');
    return null;
  }

  @override
  Future<void> cancelAllPendingNotifications() async => scheduledIds.clear();

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (refusedIds.contains(id)) throw PlatformException(code: 'exact_alarms_not_permitted');
    final android = notificationDetails.android!;
    if (refusesPictures && android.largeIcon != null) {
      throw PlatformException(code: 'invalid_large_icon');
    }
    details.add(android);
    scheduledIds.add(id);
    payloads.add(payload);
  }
}

class _FakeGateway implements LocalNotificationsGateway {
  /// The calls to schedule (0 = the first) the system refuses.
  final Set<int> refused = {};
  final List<int> scheduled = [];
  int _calls = 0;

  @override
  Future<bool> canNotify() async => true;

  @override
  Future<void> cancelPending() async => scheduled.clear();

  @override
  Future<Set<int>> pending() async => scheduled.toSet();

  @override
  Future<void> ringNow(int id, PlannedNotification notification) async => scheduled.remove(id);

  @override
  Future<void> cancelScheduled(int id) async => scheduled.remove(id);

  @override
  Future<void> cancelAll() async => scheduled.clear();

  final List<String> shownCancelledForPets = [];

  @override
  Future<List<ShownNotice>> shown() async => const [];

  @override
  Future<void> cancelShown(ShownNotice notice) async {}

  @override
  Future<void> cancelShownForPet(String petId) async => shownCancelledForPets.add(petId);

  @override
  Future<void> schedule(int id, PlannedNotification notification) async {
    if (refused.contains(_calls++)) throw PlatformException(code: 'refused');
    scheduled.add(id);
  }
}

void main() {
  group('the look of a notification', () {
    PlannedNotification reminder({
      NotificationCategory category = NotificationCategory.reminders,
      String? payload = 'reminder:r1',
    }) =>
        PlannedNotification(
          at: DateTime(2026, 12, 24, 18, 30),
          title: 'Antiparassitario',
          body: 'Oggi alle 18:30',
          category: category,
          payload: payload,
          petId: 'pet-1',
          figure: AnimalFigure.cat,
        );

    Future<AndroidNotificationDetails> shownAs(PlannedNotification notification) async {
      final plugin = _FakePlugin();
      await FlutterLocalNotificationsGateway(plugin: plugin).schedule(1, notification);
      return plugin.details.single;
    }

    String strip(AndroidNotificationDetails details) =>
        (details.styleInformation! as BigPictureStyleInformation).bigPicture.data as String;

    test('the drawn animal, the landscape of its day and, on a reminder, two buttons', () async {
      final details = await shownAs(reminder());
      expect(details.largeIcon!.data, 'isola_face_cat');
      expect(strip(details), 'isola_strip_christmas');
      expect(details.actions!.map((action) => action.title), ['Fatto', 'Tra 1 ora']);
      expect(details.actions!.every((action) => action.showsUserInterface), isTrue);
      expect(details.visibility, isNull, reason: 'the lock screen shows what it showed before');
    });

    test('no buttons on a medicine, a birthday or the evening before', () async {
      for (final notification in [
        reminder(category: NotificationCategory.medicines),
        reminder(category: NotificationCategory.medicines, payload: 'course:r1'),
        reminder(category: NotificationCategory.birthdays, payload: null),
        reminder(payload: null),
      ]) {
        expect((await shownAs(notification)).actions, isNull);
      }
    });

    test('no holiday on a memory, nor with the holiday backgrounds off', () async {
      final memory = reminder(category: NotificationCategory.memories, payload: 'memory:pet-1');
      expect(strip(await shownAs(memory)), 'isola_strip_winter');

      SharedPreferences.setMockInitialValues({});
      await FestiveBackgroundsStore.instance.update(enabled: false);
      addTearDown(() => FestiveBackgroundsStore.instance.update(enabled: true));
      expect(strip(await shownAs(reminder())), 'isola_strip_winter');
    });

    test('a phone that refuses the pictures still gets the reminder', () async {
      final plugin = _FakePlugin()..refusesPictures = true;
      await FlutterLocalNotificationsGateway(plugin: plugin).schedule(1, reminder());
      expect(plugin.scheduledIds, [1]);
      expect(plugin.details.single.largeIcon, isNull);
      expect(plugin.details.single.actions, hasLength(2));
    });

    test('a tap on a button is passed on and takes the notification away', () async {
      final plugin = _FakePlugin()
        ..shown = [
          const ActiveNotification(id: 7, tag: 'pet:pet-1#reminder:r1'),
          const ActiveNotification(id: 8, tag: 'pet:pet-1#reminder:r1'),
        ];
      final gateway = FlutterLocalNotificationsGateway(plugin: plugin);
      await gateway.ensureInitialized();
      plugin.onResponse!(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        id: 7,
        actionId: NotificationTaps.postponeAction,
        payload: 'reminder:r1',
      ));
      await Future<void>.delayed(Duration.zero);
      expect(NotificationTaps.instance.takePostpone(), 'r1');
      expect(NotificationTaps.instance.take(), isNull);
      expect(plugin.cancelled, [(7, 'pet:pet-1#reminder:r1')]);
    });
  });

  PlannedNotification notification({String? payload}) => PlannedNotification(
        at: DateTime(2026, 10, 22, 9),
        title: 'Vaccino',
        body: 'Moka',
        category: NotificationCategory.reminders,
        payload: payload,
      );

  group('the gateway', () {
    test('a failed start-up is retried by the next call, not remembered for the whole run',
        () async {
      final plugin = _FakePlugin()..initializeFailures = 1;
      final gateway = FlutterLocalNotificationsGateway(plugin: plugin);

      await expectLater(gateway.schedule(0, notification()), throwsA(isA<PlatformException>()));
      await gateway.schedule(1, notification(payload: 'reminder:abc'));

      expect(plugin.initializeCalls, 2);
      expect(plugin.scheduledIds, [1]);
      expect(plugin.payloads, ['reminder:abc']);
    });

    test('not being able to read the launching notification never stops scheduling', () async {
      final plugin = _FakePlugin()..launchDetailsThrow = true;
      final gateway = FlutterLocalNotificationsGateway(plugin: plugin);

      await gateway.schedule(0, notification());

      expect(plugin.scheduledIds, [0]);
    });
  });

  group('the scheduler', () {
    test('one notification the system refuses does not drop the rest', () async {
      final gateway = _FakeGateway()..refused.add(1);
      final scheduler = NotificationScheduler(
        gateway: gateway,
        loadReminders: () async => [
          for (var i = 0; i < 3; i++)
            ReminderEntry(
              id: 'r$i',
              petName: 'Moka',
              title: 'Visita $i',
              kind: EventKind.spot,
              dueAt: DateTime(2026, 10, 25 + i, 9),
            ),
        ],
        loadPets: () async => <PetProfile>[testPet('Moka')],
        isSignedIn: () => true,
        loadPreferences: () async => const NotificationPreferences(),
        now: () => DateTime(2026, 10, 22, 10),
        debounce: Duration.zero,
      );

      await scheduler.resync();

      // Two notifications per reminder: all but the refused one were scheduled.
      expect(gateway.scheduled.toSet(), hasLength(5));
      expect(scheduler.lastScheduleFailures, 1);
      expect(scheduler.lastScheduleError, isA<PlatformException>());
      scheduler.stop();
    });
  });

  group('asking for the permission', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    /// Runs as Android; the override is lifted inside the test body, before the
    /// framework checks that no debug variable was left changed.
    void androidTest(String name, Future<void> Function(WidgetTester tester) body) {
      testWidgets(name, (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          await body(tester);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    Future<BuildContext> pump(WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('it'),
          home: Builder(builder: (context) {
            captured = context;
            return const Scaffold();
          }),
        ),
      );
      return captured;
    }

    androidTest('a phone that has not allowed notifications is asked, once the owner agrees',
        (tester) async {
      final context = await pump(tester);
      var requested = 0;
      var resynced = 0;

      final result = maybeAskReminderNotificationPermission(
        context,
        readStatus: () async => PermissionStatus.denied,
        request: () async {
          requested++;
          return PermissionStatus.granted;
        },
        onGranted: () => resynced++,
      );
      await tester.pumpAndSettle();
      expect(find.text('Vuoi ricevere gli avvisi?'), findsOneWidget);
      // Why it is needed and what happens if refused, before the system dialog.
      expect(find.textContaining('Quokka ha bisogno del permesso per le notifiche'), findsOneWidget);
      expect(find.textContaining('non suoneranno'), findsOneWidget);
      await tester.tap(find.text('Continua'));
      await tester.pumpAndSettle();

      expect(await result, isTrue);
      expect(requested, 1);
      // The plan that could not be scheduled without the permission is rebuilt.
      expect(resynced, 1);
    });

    androidTest('"Non ora" does not trigger the system dialog', (tester) async {
      final context = await pump(tester);
      var requested = 0;

      final result = maybeAskReminderNotificationPermission(
        context,
        readStatus: () async => PermissionStatus.denied,
        request: () async {
          requested++;
          return PermissionStatus.granted;
        },
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Non ora'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(requested, 0);
    });

    androidTest('already allowed, refused for good, or asked twice already: stays quiet',
        (tester) async {
      final context = await pump(tester);

      expect(
        await maybeAskReminderNotificationPermission(context,
            readStatus: () async => PermissionStatus.granted),
        isTrue,
      );
      expect(
        await maybeAskReminderNotificationPermission(context,
            readStatus: () async => PermissionStatus.permanentlyDenied),
        isFalse,
      );

      SharedPreferences.setMockInitialValues({
        'vet_app.reminder_notification_permission_asks': maxReminderPermissionAsks,
      });
      expect(
        await maybeAskReminderNotificationPermission(context,
            readStatus: () async => PermissionStatus.denied),
        isFalse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Vuoi ricevere gli avvisi?'), findsNothing);
    });
  });
}
