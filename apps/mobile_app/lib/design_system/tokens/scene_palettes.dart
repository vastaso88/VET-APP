import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The places the island travels to. The date and the app's country choose one
/// (island/island_scene_calendar.dart).
enum IslandScene {
  /// The neutral island: also the summer of both hemispheres.
  base,
  spring,
  autumn,
  winter,
  christmas,

  /// Christmas where December is summer: the neutral island with its houses lit.
  christmasInSummer,
  newYear,

  /// New Year where December is summer: the lanterns on the neutral island.
  newYearInSummer,
  easter,

  /// Easter where April is autumn: painted eggs under the maples.
  easterInAutumn,
  halloween,

  /// Halloween where October is spring: pumpkins under the blossoms.
  halloweenInSpring,

  /// The birthday of one of the owner's animals, the same in both hemispheres.
  birthday;

  /// Fir trees and snow.
  bool get isSnowy => this == winter || this == christmas;
}

/// The colours a landscape is drawn with (names of the designer's table).
enum SceneInk {
  sky, glow, far, farther, water, shore, gleam, hill, hillShade, front, sun, halo,
  accent, quiet, deep, // blocks and fills of the interface
  white, red, lamp, cloud, // island
  snow, snowShade, trunk, // winter
  wallRed, wallBrown, wallBlue, light, door, flake, // Christmas
  lightOrange, wire, star, crater, // New Year
  blossom, blossomLight, yellow, // spring
  orange, yellowDark, soil, mist, // autumn
  meadow, rabbit, egg1, egg2, egg3, egg4, egg5, // Easter
  farHill, branch, pumpkin, pumpkinShade, stem, bat, // Halloween
  partyPink, partyYellow, partyBlue, partyGreen, cake, cream, // birthday
}

/// The colours of what the quokka wears on the holidays.
abstract final class AppSceneColors {
  static const hatRed = Color(0xFFE5372C);
  static const hatWhite = Color(0xFFFFFFFF);
  static const hatGold = Color(0xFFFFD166);
  static const hatCoral = Color(0xFFFF8473);
  static const hatYellow = Color(0xFFFFC531);
  static const hatOrange = Color(0xFFFF8A1F);
  static const hatViolet = Color(0xFF2E1452);
}

/// One scene, by day or in the dark theme. By night the same scene goes down
/// towards deep blue and only lights and accent stay as they are: worked out
/// from the day, never written twice. The values are checked against the
/// designer's source in test/design_system/scene_palettes_test.dart.
@immutable
class ScenePalette {
  const ScenePalette._(this.scene, this._inks, {required this.dark, required this.night});

  final IslandScene scene;

  /// Of the dark theme.
  final bool dark;

  /// The sky is dark: also New Year in the light theme.
  final bool night;

  final Map<SceneInk, Color> _inks;

  Color operator [](SceneInk ink) {
    assert(_inks.containsKey(ink), 'The scene ${scene.name} has no colour for ${ink.name}');
    return _inks[ink] ?? _inks[SceneInk.accent]!;
  }

  Color get sky => this[SceneInk.sky];
  Color get accent => this[SceneInk.accent];
  Color get quiet => this[SceneInk.quiet];
  Color get deep => this[SceneInk.deep];

  /// Text and marks over the sky.
  Color get onSky => night ? _paper : _petrol;

  static final _made = <(IslandScene, bool), ScenePalette>{};

  static ScenePalette of(IslandScene scene, {required bool dark}) =>
      _made[(scene, dark)] ??= _make(scene, dark);

