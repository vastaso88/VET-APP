import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/island/island_band.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';

void main() {
  tearDown(() => AppColors.use(AppPalette.light));

  Future<(Color?, IslandWave, Color?)> pump(WidgetTester tester, AppPalette palette,
      {Color? edge}) async {
    AppColors.use(palette);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: IslandBand(
          color: AppBandColors.coral,
          on: AppBandColors.on,
          next: AppBandColors.lagoon,
          edge: edge,
          title: 'Calendario',
          onTap: () {},
        ),
      ),
    ));
    final band = find.byType(IslandBand);
    return (
      tester.widget<Material>(find.descendant(of: band, matching: find.byType(Material)).first).color,
      tester.widget<IslandWave>(find.descendant(of: band, matching: find.byType(IslandWave))),
      tester.widget<Text>(find.text('Calendario')).style?.color,
    );
  }

  testWidgets('by day the colour fills the band, with no line', (tester) async {
    final (ground, wave, text) = await pump(tester, AppPalette.light);
    expect(ground, AppBandColors.coral);
    expect(wave.color, AppBandColors.lagoon);
    expect(wave.edge, isNull);
    expect(text, AppColors.ink);
  });

  testWidgets('by night the same colour, not dimmed, is the crest of the wave', (tester) async {
    final (ground, wave, text) = await pump(tester, AppPalette.dark);
    expect(ground, AppPalette.dark.background);
    expect(wave.color, AppPalette.dark.background);
    expect(wave.edge, AppBandColors.coral);
    expect(text, AppPalette.dark.text);
  });

  testWidgets('a band with the colour of the page has a crest of its own', (tester) async {
    final (_, wave, _) = await pump(tester, AppPalette.dark, edge: AppBandColors.sunny);
    expect(wave.edge, AppBandColors.sunny);
  });
}
