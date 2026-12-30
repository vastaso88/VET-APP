import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_form.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';
import 'package:vet_app_mobile/shared/widgets/typed_date_field.dart';

/// Collaudo giro 1 (TITOLO): a new reminder needs a title (not only spaces) and
/// cannot start in the past; one being edited can keep its (past) date.

Widget _app(ReminderForm form) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(body: SingleChildScrollView(child: form)),
    );

Finder get _titleField => find.byType(TextFormField).first;
Finder get _dateField => find.descendant(
      of: find.byType(TypedDateField),
      matching: find.byType(TextFormField),
    );

Future<void> _save(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Salva');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

DateTime _daysFromToday(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days);
}

void main() {
  late List<ReminderEntry> saved;

  Future<void> pumpNew(WidgetTester tester) async {
    saved = [];
    await tester.binding.setSurfaceSize(const Size(420, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(ReminderForm(petName: 'Moka', initial: null, onSave: saved.add, onCancel: () {})),
    );
    await tester.pump();
  }

  testWidgets('a title of only spaces is refused', (tester) async {
    await pumpNew(tester);

    await tester.enterText(_titleField, '    ');
    await _save(tester);

    expect(saved, isEmpty);
    expect(find.text('Inserisci un titolo.'), findsOneWidget);
  });

  testWidgets('a date in the past is refused when creating', (tester) async {
    await pumpNew(tester);

    await tester.enterText(_titleField, 'Vaccino');
    await tester.enterText(_dateField, formatDateForInput(_daysFromToday(-30)));
    await _save(tester);

    expect(saved, isEmpty);
    expect(find.text('Questa data è già passata: scegli oggi o un giorno futuro.'), findsOneWidget);
  });

  group('recurring', () {
    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pump();
    }

    Future<void> pumpRecurring(WidgetTester tester) async {
      await pumpNew(tester);
      await tester.enterText(_titleField, 'Antiparassitario');
      await tapText(tester, 'Ricorrente');
    }

    testWidgets('a last date before the next one is refused; the same day is not',
        (tester) async {
      await pumpRecurring(tester);
      await tapText(tester, 'Fino a una data');
      await tester.enterText(_dateField.first, formatDateForInput(_daysFromToday(10)));
      await tester.enterText(_dateField.last, formatDateForInput(_daysFromToday(9)));
      await _save(tester);
      expect(saved, isEmpty);
      expect(find.text('Non può essere prima della prossima scadenza.'), findsOneWidget);

      await tester.enterText(_dateField.last, formatDateForInput(_daysFromToday(10)));
      await _save(tester);
      expect(saved.single.recurrenceEndDate, _daysFromToday(10));
    });

    testWidgets('the calendar of the last date opens from the next one on', (tester) async {
      await pumpRecurring(tester);
      await tapText(tester, 'Fino a una data');
      await tester.enterText(_dateField.first, formatDateForInput(_daysFromToday(10)));
      await tester.enterText(_dateField.last, formatDateForInput(_daysFromToday(-3)));
      await tester.tap(find.byIcon(Icons.calendar_today_outlined).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final picker = tester.widget<CalendarDatePicker>(find.byType(CalendarDatePicker));
      expect(picker.firstDate, _daysFromToday(10));
    });

    testWidgets('an interval of 0, or none, is refused instead of saving 30 days',
        (tester) async {
      await pumpRecurring(tester);
      await tapText(tester, 'Personalizzato');
      final number = find.byKey(const ValueKey('reminder-interval'));
      for (final wrong in ['0', '', '1000']) {
        await tester.enterText(number, wrong);
        await _save(tester);
        expect(saved, isEmpty, reason: wrong);
        expect(find.text('Scrivi un numero da 1 a 999.'), findsOneWidget, reason: wrong);
      }
      await tester.enterText(number, '45');
      await _save(tester);
      expect(saved.single.intervalValue, 45);
    });

    testWidgets('«Personalizzato» starts from the choice made before: what is read is saved',
        (tester) async {
      await pumpRecurring(tester);
      await tapText(tester, '7 gg');
      await tapText(tester, 'Personalizzato');
      expect(find.widgetWithText(TextFormField, '7'), findsOneWidget);
      await _save(tester);
      expect(saved.single.intervalValue, 7);
    });

    testWidgets('a number of times of 0 is refused', (tester) async {
      await pumpRecurring(tester);
      await tapText(tester, 'Per N volte');
      await tester.enterText(find.byKey(const ValueKey('reminder-times')), '0');
      await _save(tester);
      expect(saved, isEmpty);
      expect(find.text('Scrivi un numero da 1 a 999.'), findsOneWidget);
    });
  });

  testWidgets('no two fields of a course have the same name', (tester) async {
    await pumpNew(tester);
    await tester.tap(find.text('Ciclo'));
    await tester.pump();
    await tester.tap(find.text('Terapia'));
    await tester.pump();
    expect(find.text('Tipo'), findsOneWidget);
    expect(find.text('Nello specifico'), findsOneWidget);
  });

  testWidgets('a future date is saved, with the title cleaned of the spaces around it',
      (tester) async {
    await pumpNew(tester);

    await tester.enterText(_titleField, '  Vaccino  ');
    await tester.enterText(_dateField, formatDateForInput(_daysFromToday(3)));
    await _save(tester);

    expect(saved, hasLength(1));
    expect(saved.single.title, 'Vaccino');
  });

  testWidgets('today at an hour already gone is refused, today without a time is not',
      (tester) async {
    final now = DateTime.now();
    if (now.hour == 0 && now.minute < 5) return; // no hour of today has gone yet
    await pumpNew(tester);

    await tester.enterText(_titleField, 'Controllo');
    // The clock opens at 09:00 for another day, whatever the hour is now...
    await tester.enterText(_dateField, formatDateForInput(_daysFromToday(3)));
    await tester.tap(find.byKey(const ValueKey('reminder-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(fields.first, '0');
    await tester.enterText(fields.last, '01');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('00:01'), findsOneWidget);
    // ...then the day becomes today, where 00:01 has gone.
    await tester.enterText(_dateField, formatDateForInput(_daysFromToday(0)));
    await _save(tester);
    expect(saved, isEmpty);
    expect(find.text('Quest\'ora è già passata: scegli un orario più tardi.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reminder-all-day')));
    await tester.pump();
    await _save(tester);
    expect(saved.single.isAllDay, isTrue);
    expect(saved.single.dueAt, _daysFromToday(0));
  });

  testWidgets('a new reminder is all day until a time is added, and the time can be removed',
      (tester) async {
    await pumpNew(tester);
    await tester.binding.setSurfaceSize(const Size(800, 2200)); // room for the clock
    await tester.pump();
    expect(find.text('Tutto il giorno'), findsOneWidget);
    expect(find.text('Aggiungi ora'), findsOneWidget);
    expect(find.text('09:00'), findsNothing);

    await tester.enterText(_titleField, 'Toelettatura');
    await _save(tester);
    expect(saved.last.allDay, isTrue);
    expect(saved.last.dueAt, _daysFromToday(1));

    await tester.tap(find.byKey(const ValueKey('reminder-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK')); // the proposed 09:00
    await tester.pumpAndSettle();
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('Aggiungi ora'), findsNothing);
    await _save(tester);
    expect(saved.last.allDay, isFalse);
    expect(saved.last.dueAt, _daysFromToday(1).add(const Duration(hours: 9)));

    await tester.tap(find.byKey(const ValueKey('reminder-all-day')));
    await tester.pump();
    expect(find.text('09:00'), findsNothing);
    await _save(tester);
    expect(saved.last.allDay, isTrue);
    expect(saved.last.dueAt, _daysFromToday(1));
  });

  testWidgets('editing: a saved time stays, an all-day one shows no time', (tester) async {
    for (final (hour, shown) in [(15, '15:00'), (0, 'Aggiungi ora')]) {
      saved = [];
      await tester.binding.setSurfaceSize(const Size(420, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final day = _daysFromToday(5);
      final entry = ReminderEntry(
        id: 'edit-$hour',
        petName: 'Moka',
        title: 'Visita',
        kind: EventKind.spot,
        dueAt: DateTime(day.year, day.month, day.day, hour), // saved before the field existed
      );
      await tester.pumpWidget(_app(ReminderForm(
          key: ValueKey(hour),
          petName: 'Moka',
          initial: entry,
          onSave: saved.add,
          onCancel: () {})));
      await tester.pump();
      expect(find.text(shown), findsOneWidget);
      expect(find.text('00:00'), findsNothing);
      expect(find.text('09:00'), findsNothing);
      await _save(tester);
      expect(saved.single.dueAt, entry.dueAt);
      expect(saved.single.allDay, hour == 0);
    }
  });

  testWidgets('editing keeps a reminder whose date has already passed', (tester) async {
    saved = [];
    await tester.binding.setSurfaceSize(const Size(420, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final overdue = ReminderEntry(
      id: 'old-1',
      petName: 'Moka',
      title: 'Richiamo scaduto',
      kind: EventKind.spot,
      dueAt: _daysFromToday(-10).add(const Duration(hours: 9)),
    );

    await tester.pumpWidget(
      _app(ReminderForm(petName: 'Moka', initial: overdue, onSave: saved.add, onCancel: () {})),
    );
    await tester.pump();
    await tester.enterText(_titleField, 'Richiamo scaduto (modificato)');
    await _save(tester);

    expect(saved, hasLength(1));
    expect(saved.single.title, 'Richiamo scaduto (modificato)');
  });
}
