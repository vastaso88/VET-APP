import 'package:flutter_test/flutter_test.dart';

import 'package:vet_app_mobile/features/notifications/application/notification_taps.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

void main() {
  final taps = NotificationTaps.instance;

  setUp(taps.take);

  test('only the notification that arrives when a reminder is due carries its id', () {
    final plan = planNotifications(
      reminders: [
        ReminderEntry(
          id: 'abc',
          petName: 'Moka',
          title: 'Richiamo',
          kind: EventKind.spot,
          dueAt: DateTime(2026, 10, 30, 9),
        ),
        ReminderEntry(
          id: 'cure',
          petName: 'Moka',
          title: 'Antibiotico',
          kind: EventKind.course,
          dueAt: DateTime(2026, 10, 25),
          courseDurationDays: 2,
          doseTimes: const ['08:00'],
        ),
      ],
      pets: const [],
      now: DateTime(2026, 10, 21, 10),
    );

    final withPayload = plan.where((n) => n.payload != null).toList();
    expect(withPayload, hasLength(1));
    expect(withPayload.single.payload, 'reminder:abc');
    expect(withPayload.single.at, DateTime(2026, 10, 30, 9));
    // The evening-before heads-up and the medicine doses open the app only.
    expect(plan.where((n) => n.payload == null), isNotEmpty);
  });

  test('a tap on a reminder notification is kept until the shell takes it, once', () {
    taps.add('reminder:abc');

    expect(taps.pendingReminderId.value, 'abc');
    expect(taps.take(), 'abc');
    expect(taps.take(), isNull);
  });

  test('a newer tap replaces one not handled yet: nothing is queued or replayed', () {
    taps.add('reminder:allarme-2');
    taps.add('reminder:allarme-5');

    expect(taps.take(), 'allarme-5');
    expect(taps.take(), isNull);
  });

  test('the reading of the launch tap never fails the shell', () async {
    taps.readingLaunch(Future<void>.error(StateError('plugin')));
    await expectLater(taps.launchRead, completes);
  });

  test('every notification keeps its id at a re-plan, and no two share one', () {
    PlannedNotification at(int minute, String id) => PlannedNotification(
          at: DateTime(2026, 12, 9, 10, 20 + minute),
          title: 'Promemoria',
          body: 'allarme $id',
          category: NotificationCategory.reminders,
          payload: 'reminder:$id',
          petId: 'pet-tigre',
        );
    final first = [for (var i = 1; i <= 5; i++) at(i, 'allarme-$i')];
    final before = notificationIds(first);
    // Two of them rang and the plan is made again: the others keep their ids, so a
    // notification already in the shade never takes another reminder's tap.
    final after = notificationIds(first.sublist(2));

    expect(before.toSet(), hasLength(5));
    expect(after, before.sublist(2));
    expect(before.every((id) => id >= 0 && id <= 0x7fffffff), isTrue);
    // The same notification twice in one plan still gets two ids.
    expect(notificationIds([first[0], first[0]]).toSet(), hasLength(2));
  });

  test('other payloads are ignored', () {
    taps.add(null);
    taps.add('birthday:moka');
    taps.add('reminder:');

    expect(taps.pendingReminderId.value, isNull);
  });
}
