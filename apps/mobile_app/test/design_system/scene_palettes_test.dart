import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';

/// The values of the designer's source (scene.py, `tavolozza`), day and dark theme.
const _source = <(IslandScene, bool), Map<SceneInk, int>>{
  (IslandScene.base, false): {
    SceneInk.sky: 0xFFCFF3F4,
    SceneInk.glow: 0xFFE4FAF7,
    SceneInk.far: 0xFFB4E6EA,
    SceneInk.farther: 0xFFB4E6EA,
    SceneInk.water: 0xFF1FBFCF,
    SceneInk.shore: 0xFF0A8FA6,
    SceneInk.gleam: 0xFFBDF1F4,
    SceneInk.hill: 0xFF2A9058,
    SceneInk.hillShade: 0xFF1E7A4A,
    SceneInk.front: 0xFFFFE2A6,
    SceneInk.sun: 0xFFFFC531,
    SceneInk.halo: 0xFFFFE9A6,
    SceneInk.accent: 0xFF1FBFCF,
    SceneInk.quiet: 0xFFEFE4CB,
    SceneInk.deep: 0xFF0A9AAD,
    SceneInk.white: 0xFFFFFDF8,
    SceneInk.red: 0xFFE5372C,
    SceneInk.lamp: 0xFF0E3B47,
    SceneInk.cloud: 0xFFFFFFFF,
  },
  (IslandScene.base, true): {
    SceneInk.sky: 0xFF314962,
    SceneInk.glow: 0xFF364B62,
    SceneInk.far: 0xFF446378,
    SceneInk.farther: 0xFF446378,
    SceneInk.water: 0xFF146C83,
    SceneInk.shore: 0xFF0A556F,
    SceneInk.gleam: 0xFF608495,
    SceneInk.hill: 0xFF19554A,
    SceneInk.hillShade: 0xFF144B43,
    SceneInk.front: 0xFF98907A,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF4E5F6B,
    SceneInk.accent: 0xFF1FBFCF,
    SceneInk.quiet: 0xFF165263,
    SceneInk.deep: 0xFF0A5A73,
    SceneInk.white: 0xFF98A0A9,
    SceneInk.red: 0xFF732B35,
    SceneInk.lamp: 0xFFFFE7A3,
    SceneInk.cloud: 0xFF98A1AE,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
  },
  (IslandScene.winter, false): {
    SceneInk.sky: 0xFFFFDDE6,
    SceneInk.glow: 0xFFFFEEDB,
    SceneInk.far: 0xFFF6F1F8,
    SceneInk.farther: 0xFFE9DDF0,
    SceneInk.water: 0xFFA9DCF5,
    SceneInk.shore: 0xFF7FBEE3,
    SceneInk.gleam: 0xFFFFFFFF,
    SceneInk.hill: 0xFF1F5D57,
    SceneInk.hillShade: 0xFF174A45,
    SceneInk.front: 0xFFFFFFFF,
    SceneInk.sun: 0xFFFFDD7A,
    SceneInk.halo: 0xFFFFF1C4,
    SceneInk.accent: 0xFF9AD4F7,
    SceneInk.quiet: 0xFFE6F0F8,
    SceneInk.deep: 0xFF3D8FC4,
    SceneInk.snow: 0xFFFFFFFF,
    SceneInk.snowShade: 0xFFD5E4F4,
    SceneInk.trunk: 0xFF5C4636,
  },
  (IslandScene.winter, true): {
    SceneInk.sky: 0xFF3B455F,
    SceneInk.glow: 0xFF3B485D,
    SceneInk.far: 0xFF5A667D,
    SceneInk.farther: 0xFF56607A,
    SceneInk.water: 0xFF567A95,
    SceneInk.shore: 0xFF426B8D,
    SceneInk.gleam: 0xFF808B9A,
    SceneInk.hill: 0xFF143D49,
    SceneInk.hillShade: 0xFF103441,
    SceneInk.front: 0xFF98A1AE,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF565C69,
    SceneInk.accent: 0xFF9AD4F7,
    SceneInk.quiet: 0xFF205467,
    SceneInk.deep: 0xFF22557E,
    SceneInk.snow: 0xFF98A1AE,
    SceneInk.snowShade: 0xFF8091A7,
    SceneInk.trunk: 0xFF31323A,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
  },
  (IslandScene.christmas, false): {
    SceneInk.sky: 0xFFB9DAEE,
    SceneInk.glow: 0xFFD3E8F5,
    SceneInk.far: 0xFFEAF3FA,
    SceneInk.farther: 0xFFD6E7F4,
    SceneInk.water: 0xFFC6DFF2,
    SceneInk.shore: 0xFF9DC3E0,
    SceneInk.gleam: 0xFFFFFFFF,
    SceneInk.hill: 0xFF17604A,
    SceneInk.hillShade: 0xFF104A39,
    SceneInk.front: 0xFFFFFFFF,
    SceneInk.sun: 0xFFFFE08A,
    SceneInk.halo: 0xFFFFF3C9,
    SceneInk.accent: 0xFFFF8473,
    SceneInk.quiet: 0xFFFBE8E3,
    SceneInk.deep: 0xFF17604A,
    SceneInk.snow: 0xFFFFFFFF,
    SceneInk.snowShade: 0xFFC9DEEF,
    SceneInk.trunk: 0xFF5C4636,
    SceneInk.wallRed: 0xFFC8402F,
    SceneInk.wallBrown: 0xFF8C4A2B,
    SceneInk.wallBlue: 0xFF2A7F8C,
    SceneInk.light: 0xFFFFD45C,
    SceneInk.door: 0xFF5C3524,
    SceneInk.flake: 0xFFFFFFFF,
  },
  (IslandScene.christmas, true): {
    SceneInk.sky: 0xFF2D4460,
    SceneInk.glow: 0xFF324762,
    SceneInk.far: 0xFF56677D,
    SceneInk.farther: 0xFF4F637B,
    SceneInk.water: 0xFF647B94,
    SceneInk.shore: 0xFF516E8B,
    SceneInk.gleam: 0xFF808B9A,
    SceneInk.hill: 0xFF103E43,
    SceneInk.hillShade: 0xFF0D343B,
    SceneInk.front: 0xFF98A1AE,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF4A5B69,
    SceneInk.accent: 0xFFFF8473,
    SceneInk.quiet: 0xFF284E5C,
    SceneInk.deep: 0xFF103E43,
    SceneInk.snow: 0xFF98A1AE,
    SceneInk.snowShade: 0xFF798EA4,
    SceneInk.trunk: 0xFF31323A,
    SceneInk.wallRed: 0xFF652F36,
    SceneInk.wallBrown: 0xFF483434,
    SceneInk.wallBlue: 0xFF194D63,
    SceneInk.light: 0xFFFFD45C,
    SceneInk.door: 0xFF312A31,
    SceneInk.flake: 0xFF98A1AE,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
  },
  (IslandScene.newYear, false): {
    SceneInk.sky: 0xFF172A54,
    SceneInk.glow: 0xFF1C3363,
    SceneInk.far: 0xFF22407A,
    SceneInk.farther: 0xFF1C3566,
    SceneInk.water: 0xFF0F1F45,
    SceneInk.shore: 0xFF3B5DA8,
    SceneInk.gleam: 0xFF5F7FC4,
    SceneInk.hill: 0xFF0B1736,
    SceneInk.hillShade: 0xFF132450,
    SceneInk.front: 0xFF1B2F5E,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF2A4279,
    SceneInk.accent: 0xFFFFD166,
    SceneInk.quiet: 0xFFF4ECD6,
    SceneInk.deep: 0xFF172A54,
    SceneInk.light: 0xFFFFE08A,
    SceneInk.lightOrange: 0xFFFF9F43,
    SceneInk.wire: 0xFF7C8FC0,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.crater: 0xFFEBCB78,
  },
  (IslandScene.newYear, true): {
    SceneInk.sky: 0xFF172A54,
    SceneInk.glow: 0xFF1C3363,
    SceneInk.far: 0xFF22407A,
    SceneInk.farther: 0xFF1C3566,
    SceneInk.water: 0xFF0F1F45,
    SceneInk.shore: 0xFF3B5DA8,
    SceneInk.gleam: 0xFF5F7FC4,
    SceneInk.hill: 0xFF0B1736,
    SceneInk.hillShade: 0xFF132450,
    SceneInk.front: 0xFF1B2F5E,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF2A4279,
    SceneInk.accent: 0xFFFFD166,
    SceneInk.quiet: 0xFF28545B,
    SceneInk.deep: 0xFF172A54,
    SceneInk.light: 0xFFFFE08A,
    SceneInk.lightOrange: 0xFFFF9F43,
    SceneInk.wire: 0xFF7C8FC0,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.crater: 0xFFEBCB78,
  },
};

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('every scene has the colours of the drawing, by day and by night', () {
    _source.forEach((key, inks) {
      final palette = ScenePalette.of(key.$1, dark: key.$2);
      inks.forEach((ink, value) {
        final mine = palette[ink], theirs = Color(value);
        for (final (a, b) in [(mine.r, theirs.r), (mine.g, theirs.g), (mine.b, theirs.b)]) {
          expect((a - b).abs() * 255, lessThan(1.5), reason: '$key $ink: $mine, not $theirs');
        }
      });
    });
  });

  test('the palettes of the app start from the neutral island', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      final base = palette.inScene(
          ScenePalette.of(IslandScene.base, dark: palette.brightness == Brightness.dark));
      for (final (a, b) in [
        (palette.sea, base.sea),
        (palette.seaDeep, base.seaDeep),
        (palette.secondarySoft, base.secondarySoft),
        (palette.card, base.card),
        (palette.sky, base.sky),
        (palette.onSky, base.onSky),
      ]) {
        expect((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs(), lessThan(8 / 255),
            reason: '$a, not $b');
      }
    }
  });

  test('contrast in every scene and theme (text 4.5, marks 3)', () {
    for (final scene in IslandScene.values) {
      for (final palette in [AppPalette.light, AppPalette.dark]) {
        final dark = palette.brightness == Brightness.dark;
        final p = palette.inScene(ScenePalette.of(scene, dark: dark));
        void at(double least, String what, Color a, Color b) => expect(
            _contrast(a, b), greaterThanOrEqualTo(least), reason: '$what, $scene, dark: $dark');
        at(4.5, 'text on a control', p.text, p.secondarySoft);
        at(4.5, 'second text on a control', p.secondaryText, p.secondarySoft);
        at(4.5, 'strong text on a control', p.secondaryStrong, p.secondarySoft);
        at(4.5, 'accent text on a control', p.primary, p.secondarySoft);
        at(4.5, 'text on a card', p.text, p.card);
        at(4.5, 'second text on a card', p.secondaryText, p.card);
        at(4.5, 'danger on a card', p.danger, p.card);
        at(4.5, 'text on the accent block', AppColors.ink, p.sea);
        at(4.5, 'text on today', AppColors.ink, p.sun);
        at(4.5, 'text on the sky', p.onSky, p.sky);
        at(4.5, 'text on a full button', p.onPrimary, p.primary);
        at(4.5, 'second text on the page', p.secondaryText, p.background);
        at(4.5, 'quiet text on the page', p.mutedText, p.background);
        at(3, 'edge of a field on a control', p.borderStrong, p.secondarySoft);
        at(3, 'edge of a field on a card', p.borderStrong, p.card);
      }
    }
  });

  test('the bands of the animals carry their text, by day and by night', () {
    addTearDown(() => AppColors.use(AppPalette.light));
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      AppColors.use(palette);
      for (final band in AppBandColors.animals) {
        expect(_contrast(AppBandColors.on, AppBandColors.shown(band)), greaterThanOrEqualTo(4.5),
            reason: '$band, ${palette.brightness}');
      }
    }
  });
}
