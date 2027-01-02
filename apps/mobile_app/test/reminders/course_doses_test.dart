import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/home/application/home_today.dart';
import 'package:vet_app_mobile/features/notifications/application/arrived_notices.dart';
import 'package:vet_app_mobile/features/notifications/domain/notification_plan.dart';
import 'package:vet_app_mobile/features/reminders/application/calendar_activities.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/course_doses.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';

ReminderEntry course({
  String id = 'course-1',
  DateTime? start,
  int days = 3,
  List<String> times = const ['08:00', '20:00'],
  bool done = false,
}) =>
    ReminderEntry(
      id: id,
      petName: 'Moka',
      title: 'antibiotico',
      kind: EventKind.course,
      dueAt: start ?? DateTime(2027, 1, 2),
      courseDurationDays: days,
      doseTimes: times,
      category: ReminderCategory.therapy,
      isDone: done,
    );

AnsweredOccurrence answer(DateTime planned, String time,
        {DoseAnswer answer = DoseAnswer.given, DateTime? at, String id = 'course-1'}) =>
    AnsweredOccurrence.dose(
        reminderId: id, dueAt: planned, dose: time, answer: answer, at: at ?? planned);

/// As the app wrote it before the doses were told apart.
AnsweredOccurrence older(DateTime at, {bool done = true}) => AnsweredOccurrence(
    reminderId: 'course-1', dueAt: DateTime(2027, 1, 2), at: at, done: done);

List<DoseState> states(ReminderEntry course, DateTime now,
        {List<AnsweredOccurrence> answers = const [], DateTime? askedFrom, DateTime? day}) =>
    [
      for (final dose
          in CourseDoses(course, now: now, answers: answers, askedFrom: askedFrom).on(day ?? now))
        dose.state,
    ];

