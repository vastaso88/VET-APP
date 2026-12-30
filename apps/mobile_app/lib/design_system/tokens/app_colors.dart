import 'package:flutter/material.dart';

import 'scene_palettes.dart';

export 'scene_palettes.dart' show AppSceneColors, IslandScene, SceneInk, ScenePalette;

/// Every colour of the app lives here and nowhere else (a test fails when a
/// page writes `Color(0x...)` or `Colors.white` itself), arranged by the 60/30/10
/// rule of colour:
///
/// * 60% NEUTRAL - the warm paper the screens are made of: [background],
///   [surface], [surfaceElevated], their borders and the three text greys.
/// * 30% SECONDARY - sage, the colour of structure: soft panels, chips that are
///   not selected, the navigation indicator, section headers, quiet icons.
/// * 10% ACCENT - petrol teal, only where the owner must act or look: primary
///   buttons, the selected tab or chip, links, focus, the current step.
///
/// Status colours (success, warning, danger, info), the colours that tell the
/// radar categories apart and the colour a pet picks for itself are not part of
/// the 60/30/10: they carry meaning and keep their own hue. Over photos, maps
/// and video the `onMedia`/`scrim` family is used instead of black and white.
/// Contrast is checked by scripts/design/contrast_check.py (WCAG AA).
///
/// The app follows the phone's light or dark setting: the colours that change
/// with it are read through [AppColors] from the [AppPalette] in use, never
/// from [AppPalette.light] directly (test/theme/dark_theme_test.dart). The
/// brand ground of the opening screen and the colours over photos and maps are
/// the same in both themes.
class AppColors {
  static AppPalette _palette = AppPalette.light;
  static ScenePalette? _scene;

  /// The palette in use. Set by the app from the phone's setting
  /// (lib/app/app.dart); every widget is rebuilt when it changes.
  static AppPalette get palette => _palette;

  static bool get isDark => _palette.brightness == Brightness.dark;

  /// The landscape of the season in use (the neutral island when none was set).
  static ScenePalette get scene =>
      _scene ??= ScenePalette.of(IslandScene.base, dark: isDark);

  static void use(AppPalette palette, {ScenePalette? scene}) {
    _scene = scene;
    _palette = scene == null ? palette : palette.inScene(scene);
  }

  static AppPalette paletteFor(Brightness brightness) =>
      brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;

  // --- Brand ground of the opening screen (same as the native splash) -----
  // The same in both themes: the quokka is always paper on petrol.
  static const brandDeep = Color(0xFF0E3B47);
  static const brandPaper = Color(0xFFF7F5F0);

  /// The far island seen against the petrol of the opening page.
  static const brandFar = Color(0xFF17515F);

  /// Home's petrol header band: the brand petrol on the light theme; on the
  /// dark theme's near-black ground that petrol stands out only 1.38 to 1, so
  /// there it is lifted to #1B5566 (2.0 to 1; paper text on it 7.6 to 1).
  static Color get brandBand => isDark ? const Color(0xFF1B5566) : brandDeep;

  // --- 60% neutral ---------------------------------------------------------
  static Color get background => _palette.background;
  static Color get backgroundDeep => _palette.backgroundDeep;
  static Color get surface => _palette.surface;
  static Color get surfaceElevated => _palette.surfaceElevated;

  /// Hairlines and panels nobody has to find (a separator, a card that is
  /// only read). Never the edge of a field or of something to tap.
  static Color get border => _palette.border;

  /// The edge of what is written in or tapped: fields, pills that are not
  /// chosen, cards that open, outlined buttons. At least 3 to 1 (WCAG 1.4.11)
  /// on every ground of the app, soft panels included.
  static Color get borderStrong => _palette.borderStrong;
  static Color get text => _palette.text;
  static Color get secondaryText => _palette.secondaryText;
  static Color get mutedText => _palette.mutedText;

  /// The ground of a block that is only a container ([AppCard]): between the
  /// page and the quiet fill of the controls, told apart by colour, not by a line.
  static Color get card => _palette.card;

  // --- the island: these follow the season (scene_palettes.dart) ------------
  /// The one block that matters on a page (what comes next); its text is [ink].
  static Color get sea => _palette.sea;

