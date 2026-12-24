import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/home/application/home_today.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/today_widget_plan.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

PetProfile _pet(String name, {String species = 'Gatto', bool memorial = false}) => PetProfile(
      id: 'pet-$name',
      name: name,
      species: species,
      breed: '',
      birthDateLabel: '',
      sex: '',
      weightLabel: '',
      medicalNote: 'nota riservata',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: '',
      accentColor: Colors.blue,
      identityColor: Colors.blue,
      isMemorial: memorial,
    );

ReminderEntry _reminder(
  String title,
  DateTime due, {
  String pet = 'Luna',
  EventKind kind = EventKind.spot,
  bool allDay = false,
  bool done = false,
  int? days,
  IntervalUnit? unit,
}) =>
    ReminderEntry(
      id: 'id-$title',
      petName: pet,
      petId: 'pet-$pet',
      title: title,
      kind: kind,
      dueAt: due,
      allDay: allDay,
      note: 'nota riservata',
      isDone: done,
      courseDurationDays: days,
      intervalUnit: unit,
      intervalValue: unit == null ? null : 1,
    );

void main() {
  final now = DateTime(2026, 12, 24, 15, 40);
  final pets = [_pet('Luna'), _pet('Dante', species: 'Cane'), _pet('Kira', memorial: true)];

  Map<String, Object> plan(List<ReminderEntry> reminders) =>
      todayWidgetPlan(reminders: reminders, petsWithMemorial: pets, now: now);
  Map<String, Object> days(Map<String, Object> plan) => plan['days']! as Map<String, Object>;

  test('the first of each day, with only what the widget writes', () {
    final result = plan([
      _reminder('Vaccino', DateTime(2026, 12, 24, 20), pet: 'Dante'),
      _reminder('Antiparassitario', DateTime(2026, 12, 24, 18, 30)),
      _reminder('Visita', DateTime(2026, 12, 25, 10), pet: 'Dante'),
    ]);
    expect(result['until'], '2026-12-31');
    expect(result['courses'], isEmpty);
    expect(days(result).keys, ['2026-12-24', '2026-12-25']);
    expect(days(result)['2026-12-24'], {
      'minute': 18 * 60 + 30,
      'when': '18:30',
      'tomorrow': 'Domani, 18:30',
      'title': 'Antiparassitario',
      'pet': 'Luna',
      'figure': 'cat',
    });
    expect('$result', isNot(anyOf(contains('nota'), contains('id-'), contains('pet-'))));
  });

  test('no animals in Ricordi, nothing already done, nothing beyond the week', () {
    final result = plan([
      _reminder('Ricordo', DateTime(2026, 12, 24, 16), pet: 'Kira'),
      _reminder('Fatto', DateTime(2026, 12, 24, 17), done: true),
      _reminder('Lontano', DateTime(2026, 12, 31, 9)),
      _reminder('Ieri', DateTime(2026, 12, 23, 9)),
    ]);
    expect(days(result), isEmpty);
  });

  test('an all-day one is at nine and says so; a repeating one comes back each time', () {
    final result = plan([
      _reminder('Spazzola', DateTime(2026, 12, 24),
          allDay: true, kind: EventKind.recurring, unit: IntervalUnit.days),
    ]);
    expect(days(result), hasLength(todayWidgetDays));
    final entry = days(result)['2026-12-30']! as Map<String, Object>;
    expect(entry['minute'], 9 * 60);
    expect(entry['when'], 'Tutto il giorno');
  });

  test('a medicine course is never named: its days only send to the app', () {
    final result = plan([
      _reminder('Antibiotico', DateTime(2026, 12, 23, 8), kind: EventKind.course, days: 4),
      _reminder('Visita', DateTime(2026, 12, 25, 10)),
    ]);
    expect(result['courses'], ['2026-12-24', '2026-12-26']);
    expect('$result', isNot(contains('Antibiotico')));
  });

  test('it is the «next» of Home', () {
    for (final reminders in [
      [
        _reminder('Mattina', DateTime(2026, 12, 24, 9)),
        _reminder('Sera', DateTime(2026, 12, 24, 21)),
      ],
      [
        _reminder('Tutto il giorno', DateTime(2026, 12, 24), allDay: true),
        _reminder('Alle otto', DateTime(2026, 12, 24, 8)),
      ],
      [_reminder('Domani', DateTime(2026, 12, 25, 9))],
    ]) {
      final next = HomeToday.from(reminders, pets, now).next!;
      final first = days(plan(reminders)).values.first as Map<String, Object>;
      expect(first['title'], next.title);
    }
  });
}
