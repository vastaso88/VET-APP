import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_header_band.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// The sun (or the moon) goes over the date, never across it: every quarter of an
/// hour, every day of the week and month, five languages, narrow and large phones.
void main() {
  setUpAll(loadBundledAppFonts);
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  double gap(Rect text, Offset centre) => (Offset(
            centre.dx.clamp(text.left, text.right),
            centre.dy.clamp(text.top, text.bottom),
          ) -
          centre)
      .distance;

  for (final locale in AppLocalizations.supportedLocales) {
    for (final width in const [320.0, 360.0, 390.0, 411.0, 600.0]) {
      testWidgets('${locale.languageCode}, $width wide', (tester) async {
        await initializeDateFormatting(locale.languageCode);
        AppLocaleHolder.current = locale;
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, 800);
        addTearDown(tester.view.reset);
        for (final scale in const [1.0, 1.35, 2.0]) {
          for (var month = 1; month <= 12; month++) {
            final day = DateTime(2026, month, 20 + month % 7);
            await tester.pumpWidget(MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: CustomScrollView(slivers: [
                    HomeHeaderBand(now: day, greeting: 'Buongiorno', name: 'Ada'),
                  ]),
                ),
              ),
            ));
            final origin = tester.getTopLeft(find.byKey(const ValueKey('home-header')));
            final texts = [
              for (final element in find
                  .descendant(
                    of: find.byKey(const ValueKey('home-header-date')),
                    matching: find.byType(Text),
                  )
                  .evaluate())
                tester.getRect(find.byWidget(element.widget)).shift(-origin),
            ];
            expect(texts, hasLength(3));
            for (var minute = 0; minute < 24 * 60; minute += 15) {
              final sun = HomeHeaderBand.sunAt(
                  width, DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60));
              for (final text in texts) {
                expect(gap(text, sun.center), greaterThanOrEqualTo(sun.width / 2 + 1.5),
                    reason: '$day, minute $minute, text $scale');
              }
            }
          }
        }
      });
    }
  }
}
