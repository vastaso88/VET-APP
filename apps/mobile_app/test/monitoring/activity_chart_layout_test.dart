import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/monitoring/domain/weekly_activity.dart';
import 'package:vet_app_mobile/features/monitoring/presentation/widgets/activity_chart_view.dart';
import 'package:vet_app_mobile/features/settings/domain/unit_system.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('localized activity labels stay separated at 320px and 2x, dark=$dark', (tester) async {
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      addTearDown(() => AppColors.use(AppPalette.light));
      tester.view.physicalSize = const Size(320, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final weeks = [
        for (var i = 0; i < activityWeeks; i++)
          WeeklyActivity(weekStart: DateTime(2026, 9, 7 + 7 * i),
            distanceMeters: (i + 1) * 950.0, durationSeconds: (i + 1) * 360, walkCount: 1),
      ];
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(body: Center(child: SizedBox(width: 256,
          child: ActivityChartView(weeks: weeks, metric: ActivityMetric.distance, system: UnitSystem.metric),
        ))),
      ));
      await tester.pumpAndSettle();
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.data.barGroups, hasLength(activityWeeks));
      expect(barChart.data.barGroups.last.barRods.single.toY,
        closeTo(weeks.last.distanceMeters / 1000, .001));
      final labels = <Rect>[];
      for (var i = 0; i < weeks.length; i++) {
        final finder = find.byKey(ValueKey('activity-axis-date-$i'));
        if (finder.evaluate().isNotEmpty) labels.add(tester.getRect(finder.first));
      }
      expect(find.byKey(ValueKey('activity-axis-date-${weeks.length - 1}')), findsOneWidget);
      expect(labels.length, inInclusiveRange(2, 5));
      labels.sort((a,b) => a.left.compareTo(b.left));
      for (var i = 1; i < labels.length; i++) {
        expect(labels[i].left, greaterThanOrEqualTo(labels[i-1].right - 1));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
