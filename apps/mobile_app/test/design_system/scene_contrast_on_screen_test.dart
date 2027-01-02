import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/first_run/presentation/pages/tutorial_page.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_header_band.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_collapsing_header.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/page_header.dart';

import 'real_fonts.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

typedef _Line = ({String text, Rect at, Color color, double least});

/// The lines written over [picture], in its own coordinates, with the contrast
/// each one needs: 3 for large letters, 4.5 for the others. The month on a phone
/// 320 wide is 20 px of a heavy serif: large, as in the designer's own check.
List<_Line> _linesOn(RenderBox picture) {
  final area = picture.localToGlobal(Offset.zero) & picture.size;
  return [
    for (final element in find.byType(RichText).evaluate())
      if (element.renderObject! case final RenderParagraph text)
        // Not the icons, that stand on a disc of their own.
        if (text.text.style?.fontFamily != 'MaterialIcons')
        for (final line in text.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.text.toPlainText().length)))
          () {
            final transform = text.getTransformTo(null);
            final style = text.text.style!;
            final size = text.textScaler.scale(style.fontSize!) * transform.storage[0].abs();
            final bold = (style.fontWeight?.value ?? 400) >= 600;
            return (
              text: text.text.toPlainText(),
              at: MatrixUtils.transformRect(transform, line.toRect()),
              color: style.color!,
              least: size >= 24 || (bold && size >= 18.66) ? 3.0 : 4.5,
            );
          }(),
  ]
      .where((line) => area.contains(line.at.center))
      .map((line) => (
            text: line.text,
            at: line.at.shift(-area.topLeft).intersect(Offset.zero & area.size),
            color: line.color,
            least: line.least,
          ))
      .toList();
}

/// What the designer's contrasti.py measures on the drawings, on the real app:
/// the worst colour really painted under every line written on the landscape.
void main() {
  setUpAll(() async {
    await loadBundledAppFonts();
    await initializeDateFormatting('it');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    AppLocaleHolder.current = const Locale('it');
    AppColors.use(AppPalette.light);
  });

  Future<void> check(WidgetTester tester, List<_Line> lines, String where) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find
        .descendant(of: find.byType(IslandLandscape), matching: find.byType(RepaintBoundary))
        .first);
    final (pixels, width) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
      return (bytes!, image.width);
    }))!;
    expect(lines, isNotEmpty, reason: where);
    for (final line in lines) {
      final grounds = <int>{
        for (var y = line.at.top.ceil(); y < line.at.bottom.floor(); y++)
          for (var x = line.at.left.ceil(); x < line.at.right.floor(); x++)
            pixels.getUint32((y * width + x) * 4) >> 8,
      };
      for (final ground in grounds) {
        final colour = Color(0xFF000000 | ground);
        expect(_contrast(line.color, colour), greaterThanOrEqualTo(line.least),
            reason: '«${line.text}» on $colour, $where');
      }
    }
  }

  for (final scene in IslandScene.values) {
    for (final dark in [false, true]) {
      final where = '${scene.name}, dark: $dark';

      void use(WidgetTester tester) {
        AppColors.use(dark ? AppPalette.dark : AppPalette.light,
            scene: ScenePalette.of(scene, dark: dark));
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
      }

      Widget app(Widget home) => MaterialApp(
            locale: const Locale('it'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          );

      testWidgets('Home, $where', (tester) async {
        use(tester);
        // A narrow phone, the drawing, a wide phone; the longest month and weekday.
        for (final width in const [320.0, 390.0, 411.0]) {
          for (final day in [DateTime(2026, 9, 30, 3), DateTime(2026, 12, 24, 3)]) {
            tester.view.physicalSize = Size(width, 844);
            await tester.pumpWidget(app(Scaffold(
              body: CustomScrollView(slivers: [
                HomeHeaderBand(now: day, greeting: 'Buongiorno', name: 'Massimiliano'),
              ]),
            )));
            // Behind the words; the shores are drawn apart, since they stay when it folds.
            final landscape = find.byType(IslandLandscape).first;
            final picture = tester.widget<IslandLandscape>(landscape);
            // The greeting has a petrol copy, seen only over the moon.
            final lines = _linesOn(tester.renderObject<RenderBox>(landscape))
                .where((line) => line.color == AppColors.onSky)
                .toList();
            expect(lines, hasLength(4), reason: 'greeting, weekday, day, month');
            // Without the way of the sun, that has the colour of the letters.
            await tester.pumpWidget(app(Align(
              alignment: Alignment.topLeft,
              child: IslandLandscape(
                height: picture.height,
                horizon: picture.horizon,
                shoreScale: picture.shoreScale,
                decorated: picture.decorated,
                words: picture.words,
              ),
            )));
            await check(tester, lines, 'Home $width wide, $where');
          }
        }
      });

      testWidgets('header of a page, $where', (tester) async {
        use(tester);
        final l10n = lookupAppLocalizations(const Locale('it'));
        for (final header in [
          PageHeader(title: l10n.remindersTitle, showBack: true, ground: HeaderGround.island),
          PageHeader(title: l10n.billingPaywallTitle, showBack: false, ground: HeaderGround.island),
          PageHeader(title: l10n.firstRunWelcomeTitle, showBack: false, ground: HeaderGround.island),
          const PageHeader(
            title: 'Massimiliano',
            subtitle: 'massimiliano@example.com',
            root: true,
            showBack: false,
            ground: HeaderGround.island,
          ),
          // The title of Settings is the owner's whole name, over their e-mail.
          for (var length = 12; length <= 26; length++)
            PageHeader(
              title: 'Massimiliano Bartolomei-Rossi'.substring(0, length),
              subtitle: '${'massimiliano.bartolomei.rossi'.substring(0, length)}@posta.example.com',
              root: true,
              showBack: false,
              ground: HeaderGround.island,
            ),
          for (final language in const ['de', 'en', 'es', 'fr'])
            for (final title in [
              lookupAppLocalizations(Locale(language)).billingPaywallTitle,
              lookupAppLocalizations(Locale(language)).firstRunWelcomeTitle,
            ])
              PageHeader(title: title, showBack: false, ground: HeaderGround.island),
        ]) {
          await tester.pumpWidget(app(Scaffold(key: ObjectKey(header), appBar: header)));
          await tester.pump();
          await check(
              tester,
              _linesOn(tester.renderObject<RenderBox>(find.byType(IslandLandscape))),
              'header «${header.title}», $where');
        }
      });

      testWidgets('header of an animal, open, $where', (tester) async {
        use(tester);
        await tester.pumpWidget(app(Scaffold(
          body: CustomScrollView(slivers: [
            PetCollapsingHeader(
              title: 'Massimiliano',
              subtitle: 'Gatto · Europeo',
              animal: (_) => const SizedBox(),
              large: true,
              onBack: () {},
              onAnimal: () {},
              animalLabel: 'Dati animale',
              hint: 'Dati animale',
              actions: const [],
            ),
          ]),
        )));
        await tester.pump();
        await check(tester, _linesOn(tester.renderObject<RenderBox>(find.byType(IslandLandscape))),
            'animal, $where');
      });

      testWidgets('first run, $where', (tester) async {
        use(tester);
        await tester.pumpWidget(app(const TutorialPage()));
        await tester.pump();
        await check(tester, _linesOn(tester.renderObject<RenderBox>(find.byType(IslandLandscape))),
            'first run, $where');
      });
    }
  }
}
