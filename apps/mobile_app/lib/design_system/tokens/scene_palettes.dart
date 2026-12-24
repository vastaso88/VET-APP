import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The places the island travels to. The date and the app's country choose one
/// (island/island_scene_calendar.dart).
enum IslandScene {
  /// The neutral island: also what every date without a scene of its own gets,
  /// and the summer of the southern hemisphere.
  base,
  winter,
  christmas,

  /// Christmas where December is summer: the neutral island with its houses lit.
  christmasInSummer,
  newYear;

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
}

/// The colours of the holiday hats of the quokka.
abstract final class AppSceneColors {
  static const hatRed = Color(0xFFE5372C);
  static const hatWhite = Color(0xFFFFFFFF);
  static const hatGold = Color(0xFFFFD166);
  static const hatCoral = Color(0xFFFF8473);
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

  Color operator [](SceneInk ink) => _inks[ink] ?? _inks[SceneInk.accent]!;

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
    var night = scene == IslandScene.newYear;
    final inks = Map<SceneInk, Color>.of(switch (scene) {
      IslandScene.base => _base,
      IslandScene.winter => _winter,
      IslandScene.christmas => _christmas,
      IslandScene.christmasInSummer => {
          ..._base,
          SceneInk.accent: _christmas[SceneInk.accent]!,
          SceneInk.quiet: _christmas[SceneInk.quiet]!,
          SceneInk.deep: _christmas[SceneInk.deep]!,
          SceneInk.light: _christmas[SceneInk.light]!,
          SceneInk.door: _christmas[SceneInk.door]!,
        },
      IslandScene.newYear => _newYear,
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
}
