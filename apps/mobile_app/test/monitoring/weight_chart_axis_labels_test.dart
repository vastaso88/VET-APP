import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/monitoring/domain/weight_chart.dart';
import 'package:vet_app_mobile/features/monitoring/domain/weight_measurement.dart';
import 'package:vet_app_mobile/features/monitoring/domain/weight_units.dart';
import 'package:vet_app_mobile/features/monitoring/presentation/widgets/weight_chart_view.dart';
import 'package:vet_app_mobile/features/settings/domain/unit_system.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

void main() {
  bool fits(double v) => WeightChartView.axisLabelFits(v, minX: 3, maxX: 27, interval: 6);

  test('the two ends of the date axis are always printed', () {
    expect(fits(3), isTrue);
    expect(fits(27), isTrue);
  });

  test('a regular step too close to an end is left out (it would print over it)', () {
    expect(fits(9), isTrue);
    expect(fits(15), isTrue);
    expect(fits(21), isTrue);
    expect(fits(25), isFalse);
    expect(fits(5), isFalse);
  });

  // Test round 2: with 900 g the top label "1000" broke into "100" over "0".
  testWidgets('a four-digit weight label stays whole on one line', (tester) async {
    final first = DateTime(2026, 11, 1);
    final measurement = WeightMeasurement(
      id: 'w1',
      petId: 'p1',
      ownerId: 'o1',
      measuredOn: first,
      weightKg: 0.9,
    );
    final data = WeightChartData(
      mode: WeightChartMode.overTime,
      unit: WeightUnit.g,
      points: [WeightChartPoint(x: 0, y: 900, measurement: measurement)],
      firstDate: first,
      minX: 0,
      maxX: 30,
      minY: 0,
      maxY: 1000,
      xInterval: 10,
      yInterval: 250,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: WeightChartView(data: data, system: UnitSystem.metric),
          ),
        ),
      ),
    );
    await tester.pump();

    final label = tester.renderObject<RenderParagraph>(find.text('1000'));
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity) - 0.5),
      reason: 'the whole number has room on its line',
    );
  });
}
