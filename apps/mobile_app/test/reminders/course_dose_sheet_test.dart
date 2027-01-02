import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/router/app_router.dart';
import 'package:vet_app_mobile/features/reminders/application/course_dose_service.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/course_doses.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/course_dose_parts.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  late DateTime now;
  final course = ReminderEntry(
    id: 'sheet',
    petName: 'Moka',
    title: 'Antibiotico',
    kind: EventKind.course,
    dueAt: DateTime(2027, 1, 2),
    courseDurationDays: 3,
    doseTimes: const ['08:00', '20:00'],
    category: ReminderCategory.other,
  );
  List<CourseDose> doses() => CourseDoseService(now: () => now).dosesOf(course).today;
  final sheet = find.byKey(const ValueKey('dose-sheet'));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ReminderAnswersStore.instance.debugReset();
    await ReminderAnswersStore.instance.ensureLoaded();
    ReminderAnswersStore.instance.debugAskedFrom = null;
    await RemindersRepository().saveReminder(course);
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: AppRouter.scaffoldMessengerKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(
        body: ListenableBuilder(
          listenable: ReminderAnswersStore.instance,
          builder: (context, _) => Column(
            children: [
              for (final dose in doses()) ...[
                DoseMarkButton(
                    dose: dose,
                    now: now,
                    onTap: () => tapDose(context, dose, now: () => now)),
                Text(doseLine(context.l10n, dose, now)),
              ],
            ],
          ),
        ),
      ),
    ));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder mark(String time) => find.byKey(ValueKey('dose-mark-sheet-20270102-$time'));

  testWidgets('the dose of 20:00 cannot be given at 12:41, only moved', (tester) async {
    now = DateTime(2027, 1, 2, 12, 41);
    await show(tester);
    expect(find.text('08:00 · Da segnare'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);

    await tap(tester, mark('2000'));
    expect(sheet, findsOneWidget);
    for (final text in ['Sì, fatta', 'Non fatta', 'Non ricordo']) {
      expect(find.text(text), findsNothing);
    }
    expect(find.byType(FilledButton), findsNothing);
    expect(ReminderAnswersStore.instance.answers, isEmpty);
  });

  testWidgets('near its time one tap does it; «Annulla» takes it back; a second tap opens it',
      (tester) async {
    now = DateTime(2027, 1, 2, 8, 5);
    await show(tester);
    await tap(tester, mark('0800'));
    expect(sheet, findsNothing);
    expect(find.text('08:00 · Fatta alle 08:05'), findsOneWidget);
    expect(find.text('Antibiotico, 08:00 · Fatta alle 08:05'), findsOneWidget);

    await tap(tester, find.text('Annulla'));
    expect(find.text('08:00 · Da segnare'), findsOneWidget);

    await tap(tester, mark('0800'));
    await tap(tester, mark('0800'));
    expect(sheet, findsOneWidget);
    expect(doses().map((dose) => dose.state), [DoseState.given, DoseState.ahead]);
  });

  testWidgets('hours later it asks when it was given', (tester) async {
    now = DateTime(2027, 1, 2, 12, 41);
    await show(tester);
    await tap(tester, mark('0800'));
    expect(find.byType(FilledButton), findsNWidgets(2));
    await tap(tester, find.byType(FilledButton).first);
    expect(doses().first.givenAt, DateTime(2027, 1, 2, 8));
    expect(find.text('08:00 · Fatta alle 08:00'), findsOneWidget);
  });

  testWidgets('26 minutes late it asks when: its own hour, now or another one', (tester) async {
    now = DateTime(2027, 1, 2, 8, 26);
    await show(tester);
    await tap(tester, mark('0800'));
    expect(find.text("Quando l'hai fatta?"), findsOneWidget);
    expect(find.text('Altra ora'), findsOneWidget);
    expect(find.text('Adesso, alle 08:26'), findsOneWidget);
    await tap(tester, find.text('Alle 08:00'));
    expect(find.text('08:00 · Fatta alle 08:00'), findsOneWidget);
  });

  testWidgets('opened near its time, as from its notice, another hour can be chosen too',
      (tester) async {
    now = DateTime(2027, 1, 2, 19, 30);
    await show(tester);
    unawaited(showDoseSheet(tester.element(mark('2000')), doses().last, now: () => now));
    await tester.pumpAndSettle();
    expect(find.text('Alle 20:00'), findsNothing);
    expect(find.text('Adesso, alle 19:30'), findsOneWidget);
    expect(find.text('Altra ora'), findsOneWidget);
    expect(find.text('Non fatta'), findsOneWidget);
  });

  testWidgets('«Non fatta», then to be marked again from its sheet', (tester) async {
    now = DateTime(2027, 1, 2, 12);
    await show(tester);
    await tap(tester, mark('0800'));
    await tap(tester, find.text('Non fatta'));
    expect(find.text('08:00 · Non fatta'), findsOneWidget);
    await tap(tester, mark('0800'));
    await tap(tester, find.text('Segna da fare'));
    expect(find.text('08:00 · Da segnare'), findsOneWidget);
  });
}
