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
  (IslandScene.spring, false): {
    SceneInk.sky: 0xFFD8F1FF,
    SceneInk.glow: 0xFFFFE6EF,
    SceneInk.far: 0xFFC6E9C2,
    SceneInk.farther: 0xFFDDF3D6,
    SceneInk.water: 0xFF6EC3F0,
    SceneInk.shore: 0xFF3F9BD0,
    SceneInk.gleam: 0xFFD9F1FF,
    SceneInk.hill: 0xFF3B9650,
    SceneInk.hillShade: 0xFF2F8046,
    SceneInk.front: 0xFF2F8046,
    SceneInk.sun: 0xFFFFCB3D,
    SceneInk.halo: 0xFFFFEDB0,
    SceneInk.accent: 0xFFFF9EC0,
    SceneInk.quiet: 0xFFFBE8EE,
    SceneInk.deep: 0xFFD9548A,
    SceneInk.blossom: 0xFFFF8FB8,
    SceneInk.blossomLight: 0xFFFFC4DA,
    SceneInk.trunk: 0xFF6B4A3A,
    SceneInk.white: 0xFFFFFFFF,
    SceneInk.yellow: 0xFFFFC531,
  },
  (IslandScene.spring, true): {
    SceneInk.sky: 0xFF334964,
    SceneInk.glow: 0xFF3B4761,
    SceneInk.far: 0xFF4A646A,
    SceneInk.farther: 0xFF526771,
    SceneInk.water: 0xFF3A6E93,
    SceneInk.shore: 0xFF235B84,
    SceneInk.gleam: 0xFF6D849A,
    SceneInk.hill: 0xFF225846,
    SceneInk.hillShade: 0xFF1C4E41,
    SceneInk.front: 0xFF1F5742,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF505F6D,
    SceneInk.accent: 0xFFFF9EC0,
    SceneInk.quiet: 0xFF285062,
    SceneInk.deep: 0xFF6D3862,
    SceneInk.blossom: 0xFF805578,
    SceneInk.blossomLight: 0xFF806E88,
    SceneInk.trunk: 0xFF39343C,
    SceneInk.white: 0xFF98A1AE,
    SceneInk.yellow: 0xFF806F37,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
  },
  (IslandScene.autumn, false): {
    SceneInk.sky: 0xFFFFE9CA,
    SceneInk.glow: 0xFFFFF5E3,
    SceneInk.far: 0xFFF3CC98,
    SceneInk.farther: 0xFFF8DBB3,
    SceneInk.water: 0xFFE0854A,
    SceneInk.shore: 0xFFB85F2A,
    SceneInk.gleam: 0xFFFFD9A8,
    SceneInk.hill: 0xFFC23B22,
    SceneInk.hillShade: 0xFFA93420,
    SceneInk.front: 0xFFE8651F,
    SceneInk.sun: 0xFFFFB02E,
    SceneInk.halo: 0xFFFFD98A,
    SceneInk.accent: 0xFFFFA24D,
    SceneInk.quiet: 0xFFF8E6D0,
    SceneInk.deep: 0xFFB4501F,
    SceneInk.soil: 0xFF8C4A2B,
    SceneInk.orange: 0xFFE8651F,
    SceneInk.yellow: 0xFFF2B01E,
    SceneInk.yellowDark: 0xFFE39A12,
    SceneInk.trunk: 0xFF5C3524,
    SceneInk.mist: 0xFFFFF6E8,
  },
  (IslandScene.autumn, true): {
    SceneInk.sky: 0xFF3B4759,
    SceneInk.glow: 0xFF3B4A5E,
    SceneInk.far: 0xFF595A5C,
    SceneInk.farther: 0xFF5B5F65,
    SceneInk.water: 0xFF715043,
    SceneInk.shore: 0xFF5E3E34,
    SceneInk.gleam: 0xFF807870,
    SceneInk.hill: 0xFF622C30,
    SceneInk.hillShade: 0xFF56292F,
    SceneInk.front: 0xFF8B482C,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF565D63,
    SceneInk.accent: 0xFFFFA24D,
    SceneInk.quiet: 0xFF285059,
    SceneInk.deep: 0xFF5C372F,
    SceneInk.soil: 0xFF483434,
    SceneInk.orange: 0xFF75412F,
    SceneInk.yellow: 0xFF79652E,
    SceneInk.yellowDark: 0xFF725A28,
    SceneInk.trunk: 0xFF312A31,
    SceneInk.mist: 0xFF80868F,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
  },
  (IslandScene.easter, false): {
    SceneInk.sky: 0xFFE9E1FF,
    SceneInk.glow: 0xFFF6F1FF,
    SceneInk.far: 0xFFCDBBF2,
    SceneInk.farther: 0xFFCFE9B8,
    SceneInk.water: 0xFF7ACB5A,
    SceneInk.shore: 0xFF5DB446,
    SceneInk.gleam: 0xFFA6E08A,
    SceneInk.hill: 0xFF3B9650,
    SceneInk.hillShade: 0xFF2F8046,
    SceneInk.front: 0xFF2F8046,
    SceneInk.sun: 0xFFFFC531,
    SceneInk.halo: 0xFFFFE08A,
    SceneInk.accent: 0xFFC7B5FF,
    SceneInk.quiet: 0xFFEFE9FA,
    SceneInk.deep: 0xFF7A5CD6,
    SceneInk.meadow: 0xFF57B25A,
    SceneInk.rabbit: 0xFF8A6444,
    SceneInk.white: 0xFFFFFFFF,
    SceneInk.yellow: 0xFFFFC531,
    SceneInk.egg1: 0xFFFF8FB8,
    SceneInk.egg2: 0xFFB79BFF,
    SceneInk.egg3: 0xFFFFD45C,
    SceneInk.egg4: 0xFF37C6D0,
    SceneInk.egg5: 0xFFFF9A6B,
  },
  (IslandScene.easter, true): {
    SceneInk.sky: 0xFF374664,
    SceneInk.glow: 0xFF394964,
    SceneInk.far: 0xFF4C547B,
    SceneInk.farther: 0xFF4D6467,
    SceneInk.water: 0xFF40724B,
    SceneInk.shore: 0xFF326741,
    SceneInk.gleam: 0xFF557C62,
    SceneInk.hill: 0xFF225846,
    SceneInk.hillShade: 0xFF1C4E41,
    SceneInk.front: 0xFF1F5742,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF535D6D,
    SceneInk.accent: 0xFFC7B5FF,
    SceneInk.quiet: 0xFF235267,
    SceneInk.deep: 0xFF403C86,
    SceneInk.meadow: 0xFF2F664B,
    SceneInk.rabbit: 0xFF474040,
    SceneInk.white: 0xFF98A1AE,
    SceneInk.yellow: 0xFF806F37,
    SceneInk.egg1: 0xFF805578,
    SceneInk.egg2: 0xFF5D5B9A,
    SceneInk.egg3: 0xFF80764C,
    SceneInk.egg4: 0xFF206F84,
    SceneInk.egg5: 0xFF805A53,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
  },
  (IslandScene.halloween, false): {
    SceneInk.sky: 0xFFFFCF9E,
    SceneInk.glow: 0xFFFFBD80,
    SceneInk.far: 0xFFDDBDF0,
    SceneInk.farther: 0xFFCBA2E6,
    SceneInk.water: 0xFF7B45B0,
    SceneInk.shore: 0xFF5B2A86,
    SceneInk.gleam: 0xFF9A6BCB,
    SceneInk.hill: 0xFF4B2379,
    SceneInk.hillShade: 0xFF3A1A60,
    SceneInk.front: 0xFF3A1A60,
    SceneInk.sun: 0xFFFF9A2E,
    SceneInk.halo: 0xFFFFC27A,
    SceneInk.accent: 0xFFFFA552,
    SceneInk.quiet: 0xFFF3E6F7,
    SceneInk.deep: 0xFF5B2A86,
    SceneInk.farHill: 0xFF5B2A86,
    SceneInk.branch: 0xFF2E1452,
    SceneInk.pumpkin: 0xFFFF8A1F,
    SceneInk.pumpkinShade: 0xFFE06A10,
    SceneInk.stem: 0xFF3E9A4A,
    SceneInk.bat: 0xFF5B2A86,
  },
  (IslandScene.halloween, true): {
    SceneInk.sky: 0xFF3B4250,
    SceneInk.glow: 0xFF3B3F4A,
    SceneInk.far: 0xFF52557A,
    SceneInk.farther: 0xFF4C4C76,
    SceneInk.water: 0xFF403174,
    SceneInk.shore: 0xFF312460,
    SceneInk.gleam: 0xFF4F4381,
    SceneInk.hill: 0xFF29215A,
    SceneInk.hillShade: 0xFF211D4E,
    SceneInk.front: 0xFF261C51,
    SceneInk.sun: 0xFFFFE7A3,
    SceneInk.halo: 0xFF56595C,
    SceneInk.accent: 0xFFFFA552,
    SceneInk.quiet: 0xFF285059,
    SceneInk.deep: 0xFF312460,
    SceneInk.farHill: 0xFF312460,
    SceneInk.branch: 0xFF1B1A47,
    SceneInk.pumpkin: 0xFF80522F,
    SceneInk.pumpkinShade: 0xFF714327,
    SceneInk.stem: 0xFF235A43,
    SceneInk.bat: 0xFF312460,
    SceneInk.crater: 0xFFEBCB78,
    SceneInk.star: 0xFFF5F1E6,
    SceneInk.lamp: 0xFFFFE7A3,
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
        final s = ScenePalette.of(scene, dark: dark);
        for (final ink in const [SceneInk.sky, SceneInk.glow, SceneInk.far, SceneInk.farther]) {
          at(4.5, 'text and way of the sun on ${ink.name}', s.onSky, s[ink]);
        }
        at(3, 'large name on the halo of the sun', s.onSky, s[SceneInk.halo]);
        at(3, 'quokka on its hill', AppColors.brandPaper, s[SceneInk.hill]);
        at(3, 'quokka on the shade of its hill', AppColors.brandPaper, s[SceneInk.hillShade]);
        at(3, 'paper cards on the ground of the plans', AppColors.onInk, p.seaDeep);
        at(3, 'edge of a field on a control', p.borderStrong, p.secondarySoft);
        at(3, 'edge of a field on a card', p.borderStrong, p.card);
      }
    }
  });

  test('the colours that no season touches (text 4.5, marks 3)', () {
    for (final (least, what, a, b) in const [
      (4.5, 'access: name and texts', AppColors.brandPaper, AppColors.brandDeep),
      (4.5, 'access: log in', AppColors.ink, AppColors.brandPaper),
      (4.5, 'command in the accent block', AppColors.onInk, AppColors.ink),
      (3.0, 'access: far island', AppColors.brandPaper, AppColors.brandFar),
    ]) {
      expect(_contrast(a, b), greaterThanOrEqualTo(least), reason: what);
    }
    expect(_contrast(AppColors.ink, AppPalette.light.sun), greaterThanOrEqualTo(4.5));
  });

  test('the south keeps the sky of its season and the accent of the holiday', () {
    for (final dark in [false, true]) {
      for (final (scene, season, holiday) in const [
        (IslandScene.christmasInSummer, IslandScene.base, IslandScene.christmas),
        (IslandScene.easterInAutumn, IslandScene.autumn, IslandScene.easter),
        (IslandScene.halloweenInSpring, IslandScene.spring, IslandScene.halloween),
      ]) {
        final mine = ScenePalette.of(scene, dark: dark);
        for (final ink in const [SceneInk.sky, SceneInk.water, SceneInk.hill, SceneInk.front]) {
          expect(mine[ink], ScenePalette.of(season, dark: dark)[ink]);
        }
        for (final ink in const [SceneInk.accent, SceneInk.quiet, SceneInk.deep]) {
          expect(mine[ink], ScenePalette.of(holiday, dark: dark)[ink]);
        }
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
