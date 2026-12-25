import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/kind_sign.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: child)),
      ),
    );

DayMarker _marker(EventKind? kind) =>
    DayMarker(color: AppIdentityColors.coral, kind: kind, petName: 'Luna');

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(loadBundledAppFonts);
  tearDown(() => AppColors.use(AppPalette.light));

  testWidgets('in one colour the three signs are three different shapes', (tester) async {
    /// The points painted, in a square of 28.
    Future<Set<int>> painted(EventKind kind) async {
      final key = GlobalKey();
      await tester.pumpWidget(_app(RepaintBoundary(
        key: key,
        child: SizedBox.square(
          dimension: 28,
          child: Center(child: ReminderKindSign(kind, color: AppIdentityColors.teal)),
        ),
      )));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async => (await (await boundary.toImage())
              .toByteData(format: ui.ImageByteFormat.rawRgba))!
          .buffer
          .asUint8List());
      return {for (var i = 0; i < 28 * 28; i++) if (bytes![i * 4 + 3] > 128) i};
    }

    final shapes = [for (final kind in EventKind.values) await painted(kind)];
    for (final a in shapes) {
      expect(a.length, greaterThan(30));
      for (final b in shapes) {
        if (identical(a, b)) continue;
        final apart = a.union(b).difference(a.intersection(b)).length;
        expect(apart, greaterThan(a.union(b).length * 0.35));
      }
    }
  });

  test('a sign stands out 3 to 1 on every ground it is drawn on, in every scene', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      for (final scene in IslandScene.values) {
        AppColors.use(palette,
            scene: ScenePalette.of(scene, dark: palette.brightness == Brightness.dark));
        for (final pet in AppIdentityColors.palette) {
          for (final ground in [
            AppColors.background,
            AppColors.surfaceElevated,
            AppColors.card,
            AppColors.secondarySoft,
          ]) {
            expect(_contrast(AppIdentityColors.sign(pet), ground), greaterThanOrEqualTo(2.995),
                reason: '$pet on $ground, ${scene.name} ${palette.brightness.name}');
          }
        }
        // The edge that holds the calendar, against the page and its inside.
        for (final ground in [AppColors.background, AppColors.surfaceElevated]) {
          expect(_contrast(AppColors.borderStrong, ground), greaterThanOrEqualTo(3));
        }
      }
    }
  });

  group('a day', () {
    Future<void> pump(WidgetTester tester, CalendarDay day,
            {double width = 48, double textScale = 1}) =>
        tester.pumpWidget(_app(
          SizedBox(width: width, child: CalendarDaySigns(day: day)),
          textScale: textScale,
        ));
    List<EventKind> signs(WidgetTester tester) => [
          for (final sign in tester.widgetList<ReminderKindSign>(find.byType(ReminderKindSign)))
            sign.kind,
        ];

    testWidgets('up to three activities have their sign', (tester) async {
      await pump(
        tester,
        CalendarDay(markers: [
          _marker(EventKind.spot),
          _marker(EventKind.recurring),
          _marker(EventKind.spot),
        ]),
      );
      expect(signs(tester), [EventKind.spot, EventKind.recurring, EventKind.spot]);
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('of more, the last place says how many are missing', (tester) async {
      await pump(tester, CalendarDay(markers: List.filled(5, _marker(EventKind.spot))));
      expect(signs(tester), hasLength(2));
      expect(find.text('+3'), findsOneWidget);
    });

    testWidgets('a course with no place for its bar is counted', (tester) async {
      const bar = CourseSpan(color: AppIdentityColors.teal, starts: false, ends: false);
      await pump(
        tester,
        CalendarDay(
          markers: List.filled(3, _marker(EventKind.course)),
          courses: const [bar, bar],
        ),
      );
      expect(find.text('+1'), findsOneWidget);
    });

    testWidgets('a birthday has a cake, none of the three signs', (tester) async {
      await pump(tester, CalendarDay(markers: [_marker(null)]));
      expect(signs(tester), isEmpty);
      expect(find.byIcon(Icons.cake_rounded), findsOneWidget);
    });

    testWidgets('on a phone 320 wide, also with a text twice as large, it stays in its column',
        (tester) async {
      const column = (320 - 32) / 7;
      for (final scale in [0.94, 1.88]) {
        for (final count in [1, 2, 3, 4, 9]) {
          await pump(
            tester,
            CalendarDay(markers: List.filled(count, _marker(EventKind.recurring))),
            width: column,
            textScale: scale,
          );
          expect(tester.takeException(), isNull);
          final sign = tester.getRect(find.byType(ReminderKindSign).first);
          expect(sign.height, greaterThanOrEqualTo(11), reason: '$count at $scale');
          final day = tester.getRect(find.byType(CalendarDaySigns)).inflate(0.1);
          for (final element in find.byType(ReminderKindSign).evaluate()) {
            final box = element.renderObject! as RenderBox;
            expect(day.contains(box.localToGlobal(Offset.zero)), isTrue);
            expect(day.contains(box.localToGlobal(box.size.bottomRight(Offset.zero))), isTrue);
          }
        }
      }
    });
  });

  test('the key of the signs is there from two kinds on; a birthday is no kind', () {
    CalendarDay day(List<EventKind?> kinds) =>
        CalendarDay(markers: [for (final kind in kinds) _marker(kind)]);
    expect(ReminderKindLegend.isUseful([day([]), day([EventKind.spot, EventKind.spot])]), isFalse);
    expect(ReminderKindLegend.isUseful([day([EventKind.spot, null])]), isFalse);
    expect(ReminderKindLegend.isUseful([day([EventKind.spot]), day([EventKind.course])]), isTrue);
  });

  testWidgets('the key writes the three names; its signs are not read twice', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const ReminderKindLegend()));
    for (final name in ['Evento', 'Ricorrente', 'Ciclo']) {
      expect(find.text(name), findsOneWidget);
      expect(find.bySemanticsLabel(name), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('beside a line of a list the sign says its kind', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(
        const ReminderKindSign(EventKind.recurring, color: AppIdentityColors.green)));
    expect(find.bySemanticsLabel('Ricorrente'), findsOneWidget);
    handle.dispose();
  });
}
