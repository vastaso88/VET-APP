import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// A completed reminder leaves the active list: from then on it lives only in
/// the Storico (reminder_completion_test.dart covers the Storico entry).
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a reminder marked done disappears from the calendar', (tester) async {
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

    await tester.runAsync(() => repository.saveReminder(reminder.copyWith(isDone: true)));
    await tester.pumpAndSettle();
    expect(find.text('Controllo antiregressione'), findsNothing);
  });
}
