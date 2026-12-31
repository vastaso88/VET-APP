import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_form.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_page_parts.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/formatters/date_input_formatter.dart';

/// All day rings at 09:00: a reminder made for today after that must not be left
/// without its notice in silence.
void main() {
  final day = DateTime(2027, 5, 10);

  Future<void> pump(WidgetTester tester, int hour, {DateTime? on}) async {
    await tester.binding.setSurfaceSize(const Size(420, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: ReminderForm(
            petName: 'Moka',
            initial: null,
            initialDay: on ?? day,
            clock: () => DateTime(2027, 5, 10, hour, 20),
            onSave: (ReminderEntry _) {},
            onCancel: () {},
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  bool allDay(WidgetTester tester) => tester
      .widget<ReminderKindChip>(find.byKey(const ValueKey('reminder-all-day')))
      .selected;

  testWidgets('today in the afternoon: the next full hour is proposed', (tester) async {
    await pump(tester, 15);
    expect(allDay(tester), isFalse);
    expect(find.text('16:00'), findsOneWidget);
  });

  testWidgets('today before nine, or another day: all day', (tester) async {
    await pump(tester, 7);
    expect(allDay(tester), isTrue);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, 15, on: DateTime(2027, 5, 11));
    expect(allDay(tester), isTrue);
  });

  testWidgets('the proposal follows the day, until the owner chooses', (tester) async {
    await pump(tester, 15, on: DateTime(2027, 5, 11));
    final date = find.widgetWithText(TextFormField, formatDateForInput(DateTime(2027, 5, 11)));
    await tester.enterText(date, formatDateForInput(day));
    await tester.pump();
    expect(allDay(tester), isFalse);

    await tester.tap(find.byKey(const ValueKey('reminder-all-day')));
    await tester.pump();
    expect(allDay(tester), isTrue);
    await tester.enterText(
        find.widgetWithText(TextFormField, formatDateForInput(day)), formatDateForInput(day));
    await tester.pump();
    expect(allDay(tester), isTrue);
  });
}
