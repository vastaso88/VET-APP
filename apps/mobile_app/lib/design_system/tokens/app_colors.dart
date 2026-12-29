import 'package:flutter/material.dart';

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

  /// The palette in use. Set by the app from the phone's setting
  /// (lib/app/app.dart); every widget is rebuilt when it changes.
  static AppPalette get palette => _palette;

  static bool get isDark => identical(_palette, AppPalette.dark);

  static void use(AppPalette palette) => _palette = palette;

  static AppPalette paletteFor(Brightness brightness) =>
      brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;

  // --- Brand ground of the opening screen (same as the native splash) -----
  // The same in both themes: the quokka is always paper on petrol.
  static const brandDeep = Color(0xFF0E3B47);
  static const brandPaper = Color(0xFFF7F5F0);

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
  static const onMediaClear = Color(0x00FFFFFF);
  static const mediaBackground = Color(0xFF000000);

  /// Transparent media in a detail card keeps a neutral, legible backing on
  /// dark screens; light screens retain their normal soft panel colour.
  static Color get mediaDetailBacking => isDark ? brandPaper : secondarySoft;
  /// Neutral mid-tone behind transparent gallery thumbnails, not a filter on
  /// the original media. Both dark and pale artwork stay distinguishable.
  static const mediaThumbnailBacking = Color(0xFF7B8C88);
  static const scrim = Color(0x8A000000);
  /// The family picker uses the main teal as its light-mode dimmer.
  static Color get familyChooserBarrier => isDark ? scrim : primary.withValues(alpha: .36);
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

  /// Warm paper, sage and petrol.
  static const light = AppPalette._(
    brightness: Brightness.light,
    background: Color(
      _canvasPreset == 'coral' ? 0xFFF5F3EF :
      _canvasPreset == 'blue' ? 0xFFEFF0F7 :
      _canvasPreset == 'citrus' ? 0xFFF2F4E6 :
      _canvasPreset == 'iris' ? 0xFFF3EFF8 :
      0xFFF6F1EA,
    ),
    backgroundDeep: Color(
      _canvasPreset == 'coral' ? 0xFFEBEBE7 :
      _canvasPreset == 'blue' ? 0xFFE5E7EF :
      _canvasPreset == 'citrus' ? 0xFFE9EBDD :
      _canvasPreset == 'iris' ? 0xFFEAE6F0 :
      0xFFEDE6DC,
    ),
    surface: Color(
      _canvasPreset == 'coral' ? 0xFFFFFBF6 :
      _canvasPreset == 'blue' ? 0xFFF8F9FF :
      _canvasPreset == 'citrus' ? 0xFFFBFCEF :
      _canvasPreset == 'iris' ? 0xFFFBF8FF :
      0xFFFCFAF7,
    ),
    surfaceElevated: Color(
      _canvasPreset == 'coral' ? 0xFFF4F2EE :
      _canvasPreset == 'blue' ? 0xFFEEEFF6 :
      _canvasPreset == 'citrus' ? 0xFFF1F3E5 :
      _canvasPreset == 'iris' ? 0xFFF2EEF7 :
      0xFFFFFFFF,
    ),
    border: Color(
      _canvasPreset == 'coral' ? 0xFFDBDEDB :
      _canvasPreset == 'blue' ? 0xFFD7D9E3 :
      _canvasPreset == 'citrus' ? 0xFFDCDECF :
      _canvasPreset == 'iris' ? 0xFFDDD7E4 :
      0xFFE6DDD2,
    ),
    borderStrong: Color(
      _canvasPreset == 'coral' ? 0xFF748B8D :
      _canvasPreset == 'blue' ? 0xFF777D93 :
      _canvasPreset == 'citrus' ? 0xFF818775 :
      _canvasPreset == 'iris' ? 0xFF877A96 :
      0xFF648A78,
    ),
    text: Color(
      _canvasPreset == 'coral' ? 0xFF103A41 :
      _canvasPreset == 'blue' ? 0xFF192445 :
      _canvasPreset == 'citrus' ? 0xFF29331C :
      _canvasPreset == 'iris' ? 0xFF331F4A :
      0xFF213134,
    ),
    secondaryText: Color(
      _canvasPreset == 'coral' ? 0xFF406165 :
      _canvasPreset == 'blue' ? 0xFF464F6A :
      _canvasPreset == 'citrus' ? 0xFF535B46 :
      _canvasPreset == 'iris' ? 0xFF5B4A6E :
      0xFF52645F,
    ),
    mutedText: Color(
      _canvasPreset == 'coral' ? 0xFF4E6C70 :
      _canvasPreset == 'blue' ? 0xFF535B75 :
      _canvasPreset == 'citrus' ? 0xFF606753 :
      _canvasPreset == 'iris' ? 0xFF675779 :
      0xFF5E6E6B,
    ),
    secondary: Color(
      _canvasPreset == 'coral' ? 0xFF406165 :
      _canvasPreset == 'blue' ? 0xFF464F6A :
      _canvasPreset == 'citrus' ? 0xFF535B46 :
      _canvasPreset == 'iris' ? 0xFF5B4A6E :
      0xFF6E9482,
    ),
    secondarySoft: Color(
      _canvasPreset == 'coral' ? 0xFFEBEBE7 :
      _canvasPreset == 'blue' ? 0xFFE5E7EF :
      _canvasPreset == 'citrus' ? 0xFFE9EBDD :
      _canvasPreset == 'iris' ? 0xFFEAE6F0 :
      0xFFE4EDE7,
    ),
    secondaryMid: Color(
      _canvasPreset == 'coral' ? 0xFFDADDDA :
      _canvasPreset == 'blue' ? 0xFFD5D8E2 :
      _canvasPreset == 'citrus' ? 0xFFDADDCE :
      _canvasPreset == 'iris' ? 0xFFDCD6E3 :
      0xFFCADBD0,
    ),
    secondaryStrong: Color(
      _canvasPreset == 'coral' ? 0xFF103A41 :
      _canvasPreset == 'blue' ? 0xFF192445 :
      _canvasPreset == 'citrus' ? 0xFF29331C :
      _canvasPreset == 'iris' ? 0xFF331F4A :
      0xFF35604F,
    ),
    primary: Color(
      _canvasPreset == 'coral' ? 0xFFFF5333 :
      _canvasPreset == 'blue' ? 0xFF3354EE :
      _canvasPreset == 'citrus' ? 0xFF779200 :
      _canvasPreset == 'iris' ? 0xFF8750DC :
      0xFF2E686A,
    ),
    primarySoft: Color(
      _canvasPreset == 'coral' ? 0xFFFFE8E0 :
      _canvasPreset == 'blue' ? 0xFFE1E6FD :
      _canvasPreset == 'citrus' ? 0xFFECF0D4 :
      _canvasPreset == 'iris' ? 0xFFEEE5FB :
      0xFFDCEBEA,
    ),
    onPrimary: Color(
      _canvasPreset == 'coral' ? 0xFF000000 :
      _canvasPreset == 'blue' ? 0xFFFFFFFF :
      _canvasPreset == 'citrus' ? 0xFF000000 :
      _canvasPreset == 'iris' ? 0xFFFFFFFF :
      0xFFF9F6F0,
    ),
    onInverse: Color(0xFFFFFFFF),
    success: Color(0xFF4A8F73),
    successStrong: Color(0xFF2F6F55),
    successSoft: Color(0xFFE2F0EA),
    warning: Color(0xFFB8791C),
    warningStrong: Color(0xFF7A5416),
    warningSoft: Color(0xFFF8EBD4),
    onWarning: Color(0xFF213134),
    danger: Color(0xFFB73E34),
    dangerStrong: Color(0xFF8E2F27),
    dangerSoft: Color(0xFFF8E3DE),
    info: Color(0xFF5C8194),
    infoStrong: Color(0xFF3F6275),
    infoSoft: Color(0xFFE3EDF2),
    shadow: Color(0x1A6D5E4C),
    shadowSoft: Color(0x0F6D5E4C),
    shadowStrong: Color(0x266D5E4C),
  );

  /// Deep petrol night (art director's table, rapporto giro 1 §7): the same
  /// roles, light ink on dark grounds, the accent a light petrol with dark ink.
  static const dark = AppPalette._(
    brightness: Brightness.dark,
    background: Color(
      _canvasPreset == 'coral' ? 0xFF1B2F33 :
      _canvasPreset == 'blue' ? 0xFF19223A :
      _canvasPreset == 'citrus' ? 0xFF242C22 :
      _canvasPreset == 'iris' ? 0xFF2D2239 :
      0xFF152022,
    ),
    backgroundDeep: Color(
      _canvasPreset == 'coral' ? 0xFF25393B :
      _canvasPreset == 'blue' ? 0xFF232C43 :
      _canvasPreset == 'citrus' ? 0xFF2D352B :
      _canvasPreset == 'iris' ? 0xFF362C43 :
      0xFF101A1C,
    ),
    surface: Color(
      _canvasPreset == 'coral' ? 0xFF11272B :
      _canvasPreset == 'blue' ? 0xFF101932 :
      _canvasPreset == 'citrus' ? 0xFF1B231A :
      _canvasPreset == 'iris' ? 0xFF241931 :
      0xFF1C292B,
    ),
    surfaceElevated: Color(
      _canvasPreset == 'coral' ? 0xFF1C3034 :
      _canvasPreset == 'blue' ? 0xFF1A233B :
      _canvasPreset == 'citrus' ? 0xFF252D23 :
      _canvasPreset == 'iris' ? 0xFF2E233A :
      0xFF243335,
    ),
    border: Color(
      _canvasPreset == 'coral' ? 0xFF354648 :
      _canvasPreset == 'blue' ? 0xFF323A51 :
      _canvasPreset == 'citrus' ? 0xFF3B4339 :
      _canvasPreset == 'iris' ? 0xFF443A50 :
      0xFF34474A,
    ),
    borderStrong: Color(
      _canvasPreset == 'coral' ? 0xFF9B9E99 :
      _canvasPreset == 'blue' ? 0xFF9498A9 :
      _canvasPreset == 'citrus' ? 0xFF989D91 :
      _canvasPreset == 'iris' ? 0xFFA198A8 :
      0xFF728A88,
    ),
    text: Color(
      _canvasPreset == 'coral' ? 0xFFFFF5E9 :
      _canvasPreset == 'blue' ? 0xFFF3F4FF :
      _canvasPreset == 'citrus' ? 0xFFF3F6E7 :
      _canvasPreset == 'iris' ? 0xFFFCF4FF :
      0xFFF1ECE4,
    ),
    secondaryText: Color(
      _canvasPreset == 'coral' ? 0xFFCFCCC3 :
      _canvasPreset == 'blue' ? 0xFFC6C8D6 :
      _canvasPreset == 'citrus' ? 0xFFC8CCBE :
      _canvasPreset == 'iris' ? 0xFFD1C8D6 :
      0xFFC3CDC8,
    ),
    mutedText: Color(
      _canvasPreset == 'coral' ? 0xFFC1BFB8 :
      _canvasPreset == 'blue' ? 0xFFB8BBCA :
      _canvasPreset == 'citrus' ? 0xFFBBBFB2 :
      _canvasPreset == 'iris' ? 0xFFC4BBC9 :
      0xFFA5B3AE,
    ),
    secondary: Color(
      _canvasPreset == 'coral' ? 0xFFCFCCC3 :
      _canvasPreset == 'blue' ? 0xFFC6C8D6 :
      _canvasPreset == 'citrus' ? 0xFFC8CCBE :
      _canvasPreset == 'iris' ? 0xFFD1C8D6 :
      0xFF8FB5A3,
    ),
    secondarySoft: Color(
      _canvasPreset == 'coral' ? 0xFF25393B :
      _canvasPreset == 'blue' ? 0xFF232C43 :
      _canvasPreset == 'citrus' ? 0xFF2D352B :
      _canvasPreset == 'iris' ? 0xFF362C43 :
      0xFF263A34,
    ),
    secondaryMid: Color(
      _canvasPreset == 'coral' ? 0xFF364749 :
      _canvasPreset == 'blue' ? 0xFF333B52 :
      _canvasPreset == 'citrus' ? 0xFF3D443A :
      _canvasPreset == 'iris' ? 0xFF463B51 :
      0xFF3A554C,
    ),
    secondaryStrong: Color(
      _canvasPreset == 'coral' ? 0xFFFFF5E9 :
      _canvasPreset == 'blue' ? 0xFFF3F4FF :
      _canvasPreset == 'citrus' ? 0xFFF3F6E7 :
      _canvasPreset == 'iris' ? 0xFFFCF4FF :
      0xFFB5D3C4,
    ),
    primary: Color(
      _canvasPreset == 'coral' ? 0xFFFF7957 :
      _canvasPreset == 'blue' ? 0xFF829EFF :
      _canvasPreset == 'citrus' ? 0xFFC8F251 :
      _canvasPreset == 'iris' ? 0xFFC594FF :
      0xFF7CC0BE,
    ),
    primarySoft: Color(
      _canvasPreset == 'coral' ? 0xFF2C3030 :
      _canvasPreset == 'blue' ? 0xFF1D284A :
      _canvasPreset == 'citrus' ? 0xFF2F3B20 :
      _canvasPreset == 'iris' ? 0xFF372749 :
      0xFF23403F,
    ),
    onPrimary: Color(
      _canvasPreset == 'coral' ? 0xFF000000 :
      _canvasPreset == 'blue' ? 0xFF000000 :
      _canvasPreset == 'citrus' ? 0xFF000000 :
      _canvasPreset == 'iris' ? 0xFF000000 :
      0xFF10282A,
    ),
    onInverse: Color(0xFF10282A),
    success: Color(0xFF6CC39C),
    successStrong: Color(0xFFA8DCC2),
    successSoft: Color(0xFF1C3A2E),
    warning: Color(0xFFE0A04A),
    warningStrong: Color(0xFFEFC98A),
    warningSoft: Color(0xFF3D2E17),
    onWarning: Color(0xFF10282A),
    danger: Color(0xFFEE8E84),
    dangerStrong: Color(0xFFF2B0A8),
    dangerSoft: Color(0xFF43241F),
    info: Color(0xFF8DB4C8),
    infoStrong: Color(0xFFB4D2E2),
    infoSoft: Color(0xFF1F3540),
    shadow: Color(0x40000000),
    shadowSoft: Color(0x26000000),
    shadowStrong: Color(0x59000000),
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
    veterinary: Color(0xFFE25850),
    shop: Color(0xFFB87800),
    dogPark: Color(0xFF43992D),
    shelter: Color(0xFF7481D1),
    association: Color(0xFFD7660C),
    grooming: Color(0xFF9C77BD),
    hotel: Color(0xFF278CD0),
    school: Color(0xFF8C8A0C),
    petSitting: Color(0xFFEA458D),
    breeder: Color(0xFFA97D6E),
    other: Color(0xFF6C8B9A),
  };

  /// [color] as drawn on the app's grounds in the theme in use.
  static Color shown(Color color) => AppColors.isDark ? onDark[color] ?? color : color;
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
    blue: Color(0xFF6184D8),
    terracotta: Color(0xFFC76E56),
    violet: Color(0xFF9F71D9),
    coral: Color(0xFFCF637D),
  };

  /// [color] (a pet's stored colour) as drawn in the theme in use.
  static Color shown(Color color) => AppColors.isDark ? onDark[color] ?? color : color;

  static const tintGreen = Color(0xFFE7F2EE);
  static const tintAmber = Color(0xFFF6EADF);
  static const tintYellow = Color(0xFFF5F0D8);
  static const tintBlue = Color(0xFFE3EBF0);
  static const tintOlive = Color(0xFFEDF0DF);
  static const tintTeal = Color(0xFFE1EEEE);
  static const tintViolet = Color(0xFFF1E7F3);
}

// Canvas v2 | Roberto / ChatGPT / ui-231226-30cdc43
// Build with --dart-define=QUOKKA_PALETTE=coral (blue, citrus, iris).
// Keep const palettes for map consumers and preserve the original fallback.
// Surface/ink/accent follow Canvas; supporting tones are sRGB blends.
// Status and media tokens stay independent. Remove the define to revert.
const String _canvasPreset = String.fromEnvironment('QUOKKA_PALETTE');
