import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/notifications/application/notification_scheduler.dart';
import 'package:vet_app_mobile/features/notifications/data/local_notifications_gateway.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

import 'notification_test_data.dart';

/// Stands in for the phone: keeps what is currently scheduled.
class FakeNotificationsGateway implements LocalNotificationsGateway {
  bool permission = true;
  final Map<int, PlannedNotification> scheduled = {};
  int cancelAllCalls = 0;
  int scheduleCalls = 0;

  @override
  Future<bool> canNotify() async => permission;

  /// What was rung at once, being late.
  final List<PlannedNotification> rung = [];
  int cancelPendingCalls = 0;

  /// The least there was on the phone since the first plan: never a moment without.
  int fewest = 1 << 30;

  @override
  Future<void> cancelPending() async {
    cancelPendingCalls++;
    scheduled.clear();
  }

  @override
  Future<Set<int>> pending() async => scheduled.keys.toSet();

  @override
  Future<void> ringNow(int id, PlannedNotification notification) async {
    scheduled.remove(id);
    rung.add(notification);
  }

  @override
  Future<void> cancelScheduled(int id) async {
    scheduled.remove(id);
    if (scheduled.length < fewest) fewest = scheduled.length;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }

  final List<String> shownCancelledForPets = [];

  @override
  Future<List<ShownNotice>> shown() async => const [];

  @override
  Future<void> cancelShown(ShownNotice notice) async {}

  @override
  Future<void> cancelShownForPet(String petId) async => shownCancelledForPets.add(petId);

  @override
  Future<void> schedule(int id, PlannedNotification notification) async {
    scheduleCalls++;
    scheduled[id] = notification;
  }

  List<String> get titles => [for (final n in scheduled.values) n.title];
}

