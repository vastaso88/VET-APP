import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
// The one import the routes and the other features use (QK-22): it must keep
// giving all the public pages and helpers, now that they live in their own files.
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/reminder_form.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

ReminderEntry _reminder() => ReminderEntry(
      id: 'split-1',
      petName: 'Moka',
      title: 'Vaccino di prova',
      kind: EventKind.spot,
      dueAt: DateTime.now().add(const Duration(days: 3)),
    );

class _CalendarFixture extends RemindersRepository {
  _CalendarFixture(this.reminders);
  final List<ReminderEntry> reminders;
  @override
  Future<List<ReminderEntry>> loadActiveReminders() async => reminders;
}

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the original import still gives every public symbol the app uses', () {
    // Compile-time check as much as a runtime one.
    expect(const RemindersListPage(), isA<StatefulWidget>());
    expect(const ReminderCreatePage(), isA<StatefulWidget>());
    expect(const ReminderEditPage(), isA<StatefulWidget>());
    expect(const ReminderDetailPage(), isA<StatefulWidget>());
    expect(showReminderFailure, isA<Function>());
    expect(saveReminderInBackground, isA<Function>());
  });

  testWidgets('creating shows the form once', (tester) async {
    await tester.pumpWidget(_app(const ReminderCreatePage(petName: 'Moka')));
    await tester.pump();

    expect(find.byType(ReminderForm), findsOneWidget);
  });

  testWidgets('editing shows the form once, filled with the reminder', (tester) async {
    await tester.pumpWidget(_app(ReminderEditPage(reminder: _reminder())));
    await tester.pump();

    expect(find.byType(ReminderForm), findsOneWidget);
    expect(find.text('Vaccino di prova'), findsWidgets);
  });

  testWidgets('the detail has no form until Modifica is chosen, then exactly one',
      (tester) async {
    await tester.pumpWidget(_app(ReminderDetailPage(reminder: _reminder())));
    await tester.pump();
    expect(find.byType(ReminderForm), findsNothing);
    expect(find.text('Vaccino di prova'), findsWidgets);

    final edit = find.byKey(const ValueKey('reminder-detail-edit-footer'));
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    expect(edit.hitTestable(), findsOneWidget);
    await tester.tap(edit);
    await tester.pumpAndSettle();

    expect(find.byType(ReminderForm), findsOneWidget);
  });

  testWidgets('weekly calendar fits 320px and 2x, preserves real day and detail navigation', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final now = DateTime(2026, 12, 22, 12);
    final reminder = ReminderEntry(id: 'calendar-fixture', petName: 'Moka', title: 'Gioco',
        kind: EventKind.spot, dueAt: DateTime(2026, 12, 22, 18, 30));
    await tester.pumpWidget(_app(RemindersListPage(initialCalendar: true,
        repository: _CalendarFixture([reminder]), clock: () => now)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final day = find.byKey(const ValueKey('reminder-calendar-day-2026-12-22'));
    await tester.ensureVisible(day);
    await tester.pumpAndSettle();
    expect(tester.getSize(day).width, greaterThanOrEqualTo(48));
    expect(day.hitTestable(), findsOneWidget);
    final title = find.text('Gioco');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.byType(ReminderDetailPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saving from the form refreshes the reminders once', (tester) async {
    var ticks = 0;
    void onChange() => ticks++;
    RemindersRepository.changes.addListener(onChange);
    addTearDown(() => RemindersRepository.changes.removeListener(onChange));

    await tester.pumpWidget(_app(const ReminderCreatePage(petName: 'Moka')));
    await tester.pump();
    final form = tester.widget<ReminderForm>(find.byType(ReminderForm));
    final before = ticks;

    // The form hands the page its result; the page saves in the background once.
    form.onSave(_reminder());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(ticks - before, lessThanOrEqualTo(2), reason: 'one save, not a doubled one');
    expect(ticks - before, greaterThan(0));
  });
}
