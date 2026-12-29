import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Figtree and Fraunces are bundled with the app (pubspec `fonts:`, see
/// lib/app/font_licenses.dart): nothing is fetched while the app runs
/// (test/design_system/bundled_fonts_test.dart).
class AppTextStyles {
  static const String serif = 'Fraunces';
  static const String sans = 'Figtree';

  static TextStyle get display => TextStyle(
        fontFamily: serif,
        // Fraunces has no right-arrow glyph; use the bundled Figtree for
        // symbols (including real route headings), independent of OS fonts.
        fontFamilyFallback: const [sans],
        fontSize: 33,
        height: 1.07,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.25,
        color: AppColors.text,
      );

  static TextStyle get heading => TextStyle(
        fontFamily: serif,
        // Fraunces has no right-arrow glyph; use the bundled Figtree for
        // symbols (including real route headings), independent of OS fonts.
        fontFamilyFallback: const [sans],
        fontSize: 23,
        height: 1.13,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        color: AppColors.text,
      );

  static TextStyle get title => TextStyle(
        fontFamily: serif,
        // Fraunces has no right-arrow glyph; use the bundled Figtree for
        // symbols (including real route headings), independent of OS fonts.
        fontFamilyFallback: const [sans],
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppColors.text,
      );

  static TextStyle get body => TextStyle(
        fontFamily: sans,
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryText,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: sans,
        fontSize: 14,
        height: 1.36,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryText,
      );

  /// Service text: sources, dates, hints, labels, pills. 14 like [bodySmall]:
  /// nothing that informs is smaller (test/design_system/text_sizes_test.dart).
  static TextStyle get caption => TextStyle(
        fontFamily: sans,
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.mutedText,
      );

  static TextStyle get button => TextStyle(
        fontFamily: sans,
        fontSize: 16,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      );
}
