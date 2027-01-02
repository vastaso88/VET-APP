import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/home/application/home_today.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/today_widget_plan.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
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

  Map<String, Object> plan(
    List<ReminderEntry> reminders, {
    List<AnsweredOccurrence> answers = const [],
  }) =>
      todayWidgetPlan(
          reminders: reminders,
          petsWithMemorial: pets,
          now: now,
          answers: answers,
          askedFrom: DateTime(2026, 12, 24));
  Map<String, Object> day(Map<String, Object> plan, [String day = '2026-12-24']) =>
      (plan['days']! as Map<String, Object>)[day]! as Map<String, Object>;
  List<Map<String, Object>> rows(Map<String, Object> plan, [String on = '2026-12-24']) =>
      day(plan, on)['rows']! as List<Map<String, Object>>;
  List<String> shown(Map<String, Object> plan, [String on = '2026-12-24']) =>
      [for (final row in rows(plan, on)) '${row['kind']} ${row['title']} (${row['when']})'];

  test('all there is to do today, then what comes next, with only what the widget writes', () {
    final result = plan([
      _reminder('Vaccino', DateTime(2026, 12, 24, 20), pet: 'Dante'),
      _reminder('Antiparassitario', DateTime(2026, 12, 24, 18, 30)),
      _reminder('Visita', DateTime(2026, 12, 25, 10), pet: 'Dante'),
      _reminder('Controllo', DateTime(2027, 1, 7, 10), pet: 'Dante'),
    ]);
    expect(result['until'], '2026-12-31');
    expect(day(result)['line'], 'Oggi: 2 cose da fare');
    expect(day(result)['count'], 2);
    expect(shown(result), [
      'today Antiparassitario (18:30)',
      'today Vaccino (20:00)',
      'next Visita (Domani, 10:00)',
      'next Controllo (gio 7 gen)',
    ]);
    expect(rows(result).first, {
      'kind': 'today',
      'when': '18:30',
      'title': 'Antiparassitario',
      'pet': 'Luna',
      'figure': 'cat',
      'minute': 18 * 60 + 30,
    });
    expect('$result', isNot(anyOf(contains('nota'), contains('id-'), contains('pet-'))));
  });

  test('what is late stays in sight, first, until it is done', () {
    final late = _reminder('Antiparassitario', DateTime(2026, 12, 20, 9), pet: 'Dante');
    final result = plan([late, _reminder('Visita', DateTime(2026, 12, 24, 18))]);
    expect(shown(result), ['late Antiparassitario (In ritardo)', 'today Visita (18:00)']);
    expect(day(result)['count'], 2);
    // With the app closed, what was not done today is late tomorrow.
    expect(shown(result, '2026-12-25'),
        ['late Antiparassitario (In ritardo)', 'late Visita (In ritardo)']);
  });

  test('it never says «niente» while Home lists something, on any of its days', () {
    for (final reminders in [
      [_reminder('Ieri', DateTime(2026, 12, 23, 9))],
      [
        _reminder('Spazzola', DateTime(2026, 12, 22, 9),
            kind: EventKind.recurring, unit: IntervalUnit.days),
      ],
      [_reminder('Ciclo finito', DateTime(2026, 12, 20, 9), kind: EventKind.course, days: 2)],
      [_reminder('Di nessuno', DateTime(2026, 12, 24, 9), pet: 'Altro')],
      <ReminderEntry>[],
    ]) {
      final result = plan(reminders);
      for (var index = 0; index < todayWidgetDays; index++) {
        final at = index == 0 ? now : DateTime(2026, 12, 24 + index);
        final home =
            HomeToday.from(reminders, pets, at, askedFrom: DateTime(2026, 12, 24));
        final on = day(result, '2026-12-${24 + index}');
        expect(on['count'], home.toDoCount);
        expect((on['rows']! as List).length, greaterThanOrEqualTo(home.toDoCount));
        expect(on['line'] == 'Oggi niente in calendario', home.toDoCount == 0);
      }
    }
  });

  test('no animals in Ricordi, nothing already done', () {
    final result = plan([
      _reminder('Ricordo', DateTime(2026, 12, 24, 16), pet: 'Kira'),
      _reminder('Fatto', DateTime(2026, 12, 24, 17), done: true),
    ]);
    expect(rows(result), isEmpty);
    expect(day(result)['line'], 'Oggi: tutto fatto');
    expect(day(result, '2026-12-25')['line'], 'Oggi niente in calendario');
  });

  test('an all-day one is at nine on the arc and says so; a repeating one comes back', () {
    final result = plan([
      _reminder('Spazzola', DateTime(2026, 12, 24),
          allDay: true, kind: EventKind.recurring, unit: IntervalUnit.days),
    ]);
    expect(rows(result).single, containsPair('minute', 9 * 60));
    expect(shown(result), ['today Spazzola (In giornata)']);
    expect(shown(result, '2026-12-30'), contains('today Spazzola (In giornata)'));
  });

  test('a medicine course counts, and is never named', () {
    final course =
        _reminder('Antibiotico', DateTime(2026, 12, 23, 8), kind: EventKind.course, days: 4);
    final result = plan([course]);
    expect(day(result)['count'], 1);
    expect(rows(result).single['title'], 'Terapia');
    expect('$result', isNot(contains('Antibiotico')));
    // Given today: only the coming days still have it.
    final given = plan([course], answers: [
      AnsweredOccurrence(reminderId: course.id, dueAt: course.dueAt, at: now, done: true),
    ]);
    expect(day(given)['count'], 0);
    expect(day(given)['line'], 'Oggi: tutto fatto');
    expect(day(given, '2026-12-25')['count'], 1);
  });
}