void main() {
  late FakeNotificationsGateway gateway;
  late List<ReminderEntry> reminders;
  late List<PetProfile> pets;
  late bool signedIn;
  late NotificationPreferences preferences;
  late NotificationScheduler scheduler;

  ReminderEntry visit(String id, String title, DateTime at) =>
      ReminderEntry(id: id, petName: 'Moka', title: title, kind: EventKind.spot, dueAt: at);

  setUp(() {
    gateway = FakeNotificationsGateway();
    reminders = [visit('r1', 'Vaccino', DateTime(2026, 10, 9, 9))];
    pets = [testPet('Moka', birth: '20 ott 2021')];
    signedIn = true;
    preferences = const NotificationPreferences();
    scheduler = NotificationScheduler(
      gateway: gateway,
      loadReminders: () async => reminders,
      loadPets: () async => pets,
      isSignedIn: () => signedIn,
      loadPreferences: () async => preferences,
      now: () => DateTime(2026, 10, 7, 10),
      debounce: Duration.zero,
    );
  });

  tearDown(() => scheduler.stop());

  test('schedules the whole plan', () async {
    await scheduler.resync();
    expect(gateway.titles, [
      'Domani: Vaccino',
      'Vaccino',
      'Compleanno in arrivo',
      'Buon compleanno, Moka!',
    ]);
  });

  test('an edited reminder replaces the old notifications', () async {
    await scheduler.resync();
    reminders = [visit('r1', 'Vaccino annuale', DateTime(2026, 10, 10, 11))];
    await scheduler.resync();
    expect(gateway.titles, contains('Vaccino annuale'));
    expect(gateway.titles, isNot(contains('Vaccino')));
    expect(gateway.scheduled.length, 4);
  });

  test('a deleted reminder or pet leaves nothing behind', () async {
    await scheduler.resync();
    reminders = [];
    pets = [];
    await scheduler.resync();
    expect(gateway.scheduled, isEmpty);
  });

  test('a change notifier tick re-plans on its own', () async {
    final changes = ValueNotifier<int>(0);
    scheduler.listenTo(changes);
    reminders = [visit('r2', 'Controllo peso', DateTime(2026, 10, 8, 17))];
    changes.value++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await scheduler.resync();
    expect(gateway.titles, contains('Controllo peso'));
  });

  test('after a change only what differs is written again on the phone', () async {
    final changes = ValueNotifier<int>(0);
    scheduler.listenTo(changes);
    Future<void> change(List<ReminderEntry> after) async {
      reminders = after;
      changes.value++;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    final kept = visit('r1', 'Vaccino', DateTime(2026, 10, 9, 9));
    final done = visit('r2', 'Controllo peso', DateTime(2026, 10, 8, 17));
    await change([kept, done]);
    final whole = {...gateway.scheduled};
    gateway.scheduleCalls = 0;

    await change([kept, done.copyWith(isDone: true)]);
    expect(gateway.scheduleCalls, 0);
    expect(gateway.titles, isNot(contains('Controllo peso')));
    expect(gateway.titles, contains('Vaccino'));

    await change([kept, done]);
    expect(gateway.scheduleCalls, lessThan(whole.length));
    expect(gateway.scheduled.keys.toSet(), whole.keys.toSet());

    // Back in the foreground everything is written again.
    gateway.scheduleCalls = 0;
    scheduler.requestResync();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(gateway.scheduleCalls, whole.length);
  });

  test('switched-off category and missing permission', () async {
    preferences = const NotificationPreferences(birthdays: false);
    await scheduler.resync();
    expect(gateway.titles, ['Domani: Vaccino', 'Vaccino']);

    gateway.permission = false;
    await scheduler.resync();
    expect(gateway.scheduled, isEmpty);
  });

  test('logout clears everything; signed out schedules nothing', () async {
    await scheduler.resync();
    await scheduler.clearAll();
    expect(gateway.scheduled, isEmpty);
    expect(gateway.cancelAllCalls, 1);

    signedIn = false;
    await scheduler.resync();
    expect(gateway.scheduled, isEmpty);
  });

  group('the antibiotic of 8:00 and 20:00 (owner, 31 Dec: no notification, but in the list)', () {
    late DateTime now;
    late List<AnsweredOccurrence> answers;
    late bool readable;
    final antibiotic = ReminderEntry(
      id: 'cure',
      petName: 'Moka',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(2026, 10, 7, 8),
      courseDurationDays: 3,
      doseTimes: const ['08:00', '20:00'],
    );
    final first = DateTime(2026, 10, 7, 8), second = DateTime(2026, 10, 7, 20);
    AnsweredOccurrence given(DateTime at) => AnsweredOccurrence(
        reminderId: 'cure', dueAt: antibiotic.dueAt, at: at, done: true);
    List<DateTime> onPhone() => [for (final n in gateway.scheduled.values) n.at]..sort();

    /// Every opening of the app is a scheduler that remembers nothing.
    Future<void> openAppAt(DateTime moment) async {
      now = moment;
      final opened = NotificationScheduler(
        gateway: gateway,
        loadReminders: () async =>
            readable ? [antibiotic] : throw const ReminderSyncException('offline'),
        loadPets: () async => [testPet('Moka')],
        isSignedIn: () => true,
        loadPreferences: () async => preferences,
        loadAnswers: () async => answers,
        now: () => now,
        debounce: Duration.zero,
      );
      await opened.resync();
      opened.stop();
    }

    setUp(() {
      answers = [];
      readable = true;
    });

    test('late on the phone, opening the app rings it instead of losing it', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      expect(onPhone(), contains(first));
      // Android has not rung it yet (no exact alarms): the app is opened at 8:20.
      await openAppAt(DateTime(2026, 10, 7, 8, 20));
      expect([for (final n in gateway.rung) n.at], [first]);
      expect(gateway.rung.single.payload, 'course:cure:20261007:0800');
      expect(onPhone().first, second);
      // Once only.
      await openAppAt(DateTime(2026, 10, 7, 8, 25));
      expect(gateway.rung, hasLength(1));
    });

    test('one that rang by itself does not ring again', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      gateway.scheduled.removeWhere((_, n) => n.at == first);
      await openAppAt(DateTime(2026, 10, 7, 8, 20));
      expect(gateway.rung, isEmpty);
    });

    test('in its own minute it is left to the phone', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      await openAppAt(DateTime(2026, 10, 7, 8, 0, 30));
      expect(gateway.rung, isEmpty);
      expect(onPhone(), contains(first));
    });

    test('given already, or hours old, it does not ring', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      answers = [given(DateTime(2026, 10, 7, 7, 50))];
      await openAppAt(DateTime(2026, 10, 7, 8, 20));
      expect(gateway.rung, isEmpty);
      expect(onPhone().first, second);

      answers = [];
      gateway.scheduled.clear();
      await openAppAt(DateTime(2026, 10, 7, 7));
      await openAppAt(DateTime(2026, 10, 7, 12));
      expect(gateway.rung, isEmpty);
      expect(onPhone().first, second);
    });

    test('«Fatto» a little early silences that dose and no other', () async {
      answers = [given(DateTime(2026, 10, 7, 7, 40))];
      await openAppAt(DateTime(2026, 10, 7, 7, 41));
      expect(onPhone().take(2), [second, DateTime(2026, 10, 8, 8)]);
    });

    test('reminders that cannot be read leave the phone as it is', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      final before = onPhone();
      readable = false;
      try {
        await openAppAt(DateTime(2026, 10, 7, 7, 30));
      } catch (_) {}
      expect(onPhone(), before);
    });

    test('planning again never empties the phone', () async {
      await openAppAt(DateTime(2026, 10, 7, 7));
      gateway.fewest = 1 << 30;
      await openAppAt(DateTime(2026, 10, 7, 20, 30));
      expect(gateway.cancelPendingCalls, 0);
      expect(gateway.fewest, greaterThan(0));
      expect(onPhone(), everyElement(predicate<DateTime>((at) => at.isAfter(now))));
    });
  });

  test('web: the no-op gateway accepts every call silently', () async {
    const noop = NoopNotificationsGateway();
    expect(await noop.canNotify(), isFalse);
    await noop.cancelAll();
  });
}
