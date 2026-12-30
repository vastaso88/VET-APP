import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// The owner's request: the month with its arrows, and the letters of the days, can be read
/// as soon as the calendar opens and after a day has scrolled it to its activities.
void main() {
  setUpAll(loadBundledAppFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
  });

  final year = DateTime.now().year + 1;

  for (final (width, height, scale) in const [
    (411.0, 890.0, 1.0),
    (390.0, 844.0, 1.0),
    (320.0, 693.0, 1.3),
    (320.0, 568.0, 1.0),
  ]) {
    for (final count in const [0, 3, 14]) {
      testWidgets('$width x $height, text $scale, $count activities', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, height);
        addTearDown(tester.view.reset);
        await tester.runAsync(() async {
          for (var i = 0; i < count; i++) {
            await RemindersRepository().saveReminder(ReminderEntry(
              id: 'fine-$i',
              petName: 'Moka',
              title: 'Impegno $i',
              kind: EventKind.spot,
              dueAt: DateTime(year, 3, 30, 9, i),
            ));
          }
        });
        await tester.pumpWidget(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('it'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          // The last week of a month: the farthest scroll there is.
          home: RemindersCalendarPage(initialDay: DateTime(year, 3, 30)),
        ));
        await tester.pumpAndSettle();

        void inSight() {
          final month = find.text('Marzo $year');
          final letters = find.byKey(const ValueKey('reminders-weekdays'));
          expect(month.hitTestable(), findsOneWidget);
          expect(find.byIcon(Icons.chevron_left_rounded).hitTestable(), findsOneWidget);
          expect(find.byIcon(Icons.chevron_right_rounded).hitTestable(), findsOneWidget);
          expect(letters.hitTestable(), findsOneWidget);
          final scroll = tester.getRect(find.byType(CustomScrollView));
          expect(tester.getRect(letters).top, greaterThanOrEqualTo(scroll.top));
          expect(tester.getRect(month).top, greaterThanOrEqualTo(scroll.top));
          // Right over the letters, on the same sheet (owner, 25/12).
          expect(tester.getRect(letters).top - tester.getRect(month).bottom, lessThan(24));
          // The chosen day is under the letters, not behind them.
          final day = tester.getRect(find.text('30').last);
          expect(day.top, greaterThanOrEqualTo(tester.getRect(letters).bottom - 1));
          expect(day.bottom, lessThanOrEqualTo(height));
        }

        inSight();
        expect(find.byKey(const ValueKey('reminders-day')).hitTestable(), findsOneWidget);
        // To the very end by hand: the month and the letters are still there.
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(find.text('Marzo $year').hitTestable(), findsOneWidget);
        expect(find.byKey(const ValueKey('reminders-weekdays')).hitTestable(), findsOneWidget);
      });
    }
  }
}
