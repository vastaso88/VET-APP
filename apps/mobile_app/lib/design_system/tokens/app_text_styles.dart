import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Figtree and Fraunces are bundled with the app (pubspec `fonts:`, see
/// lib/app/font_licenses.dart): nothing is fetched while the app runs
/// (test/design_system/bundled_fonts_test.dart).
class AppTextStyles {
  static const String serif = 'Fraunces';

  /// Fraunces has no arrow («Italia → Francia»): Figtree draws it.
  static const serifFallback = <String>[sans];
  static const String sans = 'Figtree';

  static TextStyle get display => TextStyle(
        fontFamily: serif,
        fontFamilyFallback: serifFallback,
        fontSize: 36,
        height: 1.12,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.7,
        color: AppColors.text,
      );

  static TextStyle get heading => TextStyle(
        fontFamily: serif,
        fontFamilyFallback: serifFallback,
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        color: AppColors.text,
      );

  static TextStyle get title => TextStyle(
        fontFamily: serif,
        fontFamilyFallback: serifFallback,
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
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: sans,
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w500,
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
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      );

  /// The small capitals over a block («PROSSIMO · 18:30», the groups of a list).
  /// Write the text already in capitals (toUpperCase, as the drawings do).
  static TextStyle get label => TextStyle(
        fontFamily: sans,
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: AppColors.text,
      );
}