void main() {
  final morning = DateTime(2027, 1, 2, 8), evening = DateTime(2027, 1, 2, 20);

  group('one dose, one answer', () {
    test('what the owner filmed: six «Fatto» at noon leave the one of 20:00 to be done', () {
      final now = DateTime(2027, 1, 2, 12, 41);
      final answers = [for (var i = 0; i < 6; i++) older(now.add(Duration(seconds: i)))];
      expect(states(course(), now, answers: answers), [DoseState.given, DoseState.ahead]);

      // And it rings.
      final planned = planNotifications(
          reminders: [course()], pets: const [], now: now, answers: answers);
      expect(planned.first.at, evening);
      expect(planned.first.payload, 'course:course-1:20270102:2000');
      // And so the calendar does not tick the day.
      final calendar = CalendarActivities.of([course()], now: now, answers: answers);
      expect(calendar.doneOn(calendar.entries.single, now), isFalse);
    });

    test('the one of the evening never stands for the one of the morning', () {
      final now = DateTime(2027, 1, 2, 20, 5);
      expect(states(course(), now, answers: [answer(evening, '20:00')]),
          [DoseState.open, DoseState.given]);
      expect(states(course(), now, answers: [older(now)]), [DoseState.given, DoseState.open],
          reason: 'an answer of before did not say which: the first that had come');
    });

    test('given, not given, not remembered, opened again', () {
      final now = DateTime(2027, 1, 2, 21);
      for (final (said, state) in [
        (DoseAnswer.given, DoseState.given),
        (DoseAnswer.notGiven, DoseState.notGiven),
        (DoseAnswer.unknown, DoseState.unknown),
        (DoseAnswer.reopened, DoseState.open),
      ]) {
        expect(states(course(), now, answers: [answer(morning, '08:00', answer: said)]),
            [state, DoseState.open]);
      }
    });
  });

  group('when it can be marked', () {
    test('from an hour before, not a minute earlier', () {
      expect(states(course(), DateTime(2027, 1, 2, 18, 59)).last, DoseState.ahead);
      expect(states(course(), DateTime(2027, 1, 2, 19)).last, DoseState.open);
    });

    test('with drops every hour, half of the gap', () {
      final drops = course(times: [for (var hour = 8; hour < 20; hour++) '${'$hour'.padLeft(2, '0')}:00']);
      final doses = CourseDoses(drops, now: DateTime(2027, 1, 2, 9, 20)).today;
      expect(doses[2].state, DoseState.ahead);
      expect(doses[2].opensAt, DateTime(2027, 1, 2, 9, 30));
    });

    test('«now» until a quarter of an hour after, then the app asks when', () {
      CourseDose at(DateTime now) => CourseDoses(course(), now: now).today.first;
      expect(at(DateTime(2027, 1, 2, 8, 15)).isNow(DateTime(2027, 1, 2, 8, 15)), isTrue);
      expect(at(DateTime(2027, 1, 2, 8, 16)).isNow(DateTime(2027, 1, 2, 8, 16)), isFalse);
    });

    test('the hour chosen for a dose without hours is of its own day', () {
      final now = DateTime(2027, 1, 3, 9);
      final dose = CourseDoses(course(times: const []), now: now).on(DateTime(2027, 1, 2)).single;
      bool past(DateTime at) => !at.isAfter(now);
      expect(doseMoment(dose, 20, 0, past), DateTime(2027, 1, 2, 20));
      final today = CourseDoses(course(times: const []), now: now).today.single;
      expect(doseMoment(today, 20, 0, past), isNull);
    });

    test('without hours there is one a day, all day long', () {
      final plain = course(times: const []);
      expect(states(plain, DateTime(2027, 1, 2, 0, 5)), [DoseState.open]);
      final dose = CourseDoses(plain, now: DateTime(2027, 1, 2, 22)).today.single;
      expect(dose.isNow(DateTime(2027, 1, 2, 22)), isTrue);
      expect(dose.key, 'course-1-20270102');
    });
  });

  group('the days before', () {
    test('at midnight what was not answered stays, until it is', () {
      final now = DateTime(2027, 1, 3, 0, 5);
      final doses = CourseDoses(course(), now: now, answers: [answer(morning, '08:00')]);
      expect([for (final dose in doses.pastOpen) dose.time], ['20:00']);
    });

    test('nothing is asked of before the app kept the doses', () {
      final now = DateTime(2027, 1, 4, 12);
      final doses =
          CourseDoses(course(), now: now, askedFrom: DateTime(2027, 1, 3, 15));
      expect([for (final dose in doses.pastOpen) dose.planned],
          [DateTime(2027, 1, 3, 8), DateTime(2027, 1, 3, 20)]);
    });

    test('nor of before the course was entered', () {
      final entered = DateTime(2027, 1, 2, 12);
      final doses = CourseDoses(course(id: 'promemoria-${entered.microsecondsSinceEpoch}'),
          now: DateTime(2027, 1, 2, 21));
      expect([for (final dose in doses.today) dose.state], [DoseState.unasked, DoseState.open]);
    });

    test('a dose of 23:30 given after midnight is of its day', () {
      final late = course(times: const ['23:30']);
      final planned = DateTime(2027, 1, 2, 23, 30), at = DateTime(2027, 1, 3, 0, 10);
      final now = DateTime(2027, 1, 3, 0, 15);
      final answers = [answer(planned, '23:30', at: at)];
      expect(states(late, now, answers: answers, day: DateTime(2027, 1, 2)), [DoseState.given]);
      expect(states(late, now, answers: answers), [DoseState.ahead]);
      final dose = CourseDoses(late, now: now).on(DateTime(2027, 1, 2)).single;
      expect(doseMoment(dose, 0, 10, (at) => !at.isAfter(now)), at);
    });
  });

  group('changes', () {
    test('hours changed after an answer: it goes to the nearest dose', () {
      final changed = course(times: const ['07:00', '19:00']);
      expect(states(changed, DateTime(2027, 1, 2, 12), answers: [answer(morning, '08:00')]),
          [DoseState.given, DoseState.ahead]);
    });

    test('moved, it rings then and only it', () {
      final now = DateTime(2027, 1, 2, 12);
      final moved = AnsweredOccurrence.moved(
          reminderId: 'course-1',
          dueAt: evening,
          dose: '20:00',
          movedTo: DateTime(2027, 1, 2, 21, 30));
      final doses = CourseDoses(course(), now: now, answers: [moved]);
      expect(doses.today.last.at, DateTime(2027, 1, 2, 21, 30));
      expect(doses.on(DateTime(2027, 1, 3)).last.at, DateTime(2027, 1, 3, 20));
      final planned =
          planNotifications(reminders: [course()], pets: const [], now: now, answers: [moved]);
      expect([for (final one in planned.take(2)) one.at],
          [DateTime(2027, 1, 2, 21, 30), DateTime(2027, 1, 3, 8)]);
      expect(doses.around(doses.today.first).after, DateTime(2027, 1, 2, 21, 30));
    });

    test('over the change of the clock the hours stay the same', () {
      final spring = course(start: DateTime(2027, 3, 27));
      final doses = CourseDoses(spring, now: DateTime(2027, 3, 27, 9));
      expect([for (final dose in doses.all) dose.planned.hour], [8, 20, 8, 20, 8, 20]);
      expect({for (final dose in doses.all) dose.key}, hasLength(6));
    });

    test('over when every dose has an answer; ended early nothing is asked', () {
      final all = [
        for (var day = 2; day < 5; day++)
          for (final hour in [8, 20])
            answer(DateTime(2027, 1, day, hour), '${'$hour'.padLeft(2, '0')}:00',
                answer: day == 3 ? DoseAnswer.notGiven : DoseAnswer.given),
      ];
      final now = DateTime(2027, 1, 4, 20, 5);
      expect(CourseDoses(course(), now: now, answers: all).isOver, isTrue);
      expect(CourseDoses(course(), now: now, answers: all.skip(1)).isOver, isFalse);
      expect(states(course(done: true), now), [DoseState.unasked, DoseState.unasked]);
    });
  });

  test('Home, the marks, the calendar and the notifications say the same', () {
    final now = DateTime(2027, 1, 3, 20, 5);
    final answers = [
      answer(morning, '08:00'),
      answer(evening, '20:00', answer: DoseAnswer.notGiven),
      answer(DateTime(2027, 1, 3, 8), '08:00', at: DateTime(2027, 1, 3, 8, 5)),
    ];
    final home = HomeToday.from([course()], const [], now, answers: answers);
    expect([for (final item in home.items) item.done], [true, false]);
    expect((home.toDoCount, home.doneToday, home.totalToday, home.toMarkCount(now)), (1, 1, 2, 1));
    expect(home.pastDoses, isEmpty);

    final read = readNotices(
      shown: const [],
      reminders: [course()],
      pets: const [],
      postponedUntil: const {},
      answers: answers,
      now: now,
    );
    expect([for (final notice in read.notices) notice.dose], ['course-1-20270103-2000']);

    final calendar = CalendarActivities.of([course()], now: now, answers: answers);
    expect([for (var day = 2; day < 5; day++) calendar.doneOn(course(), DateTime(2027, 1, day))],
        [false, false, false]);

    final given = [...answers, answer(DateTime(2027, 1, 3, 20), '20:00', at: now)];
    expect(CalendarActivities.of([course()], now: now, answers: given)
        .doneOn(course(), DateTime(2027, 1, 3)), isTrue);
    expect(HomeToday.from([course()], const [], now, answers: given).toDoCount, 0);
  });

  test('a day not all given is «tutto segnato», not «tutto fatto»', () {
    final now = DateTime(2027, 1, 2, 21);
    final home = HomeToday.from([course()], const [], now, answers: [
      answer(morning, '08:00', answer: DoseAnswer.notGiven),
      answer(evening, '20:00'),
    ]);
    expect(home.allMarked, isTrue);
    expect((home.doneToday, home.totalToday), (1, 2));
  });

  test('what the medical history keeps of a day', () {
    final now = DateTime(2027, 1, 2, 21);
    final doses = CourseDoses(course(times: const ['08:00', '14:00', '20:00']), now: now, answers: [
      answer(morning, '08:00', at: DateTime(2027, 1, 2, 8, 5)),
      answer(DateTime(2027, 1, 2, 14), '14:00', answer: DoseAnswer.unknown),
      answer(evening, '20:00', answer: DoseAnswer.notGiven),
    ]).today;
    final meta = dosesMeta(doses);
    expect(meta, 'doses:08:00=08:05;14:00=?;20:00=-');
    expect([for (final one in parseDosesMeta(meta)) (one.time, one.answer)], [
      ('08:00', DoseAnswer.given),
      ('14:00', DoseAnswer.unknown),
      ('20:00', DoseAnswer.notGiven),
    ]);
    expect(parseDosesMeta('12 KB'), isEmpty);
  });

  test('an answer comes back from the phone as it was written', () {
    for (final one in [
      older(morning),
      AnsweredOccurrence.dose(
        reminderId: 'a',
        dueAt: morning,
        dose: '08:00',
        answer: DoseAnswer.unknown,
        at: morning,
        pending: DosePending.first,
      ),
      AnsweredOccurrence.moved(
          reminderId: 'a', dueAt: evening, dose: '20:00', movedTo: DateTime(2027, 1, 2, 21)),
    ]) {
      expect(AnsweredOccurrence.fromJson(one.toJson().cast<String, dynamic>())!.toJson(),
          one.toJson());
    }
  });
}
