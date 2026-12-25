import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/kind_sign.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// A completed reminder leaves what is to be done, and stays in the calendar on its day
/// with a tick (owner, 25 Dec).
/// (reminder_completion_test.dart covers the Storico entry.)
final _toMark = find.byWidgetPredicate(
    (widget) => widget is IconButton && widget.tooltip == 'Segna come fatto');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a reminder marked done stays in the calendar, ticked', (tester) async {
    final repository = RemindersRepository();
    final reminder = ReminderEntry(
      id: 'antiregressione-1',
      petName: 'Moka',
      title: 'Controllo antiregressione',
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 2)),
    );
    await tester.runAsync(() => repository.saveReminder(reminder));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: RemindersCalendarPage(initialDay: reminder.dueAt),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Controllo antiregressione'), findsOneWidget);
    expect(find.byType(DoneTick), findsNothing);
    // The sample ones of that day are to be done too.
    final toMark = _toMark.evaluate().length;

    await tester.runAsync(() => repository.saveReminder(reminder.copyWith(isDone: true)));
    await tester.pumpAndSettle();
    expect(find.text('Controllo antiregressione'), findsOneWidget);
    expect(find.byType(DoneTick), findsOneWidget);
    // Nothing is asked of it any more.
    expect(_toMark, findsNWidgets(toMark - 1));
  });

  testWidgets('a day done of a repeating one opens the reminder as it is now', (tester) async {
    final now = DateTime.now();
    final done = DateTime(now.year, now.month, now.day - 7, 9);
    final next = ReminderEntry(
      id: 'antiregressione-2',
      petName: 'Moka',
      title: 'Vitamine antiregressione',
      kind: EventKind.recurring,
      dueAt: DateTime(now.year, now.month, now.day + 7, 9),
      intervalUnit: IntervalUnit.days,
      intervalValue: 14,
    );
    await tester.runAsync(() async {
      await RemindersRepository().saveReminder(next);
      await ReminderAnswersStore.instance.add(
          AnsweredOccurrence(reminderId: next.id, dueAt: done, at: done, done: true));
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: RemindersCalendarPage(initialDay: done),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(next.title));
    await tester.tap(find.text(next.title));
    await tester.pumpAndSettle();
    final opened = tester.widget<ReminderDetailPage>(find.byType(ReminderDetailPage)).reminder!;
    expect((opened.isDone, opened.dueAt), (false, next.dueAt));
  });
}