  static ScenePalette _make(IslandScene scene, bool dark) {
    var night = scene == IslandScene.newYear || scene == IslandScene.newYearInSummer;
    final inks = Map<SceneInk, Color>.of(switch (scene) {
      IslandScene.base => _base,
      IslandScene.winter => _winter,
      IslandScene.christmas => _christmas,
      IslandScene.christmasInSummer => {
          ..._base,
          ..._holidayOf(_christmas),
          SceneInk.light: _christmas[SceneInk.light]!,
          SceneInk.door: _christmas[SceneInk.door]!,
        },
      IslandScene.newYear => _newYear,
      IslandScene.newYearInSummer => {
          ..._newYear,
          SceneInk.lamp: _moon,
          for (final ink in const [SceneInk.white, SceneInk.red])
            ink: _mix(_base[ink]!, _deepBlue, _nightFall(ink)),
        },
      IslandScene.spring => _spring,
      IslandScene.autumn => _autumn,
      IslandScene.easter => _easter,
      IslandScene.easterInAutumn => {
          ..._autumn,
          ..._holidayOf(_easter),
          for (final ink in const [
            SceneInk.white, SceneInk.egg1, SceneInk.egg2, SceneInk.egg3, SceneInk.egg4, SceneInk.egg5,
          ])
            ink: _easter[ink]!,
        },
      IslandScene.halloween => _halloween,
      IslandScene.halloweenInSpring => {
          ..._spring,
          ..._holidayOf(_halloween),
          for (final ink in const [
            SceneInk.branch, SceneInk.pumpkin, SceneInk.pumpkinShade, SceneInk.stem, SceneInk.bat,
          ])
            ink: _halloween[ink]!,
        },
      IslandScene.birthday => _birthday,
    });
    if (dark && !night) {
      for (final MapEntry(key: ink, value: color) in inks.entries.toList()) {
        final fall = _nightFall(ink);
        if (fall > 0) inks[ink] = _mix(color, _deepBlue, fall);
      }
      inks[SceneInk.sun] = _moon;
      inks[SceneInk.halo] = _mix(inks[SceneInk.sky]!, _moon, 0.14);
      inks[SceneInk.crater] = _craters;
      inks[SceneInk.star] = _paper;
      inks[SceneInk.lamp] = _moon;
      night = true;
    }
    if (dark) inks[SceneInk.quiet] = _mix(_nightControl, inks[SceneInk.accent]!, 0.08);
    return ScenePalette._(scene, Map.unmodifiable(inks), dark: dark, night: night);
  }

  /// What a holiday keeps of its own on the season of the south.
  static Map<SceneInk, Color> _holidayOf(Map<SceneInk, Color> inks) => {
        for (final ink in const [SceneInk.accent, SceneInk.quiet, SceneInk.deep]) ink: inks[ink]!,
      };

  /// How far towards the night a colour goes; 0 for lights and accent.
  static double _nightFall(SceneInk ink) => switch (ink) {
        SceneInk.light ||
        SceneInk.lightOrange ||
        SceneInk.accent ||
        SceneInk.sun ||
        SceneInk.star ||
        SceneInk.crater =>
          0,
        SceneInk.sky || SceneInk.glow => 0.80,
        SceneInk.far || SceneInk.farther => 0.66,
        SceneInk.snow ||
        SceneInk.snowShade ||
        SceneInk.front ||
        SceneInk.white ||
        SceneInk.flake ||
        SceneInk.cloud =>
          0.42,
        _ => 0.52,
      };

  static Color _mix(Color a, Color b, double amount) => Color.from(
        alpha: 1,
        red: ((a.r + (b.r - a.r) * amount) * 255).round() / 255,
        green: ((a.g + (b.g - a.g) * amount) * 255).round() / 255,
        blue: ((a.b + (b.b - a.b) * amount) * 255).round() / 255,
      );

  static const _petrol = Color(0xFF0E3B47);
  static const _paper = Color(0xFFF5F1E6);
  static const _deepBlue = Color(0xFF0A1F3D);
  static const _moon = Color(0xFFFFE7A3);
  static const _craters = Color(0xFFEBCB78);
  static const _nightControl = Color(0xFF15495A);