  /// The ground under the plans, marks and dots.
  static Color get seaDeep => _palette.seaDeep;

  /// Sky of the headers, and the text on it.
  static Color get sky => _palette.sky;
  static Color get onSky => _palette.onSky;

  /// Today, the current tab, the sun. Its text is [ink]. Never changes with the season.
  static Color get sun => _palette.sun;

  /// Text and marks on [sea], [sun] and the grounds of the animals, in both themes.
  static const ink = Color(0xFF0E3B47);

  /// Text and marks on a fill of [ink] (the command inside the accent block).
  static const onInk = Color(0xFFFFFCF5);

  // --- 30% secondary: sage -------------------------------------------------
  static Color get secondary => _palette.secondary;
  static Color get secondarySoft => _palette.secondarySoft;
  static Color get secondaryMid => _palette.secondaryMid;
  static Color get secondaryStrong => _palette.secondaryStrong;

  // --- 10% accent: petrol teal --------------------------------------------
  static Color get primary => _palette.primary;
  static Color get primarySoft => _palette.primarySoft;

  /// Text and icons on [primary] and on the full status colours: paper in the
  /// light theme, deep petrol ink in the dark one (where [primary] is light).
  static Color get onPrimary => _palette.onPrimary;

  /// Text and marks on the grounds that invert with the theme (a chart's
  /// tooltip on [primary], a snack bar): white in the light theme, the deep
  /// ink of [onPrimary] in the dark one, where those grounds are light.
  static Color get onInverse => _palette.onInverse;

  // --- status (meaning, outside the 60/30/10) -------------------------------
  static Color get success => _palette.success;
  static Color get successStrong => _palette.successStrong;
  static Color get successSoft => _palette.successSoft;
  static Color get warning => _palette.warning;
  static Color get warningStrong => _palette.warningStrong;
  static Color get warningSoft => _palette.warningSoft;

  /// A mark drawn on a [warning] fill (the "?" of a place not yet confirmed).
  static Color get onWarning => _palette.onWarning;
  static Color get danger => _palette.danger;
  static Color get dangerStrong => _palette.dangerStrong;
  static Color get dangerSoft => _palette.dangerSoft;
  static Color get info => _palette.info;
  static Color get infoStrong => _palette.infoStrong;
  static Color get infoSoft => _palette.infoSoft;

  // --- over photos, maps and video (the same in both themes) ----------------
  static const onMedia = Color(0xFFFFFFFF);
  static const onMediaMuted = Color(0xB3FFFFFF);
  static const onMediaSoft = Color(0x61FFFFFF);
  static const onMediaFaint = Color(0x3DFFFFFF);
  static const mediaBackground = Color(0xFF000000);
  static const scrim = Color(0x8A000000);
  static const scrimSoft = Color(0x59000000);
  static const scrimLight = Color(0x26000000);

  /// What is drawn on the map tiles (markers, routes, the circle of the
  /// search), which stay light in both themes: always the light palette.
  static const map = AppPalette.light;

  // --- shadows ---------------------------------------------------------------
  static Color get shadow => _palette.shadow;
  static Color get shadowSoft => _palette.shadowSoft;
  static Color get shadowStrong => _palette.shadowStrong;
}

