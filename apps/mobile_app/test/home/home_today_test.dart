import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/home/application/home_today.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

final _now = DateTime(2026, 12, 24, 12);
final _late = DateTime(2026, 12, 9);
final _today = DateTime(2026, 12, 24, 18);
final _tomorrow = DateTime(2026, 12, 25, 9);

final _pet = PetProfile(
  id: 'furia',
  name: 'Furia',
  species: 'Gatto',
  breed: '',
  birthDateLabel: '',
  sex: 'Sconosciuto',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'F',
  accentColor: PetDemoStore.optionForSpecies('Gatto').accentColor,
  identityColor: AppIdentityColors.amber,
);

ReminderEntry _reminder(String id, DateTime dueAt, {bool done = false}) => ReminderEntry(
      id: id,
      petName: 'Furia',
      petId: 'furia',
      title: id,
      kind: EventKind.spot,
      dueAt: dueAt,
      isDone: done,
    );

HomeToday _of(List<ReminderEntry> reminders, {List<AnsweredOccurrence> answers = const []}) =>
    HomeToday.from(reminders, [_pet], _now, answers: answers);

AnsweredOccurrence _answer(String id,
        {DateTime? due, DateTime? at, DateTime? doneOn, bool done = true}) =>
    AnsweredOccurrence(
        reminderId: id, dueAt: due ?? _today, at: at ?? _now, done: done, doneOn: doneOn);

List<ReminderEntry> _done(HomeToday home) =>
    [for (final item in home.items) if (item.done) item.reminder];

void main() {
  test('tomorrow never covers what is late', () {
    final home = _of([_reminder('domani', _tomorrow), _reminder('pesata', _late)]);
    expect(home.next, isNull);
    expect(home.overdue.map((r) => r.id), ['pesata']);
    expect(home.toDoCount, 1);
  });

  test('something of today heads the block, late or not the rest', () {
    final home = _of([
      _reminder('domani', _tomorrow),
      _reminder('pesata', _late),
      _reminder('oggi', _today),
    ]);
    expect(home.next?.id, 'oggi');
    expect(home.toDoCount, 2);
  });

  test('nothing late and nothing today: what comes within 24 hours', () {
    expect(_of([_reminder('domani', _tomorrow)]).next?.id, 'domani');
    // Done today does not count as something left.
    final home = _of([_reminder('domani', _tomorrow), _reminder('fatto', _today, done: true)]);
    expect(home.next?.id, 'domani');
  });

  group('the answers of today', () {
    final repeating = ReminderEntry(
      id: 'vitamine',
      petName: 'Furia',
      petId: 'furia',
      title: 'Vitamine',
      kind: EventKind.recurring,
      dueAt: DateTime(2026, 12, 31, 9),
      intervalUnit: IntervalUnit.days,
      intervalValue: 7,
    );

    test('a repeating one done today counts, at the time it had', () {
      final home =
          _of([repeating], answers: [_answer('vitamine', due: DateTime(2026, 12, 24, 9))]);
      expect(_done(home).single.dueAt, DateTime(2026, 12, 24, 9));
      expect((home.doneToday, home.totalToday), (1, 1));
    });

    test('done early, it stands at the time it was done', () {
      final home = _of([repeating], answers: [_answer('vitamine', due: _tomorrow)]);
      expect(_done(home).single.dueAt, _now);
    });

    test('one of an earlier day ticked today is not a thing done today', () {
      final home = _of([_reminder('vecchio', _late, done: true)],
          answers: [_answer('vecchio', due: _late)]);
      expect((home.doneToday, home.totalToday), (0, 0));
      // Unless the owner said it happened today.
      final today = _of([repeating], answers: [_answer('vitamine', due: _late, doneOn: _now)]);
      expect(_done(today).single.dueAt, _now);
    });

    test('«Non fatto» and yesterday\'s answers are not things done today', () {
      expect(_done(_of([repeating], answers: [_answer('vitamine', done: false)])), isEmpty);
      expect(
          _done(_of([repeating], answers: [_answer('vitamine', at: DateTime(2026, 12, 23, 9))])),
          isEmpty);
      // Closed by «Non fatto» it is saved as done, but it was not.
      expect(
          _done(_of([_reminder('oggi', _today, done: true)], answers: [_answer('oggi', done: false)])),
          isEmpty);
    });

    test('a single one opened again is to be done, whatever was answered', () {
      final home = _of([_reminder('oggi', _today)], answers: [_answer('oggi')]);
      expect(_done(home), isEmpty);
      expect(home.next?.id, 'oggi');
    });

    test('each dose of a course counts by itself, in order of time', () {
      final course = ReminderEntry(
        id: 'ciclo',
        petName: 'Furia',
        petId: 'furia',
        title: 'Antibiotico',
        kind: EventKind.course,
        dueAt: DateTime(_now.year, _now.month, _now.day),
        courseDurationDays: 5,
        doseTimes: const ['00:00', '23:59'],
      );
      final once = _of([course], answers: [_answer('ciclo')]);
      expect((once.doneToday, once.totalToday), (1, 2));
      expect([for (final item in once.items) item.done], [true, false]);
      // «Fatto» twice never ticks the one still to come (owner, 2 January 2027).
      final twice = _of([course], answers: [_answer('ciclo'), _answer('ciclo')]);
      expect((twice.doneToday, twice.totalToday), (1, 2));
      expect(twice.next, isNull, reason: 'a dose comes first: it has its own row');
    });
  });

  test('the two numbers agree: a late one is part of the total', () {
    final home = _of([_reminder('pesata', _late), _reminder('fatto', _today, done: true)]);
    expect(home.toDoCount, 1);
    expect((home.doneToday, home.totalToday), (1, 2));
    for (final reminders in [
      [_reminder('pesata', _late)],
      [_reminder('fatto', _today, done: true)],
      [_reminder('oggi', _today), _reminder('pesata', _late)],
      <ReminderEntry>[],
    ]) {
      final home = _of(reminders);
      expect(home.totalToday - home.doneToday, home.toDoCount);
    }
  });
}
