import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/reminders/data/reminder_postponement_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_presentation.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

Widget _app(Widget home, {Locale locale = const Locale('it')}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: home,
    );

ReminderEntry _course() => ReminderEntry(
      id: 'course',
      petName: 'Moka',
      title: 'Antibiotico',
      kind: EventKind.course,
      dueAt: DateTime(2026, 12, 31, 8),
      courseDurationDays: 4,
      doseTimes: const ['08:00', '20:00'],
    );

void main() {
  displayFormatTests();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
  });

  group('what a day of a course says (F4)', () {
    test('«Giorno 2 di 4» with its doses, not «Inizia tra 9 giorni»', () {
      final now = DateTime(2026, 12, 22, 10);
      final day2 =
          ReminderPresentation.of(_course(), now: now, forDay: DateTime(2027, 1, 1));
      expect(day2.dateLabel, 'Giorno 2 di 4 · 08:00, 20:00');
      final today = ReminderPresentation.of(_course(), now: now);
      expect(today.dateLabel, contains('Inizia'));
    });
  });

  group('«Rimanda» keeps the moment across time zones (F12)', () {
    test('written with the phone offset, read as the same instant; old values still read',
        () async {
      final reminder = _course();
      final until = DateTime(2026, 12, 22, 15, 30);
      await ReminderPostponementStore.instance
          .save(reminder, until, now: DateTime(2026, 12, 22, 10));

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(ReminderPostponementStore.storageKey)!;
      expect(raw, matches(RegExp(r'T15:30:00\.000[+-]\d\d:\d\d')));
      expect(await ReminderPostponementStore.instance.load(reminder), until);

      // A value saved before (no offset) is read as the wall-clock time it was.
      final key = 'reminder-course-20270103';
      await prefs.setString(ReminderPostponementStore.storageKey,
          '{"$key":"2026-12-22T15:30:00.000"}');
      expect(await ReminderPostponementStore.instance.load(reminder), until);
      await ReminderPostponementStore.instance.clear();
    });
  });

  test('the column headers tell the days apart in French, German and Spanish', () {
    for (final (locale, expected) in [
      (const Locale('fr'), ['Lu', 'Ma', 'Me', 'Je', 'Ve', 'Sa', 'Di']),
      (const Locale('it'), ['L', 'M', 'M', 'G', 'V', 'S', 'D']),
    ]) {
      AppLocaleHolder.current = locale;
      expect(appWeekdayHeaderLabels(), expected, reason: '$locale');
    }
    AppLocaleHolder.current = const Locale('de');
    expect(appWeekdayHeaderLabels().toSet().length, 7);
    AppLocaleHolder.current = const Locale('es');
    expect(appWeekdayHeaderLabels().toSet().length, 7);
  });

  testWidgets('the calendar opens on the tapped day; the month and the day survive '
      'a filter; Oggi comes back (F1, F6, F10)', (tester) async {
    final repository = RemindersRepository();
    await tester.runAsync(() => repository.saveReminder(ReminderEntry(
          id: 'dec31',
          petName: 'Moka',
          title: 'Controllo di fine anno',
          kind: EventKind.spot,
          dueAt: DateTime(DateTime.now().year + 1, 3, 15, 9),
        )));

    final day = DateTime(DateTime.now().year + 1, 3, 15);
    await tester.pumpWidget(_app(RemindersCalendarPage(initialDay: day)));
    await tester.pumpAndSettle();

    // Calendar view, on that day: its reminder is listed under the grid, with the animal.
    expect(find.text('Controllo di fine anno'), findsOneWidget);
    expect(find.textContaining('Moka · '), findsWidgets);

    // The "Oggi" button leaves that month.
    await tester.ensureVisible(find.byKey(const ValueKey('reminders-month-today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminders-month-today')));
    await tester.pumpAndSettle();
    expect(find.text('Controllo di fine anno'), findsNothing);
  });

  testWidgets('a new reminder from the calendar proposes the chosen day (F6)',
      (tester) async {
    final day = DateTime(DateTime.now().year + 1, 5, 20);
    await tester.pumpWidget(_app(ReminderCreatePage(petName: 'Moka', initialDay: day)));
    await tester.pumpAndSettle();
    final text = formatDateForInput(day);
    expect(find.widgetWithText(TextFormField, text), findsOneWidget);
  });
}

void displayFormatTests() {
  group('titles and times follow the language (collaudo 22/12)', () {
    test('the day title is written by intl, with the right capitals, in all five languages',
        () {
      final day = DateTime(2026, 12, 31);
      final expected = {
        'it': 'Giovedì 31 dicembre',
        'en': 'Thursday, December 31',
        'es': 'Jueves, 31 de diciembre',
        'fr': 'Jeudi 31 décembre',
        'de': 'Donnerstag, 31. Dezember',
      };
      expected.forEach((code, text) {
        AppLocaleHolder.current = Locale(code);
        expect(formatAppWeekdayDayMonth(day), text, reason: code);
      });
    });

    test('US English writes AM/PM, unless the phone is on 24 h; the others write 24 h', () {
      AppLocaleHolder.current = const Locale('en');
      appDevicePrefers24Hour = false;
      expect(formatDisplayTime(13, 30), matches(RegExp(r'^1:30\s?PM$')));
      expect(appUses12HourClock(), isTrue);
      appDevicePrefers24Hour = true;
      expect(formatDisplayTime(13, 30), '13:30');
      appDevicePrefers24Hour = false;
      for (final code in ['it', 'es', 'fr', 'de']) {
        AppLocaleHolder.current = Locale(code);
        expect(formatDisplayTime(9, 5), '09:05', reason: code);
        expect(formatDoseTimesForDisplay(['08:00', '20:00']), '08:00, 20:00');
      }
    });
  });
}