/// The colours that change with the theme, one set for the light theme and
/// one for the dark one. Names and roles are those of [AppColors].
@immutable
class AppPalette {
  const AppPalette._({
    required this.brightness,
    required this.background,
    required this.backgroundDeep,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.secondaryText,
    required this.mutedText,
    required this.secondary,
    required this.secondarySoft,
    required this.secondaryMid,
    required this.secondaryStrong,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.onInverse,
    required this.success,
    required this.successStrong,
    required this.successSoft,
    required this.warning,
    required this.warningStrong,
    required this.warningSoft,
    required this.onWarning,
    required this.danger,
    required this.dangerStrong,
    required this.dangerSoft,
    required this.info,
    required this.infoStrong,
    required this.infoSoft,
    required this.shadow,
    required this.shadowSoft,
    required this.shadowStrong,
    required this.card,
    required this.sea,
    required this.seaDeep,
    required this.sky,
    required this.onSky,
    required this.sun,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundDeep;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color secondaryText;
  final Color mutedText;
  final Color secondary;
  final Color secondarySoft;
  final Color secondaryMid;
  final Color secondaryStrong;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color onInverse;
  final Color success;
  final Color successStrong;
  final Color successSoft;
  final Color warning;
  final Color warningStrong;
  final Color warningSoft;
  final Color onWarning;
  final Color danger;
  final Color dangerStrong;
  final Color dangerSoft;
  final Color info;
  final Color infoStrong;
  final Color infoSoft;
  final Color shadow;
  final Color shadowSoft;
  final Color shadowStrong;
  final Color card;
  final Color sea;
  final Color seaDeep;
  final Color sky;
  final Color onSky;
  final Color sun;

  /// The same palette with the colours that travel with the scene of the season
  /// (scene_palettes.dart): the quiet fills, the accent block, sky and deep sea.
  /// Text, petrol, status colours and the yellow of today never change.
  AppPalette inScene(ScenePalette scene) => AppPalette._(
        brightness: brightness,
        background: background,
        backgroundDeep: backgroundDeep,
        surface: surface,
        surfaceElevated: surfaceElevated,
        border: border,
        borderStrong: borderStrong,
        text: text,
        secondaryText: secondaryText,
        mutedText: mutedText,
        secondary: secondary,
        secondarySoft: scene.quiet,
        secondaryMid: secondaryMid,
        secondaryStrong: secondaryStrong,
        primary: primary,
        primarySoft: primarySoft,
        onPrimary: onPrimary,
        onInverse: onInverse,
        success: success,
        successStrong: successStrong,
        successSoft: successSoft,
        warning: warning,
        warningStrong: warningStrong,
        warningSoft: warningSoft,
        onWarning: onWarning,
        danger: danger,
        dangerStrong: dangerStrong,
        dangerSoft: dangerSoft,
        info: info,
        infoStrong: infoStrong,
        infoSoft: infoSoft,
        shadow: shadow,
        shadowSoft: shadowSoft,
        shadowStrong: shadowStrong,
        card: Color.lerp(background, scene.quiet, 0.55)!,
        sea: scene.accent,
        seaDeep: scene.deep,
        sky: scene.sky,
        onSky: scene.onSky,
        sun: sun,
      );

  /// «Isola» by day: warm paper, wet sand, sea and petrol (the neutral scene).
  static const light = AppPalette._(
    brightness: Brightness.light,
    background: Color(0xFFFFFCF5),
    backgroundDeep: Color(0xFFF7F0E1),
    surface: Color(0xFFFFFCF5),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFE6DDC8),
    borderStrong: Color(0xFF4F7480),
    text: Color(0xFF0E3B47),
    secondaryText: Color(0xFF44626B),
    mutedText: Color(0xFF44626B),
    secondary: Color(0xFF0A7C80),
    secondarySoft: Color(0xFFEFE4CB),
    secondaryMid: Color(0xFFDCCDA8),
    secondaryStrong: Color(0xFF0B5466),
    primary: Color(0xFF0E3B47),
    primarySoft: Color(0xFFCDEFEC),
    onPrimary: Color(0xFFFFFCF5),
    onInverse: Color(0xFFFFFFFF),
    success: Color(0xFF4A8F73),
    successStrong: Color(0xFF2F6F55),
    successSoft: Color(0xFFE2F0EA),
    warning: Color(0xFFB8791C),
    warningStrong: Color(0xFF7A5416),
    warningSoft: Color(0xFFF8EBD4),
    onWarning: Color(0xFF0E3B47),
    danger: Color(0xFFB32A1A),
    dangerStrong: Color(0xFF8E2F27),
    dangerSoft: Color(0xFFF8E3DE),
    info: Color(0xFF5C8194),
    infoStrong: Color(0xFF3F6275),
    infoSoft: Color(0xFFE3EDF2),
    shadow: Color(0x1A6D5E4C),
    shadowSoft: Color(0x0F6D5E4C),
    shadowStrong: Color(0x266D5E4C),
    card: Color(0xFFF7F0E1),
    sea: Color(0xFF1FBFCF),
    seaDeep: Color(0xFF0A9AAD),
    sky: Color(0xFFCFF3F4),
    onSky: Color(0xFF0E3B47),
    sun: Color(0xFFFFC531),
  );

  /// «Isola» at night: the same roles on deep petrol. The accent of what is chosen
  /// is paper with petrol ink.
  static const dark = AppPalette._(
    brightness: Brightness.dark,
    background: Color(0xFF06222B),
    backgroundDeep: Color(0xFF041A21),
    surface: Color(0xFF0B2C37),
    surfaceElevated: Color(0xFF0F3642),
    border: Color(0xFF1D4956),
    borderStrong: Color(0xFF8FB0B8),
    text: Color(0xFFF5F1E6),
    secondaryText: Color(0xFFA9C4CB),
    mutedText: Color(0xFFA9C4CB),
    secondary: Color(0xFF4FD8E3),
    secondarySoft: Color(0xFF165263),
    secondaryMid: Color(0xFF2A6B7D),
    secondaryStrong: Color(0xFFBFE6EA),
    primary: Color(0xFFF5F1E6),
    primarySoft: Color(0xFF124652),
    onPrimary: Color(0xFF0E3B47),
    onInverse: Color(0xFF0E3B47),
    success: Color(0xFF6CC39C),
    successStrong: Color(0xFFA8DCC2),
    successSoft: Color(0xFF1C3A2E),
    warning: Color(0xFFE0A04A),
    warningStrong: Color(0xFFEFC98A),
    warningSoft: Color(0xFF3D2E17),
    onWarning: Color(0xFF0E3B47),
    danger: Color(0xFFFF8E7E),
    dangerStrong: Color(0xFFF2B0A8),
    dangerSoft: Color(0xFF43241F),
    info: Color(0xFF8DB4C8),
    infoStrong: Color(0xFFB4D2E2),
    infoSoft: Color(0xFF1F3540),
    shadow: Color(0x40000000),
    shadowSoft: Color(0x26000000),
    shadowStrong: Color(0x59000000),
    card: Color(0xFF0E3A47),
    sea: Color(0xFF1FBFCF),
    seaDeep: Color(0xFF0A5A73),
    sky: Color(0xFF314961),
    onSky: Color(0xFFF5F1E6),
    sun: Color(0xFFFFE7A3),
  );
}

/// What tells the kinds of place of the radar ("Vicino a me") apart. They keep
/// their own hues on purpose and stay clear of the accent teal and the sage.
/// The constants are the light-theme values, also used for the markers on the
/// map (light tiles in both themes, white icon on top). On the app's own
/// grounds use [shown]: in the dark theme it gives the same hue, lighter.
class AppCategoryColors {
  static const veterinary = Color(0xFFB3261E);
  static const shop = Color(0xFF8A5A00);
  static const dogPark = Color(0xFF3F8F2A);
  static const shelter = Color(0xFF3949AB);
  static const association = Color(0xFFD2640C);
  static const grooming = Color(0xFF7B4FA3);
  static const hotel = Color(0xFF1F6FA5);
  static const school = Color(0xFF7C7A0B);
  static const petSitting = Color(0xFFAD1457);
  static const breeder = Color(0xFF6D4C41);
  static const other = Color(0xFF546E7A);

