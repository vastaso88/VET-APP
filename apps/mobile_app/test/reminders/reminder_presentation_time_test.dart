import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/clock_time.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_presentation.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';

void main() {
  final now = DateTime(2026, 10, 7, 10);

  ReminderEntry spot(DateTime at) =>
      ReminderEntry(id: 'r', petName: 'Moka', title: 'Visita', kind: EventKind.spot, dueAt: at);

  test('a reminder with a time shows it next to the day', () {
    final label = ReminderPresentation.of(spot(DateTime(2026, 10, 8, 15, 30)), now: now).dateLabel;
    expect(label, contains(' · 15:30'));
  });

  test('a date-only reminder shows no time', () {
    final label = ReminderPresentation.of(spot(DateTime(2026, 10, 8)), now: now).dateLabel;
    expect(label, isNot(contains(':')));
  });

  test('away from today the date is there too, «domani» is enough by itself', () {
    final today = DateTime.now();
    DateTime away(int days) => DateTime(today.year, today.month, today.day + days);
    String label(int days) =>
        ReminderPresentation.of(spot(away(days))).dateLabel.replaceAll('\u00a0', ' ');
    expect(label(1), 'domani');
    expect(label(65), '${formatAppShortDay(away(65))} · tra 65 giorni');
    expect(label(-4), '${formatAppShortDay(away(-4))} · 4 giorni fa');
    expect(label(340), contains('${away(340).year}'));
    // Under its own day of the calendar the date is already in the heading.
    expect(ReminderPresentation.of(spot(away(65)), forDay: away(65)).dateLabel, 'tra 65 giorni');
  });

  test('a course lists its dose times', () {
    final course = ReminderEntry(
      id: 'c',
      petName: 'Moka',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(2026, 10, 8),
      courseDurationDays: 90,
      doseTimes: const ['08:00', '20:00'],
    );
    expect(ReminderPresentation.of(course, now: now).kindLabel,
        'Ciclo · 90 giorni · 08:00, 20:00');
  });

  test('a course past its last day is completed only when it was marked done', () {
    final today = DateTime.now();
    final course = ReminderEntry(
      id: 'c',
      petName: 'Moka',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(today.year, today.month, today.day - 7),
      courseDurationDays: 7,
    );
    expect(ReminderPresentation.of(course).dateLabel, 'Ultimo giorno: ieri');
    expect(ReminderPresentation.of(course.copyWith(isDone: true)).dateLabel, 'Completato');
  });

  test('a one-off reminder has no type label in a list ("Evento" on every row)', () {
    final presentation = ReminderPresentation.of(spot(DateTime(2026, 10, 8)), now: now);
    expect(presentation.kindLabel, 'Evento', reason: 'still there for the detail page');
    expect(presentation.listKindLabel, isNull);
  });

  test('a course keeps its type label in a list', () {
    final course = ReminderEntry(
      id: 'c',
      petName: 'Moka',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(2026, 10, 8),
      courseDurationDays: 7,
    );
    expect(ReminderPresentation.of(course, now: now).listKindLabel, isNotNull);
  });

  test('clock times round-trip and reject nonsense', () {
    expect(formatClockTime(8, 5), '08:05');
    expect(parseClockTime('20:00'), (hour: 20, minute: 0));
    expect(parseClockTime('24:00'), isNull);
    expect(parseClockTime('8'), isNull);
  });
}
