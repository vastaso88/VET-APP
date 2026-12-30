import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/auth_placeholder_page.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_header_band.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import 'real_fonts.dart';

final _luna = PetProfile(
  id: 'luna',
  name: 'Luna',
  species: 'Gatto',
  breed: '',
  birthDateLabel: '',
  sex: '',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'L',
  accentColor: PetDemoStore.optionForSpecies('Gatto').accentColor,
  identityColor: AppIdentityColors.coral,
);

/// The rectangles of the letters on the screen, line by line.
List<Rect> _letters(WidgetTester tester) => [
      for (final element in find.byType(RichText).evaluate())
        if (element.renderObject! case final RenderParagraph text)
          for (final line in text.getBoxesForSelection(TextSelection(
              baseOffset: 0, extentOffset: text.text.toPlainText().length)))
            MatrixUtils.transformRect(text.getTransformTo(null), line.toRect()),
    ];

/// No flake, star, petal, leaf or bat on a word: at 2 px it looks like a stain
/// on the letters.
void main() {
  setUpAll(loadBundledAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    AppLocaleHolder.current = const Locale('it');
    AppColors.use(AppPalette.light);
  });

  for (final scene in const [
    IslandScene.christmas,
    IslandScene.newYear,
    IslandScene.spring,
    IslandScene.autumn,
    IslandScene.halloween,
    IslandScene.halloweenInSpring,
  ]) {
    for (final width in const [320.0, 360.0, 411.0]) {
      testWidgets('Home, ${scene.name}, $width wide', (tester) async {
        AppColors.use(AppPalette.light, scene: ScenePalette.of(scene, dark: false));
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, 800);
        addTearDown(tester.view.reset);
        var drawn = 0;
        for (final language in const ['it', 'de']) {
          await initializeDateFormatting(language);
          AppLocaleHolder.current = Locale(language);
          for (final scale in const [1.0, 1.35, 2.0]) {
            for (var minute = 0; minute < 24 * 60; minute += 45) {
              final time = '${minute ~/ 60}:${'${minute % 60}'.padLeft(2, '0')}';
              await tester.pumpWidget(MaterialApp(
                home: MediaQuery(
                  data:
                      MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(scale)),
                  child: Scaffold(
                    body: CustomScrollView(slivers: [
                      HomeHeaderBand(
                        now: DateTime(2026, 12, 24, 3),
                        greeting: 'Buongiorno',
                        name: 'Massimiliano',
                        events: [
                          HomeArcEvent(
                              pet: _luna,
                              minute: minute,
                              done: false,
                              nextTime: time.padLeft(5, '0')),
                        ],
                      ),
                    ]),
                  ),
                ),
              ));
              final picture = tester.widget<IslandLandscape>(find.byType(IslandLandscape).first);
              final specks = IslandLandscape.specks(scene,
                  width: width,
                  horizon: picture.horizon,
                  shoreScale: picture.shoreScale,
                  words: picture.words);
              drawn += specks.length;
              for (final line in _letters(tester)) {
                expect(specks.where(line.overlaps), isEmpty,
                    reason: '$language, text $scale, $time');
              }
            }
          }
        }
        expect(drawn, greaterThan(0));
      });
    }
  }

  for (final width in const [320.0, 411.0]) {
    for (final language in const ['it', 'de']) {
      testWidgets('first page, $language, $width wide', (tester) async {
        AppLocaleHolder.current = Locale(language);
        AppColors.use(AppPalette.light,
            scene: ScenePalette.of(IslandScene.christmas, dark: false));
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final height in const [568.0, 693.0, 890.0]) {
          for (final scale in const [1.0, 1.3, 2.0]) {
            tester.view.physicalSize = Size(width, height);
            await tester.pumpWidget(MaterialApp(
              locale: Locale(language),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const AuthPlaceholderPage(),
            ));
            await tester.pump();
            final flakes = [
              for (final element in find.byKey(const ValueKey('petrol-flake')).evaluate())
                MatrixUtils.transformRect(
                    element.renderObject!.getTransformTo(null), element.renderObject!.paintBounds),
            ];
            expect(flakes, hasLength(8));
            // What is under the edge of the scrolling part is not painted.
            final page = tester.getRect(find.byType(SingleChildScrollView));
            for (final line in _letters(tester)) {
              final seen = line.intersect(page);
              if (seen.width <= 0 || seen.height <= 0) continue;
              expect(flakes.where((flake) => flake.inflate(2).overlaps(seen)), isEmpty,
                  reason: '$width x $height, text $scale');
            }
          }
        }
      });
    }
  }
}