  /// Dark-theme value of each category colour: the smallest lift of its
  /// lightness that reaches 3 to 1 on every dark ground (icons, WCAG 1.4.11).
  static final onDark = <Color, Color>{
    veterinary: Color(0xFFE87D77),
    shop: Color(0xFFD78C00),
    dogPark: Color(0xFF4DB134),
    shelter: Color(0xFF8E99DA),
    association: Color(0xFFF27C1D),
    grooming: Color(0xFFAE90C9),
    hotel: Color(0xFF4EA4DE),
    school: Color(0xFFA4A20E),
    petSitting: Color(0xFFEF73A9),
    breeder: Color(0xFFB89488),
    other: Color(0xFF87A0AC),
  };

  /// [color] as drawn on the app's grounds in the theme in use.
  static Color shown(Color color) => AppColors.isDark ? onDark[color] ?? color : color;
}

/// The grounds of the full-width bands (the activities, the animals). Bright by
/// day with [AppColors.ink] on them; in the dark theme they go down towards the
/// same hue, deep, and the text is paper.
abstract final class AppBandColors {
  static const coral = Color(0xFFFF9A8A);
  static const lagoon = Color(0xFF2CC5D2);
  static const leaf = Color(0xFF8ED6A0);
  static const sunny = Color(0xFFFFC531);

