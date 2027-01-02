import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/notifications/application/arrived_notices.dart';
import 'package:vet_app_mobile/features/notifications/data/local_notifications_gateway.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/notifications/presentation/notice_mark.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import 'notification_test_data.dart';

/// The owner, 28/12: the app's icon says 1 and nothing inside says what it is.

final _now = DateTime(2026, 12, 28, 18, 55);
final _today = DateTime(2026, 12, 28), _tomorrow = DateTime(2026, 12, 29);

void main() {
  final thor = testPet('Thor', birth: '20 ott 2021');

  ReminderEntry activity(String id, DateTime dueAt, {bool isDone = false}) => ReminderEntry(
        id: id,
        petName: thor.name,
        petId: thor.id,
        title: 'Antiparassitario',
        kind: EventKind.spot,
        dueAt: dueAt,
        isDone: isDone,
      );
  final course = ReminderEntry(
    id: 'cure',
    petName: thor.name,
    petId: thor.id,
    title: 'Terapia',
    kind: EventKind.course,
    dueAt: DateTime(2026, 12, 27, 8),
    courseDurationDays: 5,
    doseTimes: const ['08:00', '18:30'],
  );
  ShownNotice shown(String? subject) => ShownNotice(
      id: subject.hashCode, tag: 'pet:${thor.id}${subject == null ? '' : '#$subject'}');
  ArrivedNotice of(String? reminderId, [DateTime? day, String? dose]) =>
      ArrivedNotice(petId: thor.id, reminderId: reminderId, day: day, dose: dose);
  ArrivedNotice dose(String time) => of('cure', _today, 'cure-20261228$time');

  ({Set<ArrivedNotice> notices, List<ShownNotice> dealtWith}) read({
    List<ShownNotice> shade = const [],
    List<ReminderEntry> reminders = const [],
    List<PetProfile>? pets,
    Map<String, DateTime> postponedUntil = const {},
    List<AnsweredOccurrence> answers = const [],
    DateTime? now,
  }) =>
      readNotices(
        shown: shade,
        reminders: reminders,
        pets: pets ?? [thor],
        postponedUntil: postponedUntil,
        answers: answers,
        askedFrom: _today,
        now: now ?? _now,
      );

  test('what a notification is about survives in its tag', () {
    final plan = planNotifications(
      reminders: [activity('r1', DateTime(2026, 12, 30, 9)), course],
      pets: [thor],
      now: _now,
    );
    final subjects = {
      for (final planned in plan) ShownNotice(id: 1, tag: notificationTag(planned)!).subject,
    };
    expect(subjects, {
      'reminder:r1',
      'tomorrow:r1',
      for (final day in [29, 30, 31])
        for (final time in ['0800', '1830']) 'course:cure:202612$day:$time',
      'birthday',
    });
    expect({for (final planned in plan) ShownNotice(id: 1, tag: notificationTag(planned)!).petId},
        {thor.id});
  });

  group('an activity', () {
    final due = activity('r1', DateTime(2026, 12, 28, 18, 30));

    test('waits from its time on, with its notification or without', () {
      expect(read(reminders: [due]).notices, {of('r1', _today)});
      final both = read(shade: [shown('reminder:r1')], reminders: [due]);
      expect(both.notices, {of('r1', _today)});
      expect(both.dealtWith, isEmpty);
      expect(read(reminders: [activity('r2', DateTime(2026, 12, 28, 21))]).notices, isEmpty);
    });

    test('answered in the app, its notification leaves the shade: the 1 goes', () {
      final notice = shown('reminder:r1');
      final read_ = read(shade: [notice], reminders: [activity('r1', due.dueAt, isDone: true)]);
      expect(read_.notices, isEmpty);
      expect(read_.dealtWith, [notice]);
    });

    test('so when it is deleted, or postponed until its new time', () {
      final notice = shown('reminder:r1');
      expect(read(shade: [notice]).dealtWith, [notice]);
      final later = {'r1': DateTime(2026, 12, 28, 19, 55)};
      final put = read(shade: [notice], reminders: [due], postponedUntil: later);
      expect(put.notices, isEmpty);
      expect(put.dealtWith, [notice]);
      expect(
          read(reminders: [due], postponedUntil: later, now: DateTime(2026, 12, 28, 20)).notices,
          {of('r1', _today)});
    });

    test('the phone rings at the minute: the seconds of the due time take nothing away', () {
      final notice = shown('reminder:r1');
      final now = DateTime(2026, 12, 28, 20, 0, 6);
      final late = activity('r1', DateTime(2026, 12, 28, 20, 0, 26));
      expect(read(shade: [notice], reminders: [late], now: now).dealtWith, isEmpty);
      final put = read(
        shade: [notice],
        reminders: [due],
        postponedUntil: {'r1': DateTime(2026, 12, 28, 20, 0, 26)},
        now: now,
      );
      expect(put.dealtWith, isEmpty);
      expect(put.notices, {of('r1', _today)});
    });

    test('«Domani: …» leads to its day, and is over when that day comes', () {
      final visit = activity('r3', DateTime(2026, 12, 29, 10));
      final notice = shown('tomorrow:r3');
      expect(read(shade: [notice], reminders: [visit]).notices, {of('r3', _tomorrow)});
      expect(
          read(shade: [notice], reminders: [visit], now: DateTime(2026, 12, 29, 7)).dealtWith,
          [notice]);
    });
  });

  test('a dose waits until it is answered; the next one waits again', () {
    final notice = shown('course:cure');
    AnsweredOccurrence given(int hour) => AnsweredOccurrence(
        reminderId: 'cure', dueAt: course.dueAt, at: DateTime(2026, 12, 28, hour), done: true);
    List<ShownNotice> dealtWith(List<AnsweredOccurrence> answers) =>
        read(shade: [notice], reminders: [course], answers: answers).dealtWith;

    expect(read(shade: [notice], reminders: [course]).notices, {dose('-0800'), dose('-1830')});
    expect(read(reminders: [course], answers: [given(8)]).notices, {dose('-1830')});
    expect(dealtWith([given(8)]), isEmpty, reason: 'the evening dose has come too');
    expect(dealtWith([given(8), given(18)]), [notice]);

    // Each notification is about its own dose, also answered «Non fatta».
    final morning = shown('course:cure:20261228:0800'), evening = shown('course:cure:20261228:1830');
    final said = AnsweredOccurrence.dose(
        reminderId: 'cure',
        dueAt: DateTime(2026, 12, 28, 18, 30),
        dose: '18:30',
        answer: DoseAnswer.notGiven,
        at: _now);
    final after = read(shade: [morning, evening], reminders: [course], answers: [said]);
    expect(after.notices, {dose('-0800')});
    expect(after.dealtWith, [evening]);
  });

  test('tapped in the shade or opened, a dose still waits; postponed, it comes back', () {
    expect(read(reminders: [course]).notices, {dose('-0800'), dose('-1830')});
    final early = DateTime(2026, 12, 28, 7);
    expect(read(reminders: [course], now: early).notices, isEmpty);
    final put = [
      AnsweredOccurrence.moved(
          reminderId: 'cure',
          dueAt: DateTime(2026, 12, 28, 18, 30),
          dose: '18:30',
          movedTo: DateTime(2026, 12, 28, 21)),
    ];
    expect(read(reminders: [course], answers: put).notices, {dose('-0800')});
    expect(read(reminders: [course], answers: put, now: DateTime(2026, 12, 28, 21)).notices,
        {dose('-0800'), dose('-1830')});
  });

  test('postponed before its own time, the mark comes at the moment chosen', () {
    // Tapped «Domani: visita» and postponed to this evening.
    final visit = activity('r4', DateTime(2026, 12, 29, 10));
    final put = {'r4': DateTime(2026, 12, 28, 20)};
    final notice = shown('reminder:r4');
    expect(read(reminders: [visit], postponedUntil: put).notices, isEmpty);
    final evening = read(
        shade: [notice],
        reminders: [visit],
        postponedUntil: put,
        now: DateTime(2026, 12, 28, 20, 0, 5));
    expect(evening.notices, {of('r4', _today)});
    expect(evening.dealtWith, isEmpty, reason: 'its notification stays in the shade too');
    expect(momentsOfNotices([visit], put, _now), [_tomorrow, put['r4'], visit.dueAt]);
  });

  test('a course without hours waits from the hour it rings at, until answered', () {
    final plain = ReminderEntry(
      id: course.id,
      petName: course.petName,
      petId: course.petId,
      title: course.title,
      kind: course.kind,
      dueAt: course.dueAt,
      courseDurationDays: course.courseDurationDays,
    );
    expect(read(reminders: [plain], now: DateTime(2026, 12, 28, 7, 30)).notices, isEmpty);
    expect(read(reminders: [plain], now: DateTime(2026, 12, 28, 8)).notices, {dose('')});
    final given = AnsweredOccurrence(
        reminderId: 'cure', dueAt: plain.dueAt, at: DateTime(2026, 12, 28, 9), done: true);
    expect(read(reminders: [plain], answers: [given]).notices, isEmpty);
    expect(momentsOfNotices([plain], const {}, DateTime(2026, 12, 28, 7)),
        contains(DateTime(2026, 12, 28, 8)));
  });

  test('a birthday and one from an older version lead to the animal', () {
    final result = read(shade: [shown('birthday'), shown(null)]);
    expect(result.notices, {of(null)});
    expect(result.dealtWith, isEmpty);
  });

  testWidgets('the mark says how many, and takes no room', (tester) async {
    addTearDown(() => ArrivedNotices.instance.debugShow(const {}));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(
        child: NoticeMarked(count: (notices) => notices.ofPets, child: const Icon(Icons.pets)),
      ),
    ));
    final alone = tester.getRect(find.byIcon(Icons.pets));
    expect(find.byType(NoticeMark), findsNothing);

    ArrivedNotices.instance.debugShow({of('r1', _today), of('r2', _today), of(null)});
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('3 avvisi da vedere'), findsOneWidget);
    expect(tester.getRect(find.byIcon(Icons.pets)), alone);
    expect(ArrivedNotices.instance.ofActivities, 2);
    expect(ArrivedNotices.instance.onDay(_tomorrow), 0);
  });
}
