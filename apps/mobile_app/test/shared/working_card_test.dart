import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/working_card.dart';

void main() {
  testWidgets('its words are read over a dark map, and it fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var cancelled = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Stack(children: [
          const Positioned.fill(child: ColoredBox(color: Colors.black)),
          Positioned(
            left: 12,
            right: 68,
            bottom: 40,
            child: WorkingCard(
                label: 'Carico il file 2 di 5...', fraction: 0.4, onCancel: () => cancelled++),
          ),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    final ground = tester
        .widget<Material>(find
            .descendant(of: find.byType(WorkingCard), matching: find.byType(Material))
            .first)
        .color!;
    double contrast(String text) {
      final style = tester.widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText))).text.style!;
      final a = style.color!.computeLuminance(), b = ground.computeLuminance();
      return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
    }

    expect(contrast('Carico il file 2 di 5...'), greaterThan(4.5));
    expect(contrast('Annulla'), greaterThan(4.5));
    await tester.tap(find.text('Annulla'));
    expect(cancelled, 1);
  });
}
