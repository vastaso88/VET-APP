import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/dog_walks/domain/badges.dart';
import 'package:vet_app_mobile/features/dog_walks/domain/walk_session.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/data/layout_settings_store.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/date/calendar_days.dart';

// The clocks change on 29/03/2026 (23-hour day) and 25/10/2026 (25-hour day).
// These tests hold in any time zone: with no summer time they simply pass.
void _expectConsecutiveDays(List<DateTime> days) {
  for (var i = 1; i < days.length; i++) {
    expect(days[i].hour, 0, reason: 'day $i is at midnight');
    expect(
      DateTime.utc(days[i].year, days[i].month, days[i].day)
          .difference(DateTime.utc(days[i - 1].year, days[i - 1].month, days[i - 1].day))
          .inDays,
      1,
      reason: '${days[i - 1]} -> ${days[i]}',
    );
  }
}

void main() {
  group('the month page', () {
    for (final (month, start, first, last) in [
      (DateTime(2026, 10, 21), WeekStartDay.monday, DateTime(2026, 9, 28), DateTime(2026, 11, 1)),
      (DateTime(2026, 10, 21), WeekStartDay.sunday, DateTime(2026, 9, 27), DateTime(2026, 10, 31)),
      (DateTime(2026, 3, 25), WeekStartDay.monday, DateTime(2026, 2, 23), DateTime(2026, 4, 5)),
      (DateTime(2026, 3, 30), WeekStartDay.sunday, DateTime(2026, 3), DateTime(2026, 4, 4)),
    ]) {
      testWidgets('of $month, ${start.name} first: no date is repeated or skipped', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await LayoutSettingsStore.instance.update(LayoutSettings(weekStartDay: start));
        addTearDown(() => LayoutSettingsStore.instance.update(const LayoutSettings()));
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(420, 2400);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          locale: const Locale('it'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: RemindersCalendarPage(initialDay: month),
        ));
        await tester.pumpAndSettle();
        final days = [
          for (final cell in tester.widgetList<MonthDayCell>(find.byType(MonthDayCell))) cell.day,
        ];
        expect(days.first, first);
        expect(days.last, last);
        _expectConsecutiveDays(days);
      });
    }
  });

  group('calendarDaysBetween', () {
    test('is 1 for two consecutive midnights across both clock changes', () {
      expect(calendarDaysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 29)), 1);
      expect(calendarDaysBetween(DateTime(2026, 3, 29), DateTime(2026, 3, 30)), 1);
      expect(calendarDaysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 25)), 1);
      expect(calendarDaysBetween(DateTime(2026, 10, 25), DateTime(2026, 10, 26)), 1);
      expect(calendarDaysBetween(DateTime(2026, 10, 26), DateTime(2026, 10, 25)), -1);
    });
  });

  group('walk streak', () {
    List<WalkSession> walksOn(List<DateTime> days) => [
          for (final day in days)
            WalkSession(
              id: 'w-${day.toIso8601String()}',
              ownerId: 'u',
              petId: 'p',
              status: WalkStatus.completed,
              startedAt: DateTime(day.year, day.month, day.day, 10),
            ),
        ];

    test('seven days across 29/03 still count as consecutive', () {
      final days = [for (var i = 0; i < 7; i++) addCalendarDays(DateTime(2026, 3, 26), i)];
      expect(evaluateBadges(walksOn(days)), contains('streak_7days_pet_p'));
    });

    test('seven days across 25/10 still count as consecutive', () {
      final days = [for (var i = 0; i < 7; i++) addCalendarDays(DateTime(2026, 10, 22), i)];
      expect(evaluateBadges(walksOn(days)), contains('streak_7days_pet_p'));
    });
  });
}
