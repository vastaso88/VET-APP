import 'package:flutter_test/flutter_test.dart';

import 'package:vet_app_mobile/features/notifications/application/notification_taps.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

void main() {
  final taps = NotificationTaps.instance;

  setUp(() {
    taps.take();
    taps.takeCourse();
  });

  test('only the notification that arrives when a reminder is due asks «Fatto?»; '
      'a dose opens itself', () {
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

    bool asks(PlannedNotification n) => n.payload?.startsWith(kReminderPayloadPrefix) ?? false;
    final asking = plan.where(asks).toList();
    expect(asking, hasLength(1));
    expect(asking.single.payload, 'reminder:abc');
    expect(asking.single.at, DateTime(2026, 10, 30, 9));
    // A dose opens its own sheet, with its day and its time.
    final doses = plan.where((n) => n.category == NotificationCategory.medicines).toList();
    expect(doses, hasLength(2));
    expect(doses.map((n) => n.payload),
        ['course:cure:20261025:0800', 'course:cure:20261026:0800']);
    // The evening-before heads-up opens the app only.
    expect(plan.where((n) => n.payload == null), isNotEmpty);
  });

  test('a tap on a dose is kept for the shell as it is, apart from reminders', () {
    taps.add('course:cure:20261025:0800');

    expect(taps.pendingReminderId.value, isNull);
    expect(taps.takeCourse(), 'course:cure:20261025:0800');
    expect(taps.takeCourse(), isNull);
    taps.add('course:');
    expect(taps.pendingCourse.value, isNull);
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

  test('«Tra 1 ora» puts off only a reminder; «Fatto» asks like a tap', () {
    taps.add('reminder:abc', action: NotificationTaps.postponeAction);
    expect(taps.takePostpone(), 'abc');
    expect(taps.takePostpone(), isNull, reason: 'handled once');
    expect(taps.take(), isNull);

    taps.add('reminder:abc', action: NotificationTaps.doneAction);
    expect(taps.take(), 'abc');
    expect(taps.takePostpone(), isNull);
  });
}