  static const _base = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFCFF3F4),
    SceneInk.glow: Color(0xFFE4FAF7),
    SceneInk.far: Color(0xFFB4E6EA),
    SceneInk.farther: Color(0xFFB4E6EA),
    SceneInk.water: Color(0xFF1FBFCF),
    SceneInk.shore: Color(0xFF0A8FA6),
    SceneInk.gleam: Color(0xFFBDF1F4),
    SceneInk.hill: Color(0xFF2A9058),
    SceneInk.hillShade: Color(0xFF1E7A4A),
    SceneInk.front: Color(0xFFFFE2A6),
    SceneInk.sun: Color(0xFFFFC531),
    SceneInk.halo: Color(0xFFFFE9A6),
    SceneInk.accent: Color(0xFF1FBFCF),
    SceneInk.quiet: Color(0xFFEFE4CB),
    SceneInk.deep: Color(0xFF0A9AAD),
    SceneInk.white: Color(0xFFFFFDF8),
    SceneInk.red: Color(0xFFE5372C),
    SceneInk.lamp: Color(0xFF0E3B47),
    SceneInk.cloud: Color(0xFFFFFFFF),
  };

  static const _winter = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFFFDDE6),
    SceneInk.glow: Color(0xFFFFEEDB),
    SceneInk.far: Color(0xFFF6F1F8),
    SceneInk.farther: Color(0xFFE9DDF0),
    SceneInk.water: Color(0xFFA9DCF5),
    SceneInk.shore: Color(0xFF7FBEE3),
    SceneInk.gleam: Color(0xFFFFFFFF),
    SceneInk.hill: Color(0xFF1F5D57),
    SceneInk.hillShade: Color(0xFF174A45),
    SceneInk.front: Color(0xFFFFFFFF),
    SceneInk.sun: Color(0xFFFFDD7A),
    SceneInk.halo: Color(0xFFFFF1C4),
    SceneInk.accent: Color(0xFF9AD4F7),
    SceneInk.quiet: Color(0xFFE6F0F8),
    SceneInk.deep: Color(0xFF3D8FC4),
    SceneInk.snow: Color(0xFFFFFFFF),
    SceneInk.snowShade: Color(0xFFD5E4F4),
    SceneInk.trunk: Color(0xFF5C4636),
  };

  static const _christmas = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFB9DAEE),
    SceneInk.glow: Color(0xFFD3E8F5),
    SceneInk.far: Color(0xFFEAF3FA),
    SceneInk.farther: Color(0xFFD6E7F4),
    SceneInk.water: Color(0xFFC6DFF2),
    SceneInk.shore: Color(0xFF9DC3E0),
    SceneInk.gleam: Color(0xFFFFFFFF),
    SceneInk.hill: Color(0xFF17604A),
    SceneInk.hillShade: Color(0xFF104A39),
    SceneInk.front: Color(0xFFFFFFFF),
    SceneInk.sun: Color(0xFFFFE08A),
    SceneInk.halo: Color(0xFFFFF3C9),
    SceneInk.accent: Color(0xFFFF8473),
    SceneInk.quiet: Color(0xFFFBE8E3),
    SceneInk.deep: Color(0xFF17604A),
    SceneInk.snow: Color(0xFFFFFFFF),
    SceneInk.snowShade: Color(0xFFC9DEEF),
    SceneInk.trunk: Color(0xFF5C4636),
    SceneInk.wallRed: Color(0xFFC8402F),
    SceneInk.wallBrown: Color(0xFF8C4A2B),
    SceneInk.wallBlue: Color(0xFF2A7F8C),
    SceneInk.light: Color(0xFFFFD45C),
    SceneInk.door: Color(0xFF5C3524),
    SceneInk.flake: Color(0xFFFFFFFF),
  };

  static const _newYear = <SceneInk, Color>{
    SceneInk.sky: Color(0xFF172A54),
    SceneInk.glow: Color(0xFF1C3363),
    SceneInk.far: Color(0xFF22407A),
    SceneInk.farther: Color(0xFF1C3566),
    SceneInk.water: Color(0xFF0F1F45),
    SceneInk.shore: Color(0xFF3B5DA8),
    SceneInk.gleam: Color(0xFF5F7FC4),
    SceneInk.hill: Color(0xFF0B1736),
    SceneInk.hillShade: Color(0xFF132450),
    SceneInk.front: Color(0xFF1B2F5E),
    SceneInk.sun: Color(0xFFFFE7A3),
    SceneInk.halo: Color(0xFF2A4279),
    SceneInk.accent: Color(0xFFFFD166),
    SceneInk.quiet: Color(0xFFF4ECD6),
    SceneInk.deep: Color(0xFF172A54),
    SceneInk.light: Color(0xFFFFE08A),
    SceneInk.lightOrange: Color(0xFFFF9F43),
    SceneInk.wire: Color(0xFF7C8FC0),
    SceneInk.star: Color(0xFFF5F1E6),
    SceneInk.crater: Color(0xFFEBCB78),
  };

  static const _spring = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFD8F1FF),
    SceneInk.glow: Color(0xFFFFE6EF),
    SceneInk.far: Color(0xFFC6E9C2),
    SceneInk.farther: Color(0xFFDDF3D6),
    SceneInk.water: Color(0xFF6EC3F0),
    SceneInk.shore: Color(0xFF3F9BD0),
    SceneInk.gleam: Color(0xFFD9F1FF),
    SceneInk.hill: Color(0xFF3B9650),
    SceneInk.hillShade: Color(0xFF2F8046),
    SceneInk.front: Color(0xFF2F8046),
    SceneInk.sun: Color(0xFFFFCB3D),
    SceneInk.halo: Color(0xFFFFEDB0),
    SceneInk.accent: Color(0xFFFF9EC0),
    SceneInk.quiet: Color(0xFFFBE8EE),
    SceneInk.deep: Color(0xFFD9548A),
    SceneInk.blossom: Color(0xFFFF8FB8),
    SceneInk.blossomLight: Color(0xFFFFC4DA),
    SceneInk.trunk: Color(0xFF6B4A3A),
    SceneInk.white: Color(0xFFFFFFFF),
    SceneInk.yellow: Color(0xFFFFC531),
  };

  static const _autumn = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFFFE9CA),
    SceneInk.glow: Color(0xFFFFF5E3),
    SceneInk.far: Color(0xFFF3CC98),
    SceneInk.farther: Color(0xFFF8DBB3),
    SceneInk.water: Color(0xFFE0854A),
    SceneInk.shore: Color(0xFFB85F2A),
    SceneInk.gleam: Color(0xFFFFD9A8),
    SceneInk.hill: Color(0xFFC23B22),
    SceneInk.hillShade: Color(0xFFA93420),
    SceneInk.front: Color(0xFFE8651F),
    SceneInk.sun: Color(0xFFFFB02E),
    SceneInk.halo: Color(0xFFFFD98A),
    SceneInk.accent: Color(0xFFFFA24D),
    SceneInk.quiet: Color(0xFFF8E6D0),
    SceneInk.deep: Color(0xFFB4501F),
    SceneInk.soil: Color(0xFF8C4A2B),
    SceneInk.orange: Color(0xFFE8651F),
    SceneInk.yellow: Color(0xFFF2B01E),
    SceneInk.yellowDark: Color(0xFFE39A12),
    SceneInk.trunk: Color(0xFF5C3524),
    SceneInk.mist: Color(0xFFFFF6E8),
  };

  static const _easter = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFE9E1FF),
    SceneInk.glow: Color(0xFFF6F1FF),
    SceneInk.far: Color(0xFFCDBBF2),
    SceneInk.farther: Color(0xFFCFE9B8),
    SceneInk.water: Color(0xFF7ACB5A),
    SceneInk.shore: Color(0xFF5DB446),
    SceneInk.gleam: Color(0xFFA6E08A),
    SceneInk.hill: Color(0xFF3B9650),
    SceneInk.hillShade: Color(0xFF2F8046),
    SceneInk.front: Color(0xFF2F8046),
    SceneInk.sun: Color(0xFFFFC531),
    SceneInk.halo: Color(0xFFFFE08A),
    SceneInk.accent: Color(0xFFC7B5FF),
    SceneInk.quiet: Color(0xFFEFE9FA),
    SceneInk.deep: Color(0xFF7A5CD6),
    SceneInk.meadow: Color(0xFF57B25A),
    SceneInk.rabbit: Color(0xFF8A6444),
    SceneInk.white: Color(0xFFFFFFFF),
    SceneInk.yellow: Color(0xFFFFC531),
    SceneInk.egg1: Color(0xFFFF8FB8),
    SceneInk.egg2: Color(0xFFB79BFF),
    SceneInk.egg3: Color(0xFFFFD45C),
    SceneInk.egg4: Color(0xFF37C6D0),
    SceneInk.egg5: Color(0xFFFF9A6B),
  };

  static const _birthday = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFFFDFEA),
    SceneInk.glow: Color(0xFFFFF1D9),
    SceneInk.far: Color(0xFFE6D6FA),
    SceneInk.farther: Color(0xFFF6D3EC),
    SceneInk.water: Color(0xFF4CC9DB),
    SceneInk.shore: Color(0xFF1C9DB4),
    SceneInk.gleam: Color(0xFFD3F5F8),
    SceneInk.hill: Color(0xFF7446BD),
    SceneInk.hillShade: Color(0xFF6036A6),
    SceneInk.front: Color(0xFFFFE2A6),
    SceneInk.sun: Color(0xFFFFC531),
    SceneInk.halo: Color(0xFFFFE9A6),
    SceneInk.accent: Color(0xFF6FDDC4),
    SceneInk.quiet: Color(0xFFE6F2EC),
    SceneInk.deep: Color(0xFF6036A6),
    SceneInk.white: Color(0xFFFFFDF8),
    SceneInk.light: Color(0xFFFFE08A),
    SceneInk.lightOrange: Color(0xFFFF9F43),
    SceneInk.wire: Color(0xFFB49BE0),
    SceneInk.partyPink: Color(0xFFFF6F9F),
    SceneInk.partyYellow: Color(0xFFFFB91F),
    SceneInk.partyBlue: Color(0xFF2FA9E8),
    SceneInk.partyGreen: Color(0xFF35BE8C),
    SceneInk.cake: Color(0xFFB4713F),
    SceneInk.cream: Color(0xFFFFF3E2),
  };

  static const _halloween = <SceneInk, Color>{
    SceneInk.sky: Color(0xFFFFCF9E),
    SceneInk.glow: Color(0xFFFFBD80),
    SceneInk.far: Color(0xFFDDBDF0),
    SceneInk.farther: Color(0xFFCBA2E6),
    SceneInk.water: Color(0xFF7B45B0),
    SceneInk.shore: Color(0xFF5B2A86),
    SceneInk.gleam: Color(0xFF9A6BCB),
    SceneInk.hill: Color(0xFF4B2379),
    SceneInk.hillShade: Color(0xFF3A1A60),
    SceneInk.front: Color(0xFF3A1A60),
    SceneInk.sun: Color(0xFFFF9A2E),
    SceneInk.halo: Color(0xFFFFC27A),
    SceneInk.accent: Color(0xFFFFA552),
    SceneInk.quiet: Color(0xFFF3E6F7),
    SceneInk.deep: Color(0xFF5B2A86),
    SceneInk.farHill: Color(0xFF5B2A86),
    SceneInk.branch: Color(0xFF2E1452),
    SceneInk.pumpkin: Color(0xFFFF8A1F),
    SceneInk.pumpkinShade: Color(0xFFE06A10),
    SceneInk.stem: Color(0xFF3E9A4A),
    SceneInk.bat: Color(0xFF5B2A86),
  };
}

/// The birthday wish written on the sky of [IslandScene.birthday]: colours its letters can
/// be read in (3 to 1, they are large), with one strip of light that runs over them.
List<Color> birthdayWishColors({required bool dark}) {
  if (dark) {
    const gold = Color(0xFFFFD166), pink = Color(0xFFFFA9C6), light = Color(0xFFFFFFFF);
    return const [gold, pink, gold, light, gold, pink, gold];
  }
  const violet = Color(0xFF6036A6), pink = Color(0xFFC21F66), light = Color(0xFFFFB91F);
  return const [violet, pink, violet, light, violet, pink, violet];
}