  /// The bands of the animals, in the order of the list.
  static const animals = [coral, lagoon, leaf, sunny];

  static Color shown(Color band) => AppColors.isDark
      ? HSLColor.fromColor(band).withSaturation(0.42).withLightness(0.27).toColor()
      : band;

  /// Under an avatar, whose coat can be as dark as [AppColors.ink]: in the dark theme
  /// halfway to the light band, where that coat still stands out 3 to 1.
  static Color underAvatar(Color band) => Color.lerp(shown(band), band, 0.56)!;

  /// Text and marks on a band.
  static Color get on => AppColors.isDark ? AppColors.onInk : AppColors.ink;
}

/// The colour a pet gets for itself (avatar ring, calendar dots) and the pale
/// tint of its card. Picked per animal, not part of the app's own palette.
/// The stored value is always one of the constants; [shown] gives the colour
/// to draw in the theme in use.
class AppIdentityColors {
  static const green = Color(0xFF2F9E68);
  static const amber = Color(0xFFD98C3D);
  static const blue = Color(0xFF5B7FD6);
  static const terracotta = Color(0xFFB5563C);
  static const teal = Color(0xFF3D9E9E);
  static const violet = Color(0xFF9B6BD7);
  static const coral = Color(0xFFC94F6D);
  static const olive = Color(0xFF7A8C3D);

  static const palette = <Color>[green, amber, blue, terracotta, teal, violet, coral, olive];

  /// Dark-theme value of the identity colours below 3 to 1 on a dark ground:
  /// the smallest lift of lightness, same hue. The others are kept.
  static final onDark = <Color, Color>{
    green: Color(0xFF35B174),
    amber: Color(0xFFD98C3D),
    blue: Color(0xFF7E9BDF),
    terracotta: Color(0xFFD28A76),
    teal: Color(0xFF42ABAB),
    violet: Color(0xFFB18CE0),
    coral: Color(0xFFD98498),
    olive: Color(0xFF90A648),
  };

  /// [color] (a pet's stored colour) as drawn in the theme in use.
  static Color shown(Color color) => AppColors.isDark ? onDark[color] ?? color : color;

  /// Light-theme value of the colours below 3 to 1 on the quiet fill of some
  /// scene, for a sign with no ring or letter around it: the smallest drop of
  /// lightness, same hue. The others are kept.
  static final onLight = <Color, Color>{
    green: Color(0xFF2B9160),
    amber: Color(0xFFBA7025),
    teal: Color(0xFF378E8E),
    violet: Color(0xFF9A69D7),
    olive: Color(0xFF78893C),
  };

  /// [color] for a small sign (the kind of a reminder in the calendars and in the
  /// lists): at least 3 to 1 (WCAG 1.4.11) on every ground of the app.
  static Color sign(Color color) =>
      AppColors.isDark ? shown(color) : onLight[color] ?? color;

  static const tintGreen = Color(0xFFE7F2EE);
  static const tintAmber = Color(0xFFF6EADF);
  static const tintYellow = Color(0xFFF5F0D8);
  static const tintBlue = Color(0xFFE3EBF0);
  static const tintOlive = Color(0xFFEDF0DF);
  static const tintTeal = Color(0xFFE1EEEE);
  static const tintViolet = Color(0xFFF1E7F3);
}

/// The example inside an empty field («Es. 10,5»), always drawn in italics too:
/// far from [AppPalette.text], which is what the owner has written, and still at
/// least 4.5 to 1 on the field (test/theme/field_hint_test.dart).
class AppHintColors {
  static const light = Color(0xFF5F777F);
  static const dark = Color(0xFF8CA8B0);

  static Color of(Brightness brightness) => brightness == Brightness.dark ? dark : light;

  /// In the theme in use.
  static Color get current => AppColors.isDark ? dark : light;
}
