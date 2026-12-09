import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/quokka_logo.dart';

/// The warm header of Home ("testata calda"): the deep petrol band with the
/// date, the greeting, the owner's name and one line about today, the quokka
/// at the top right. Its colour spans the whole width; what is in it keeps
/// the page's 720 px column. The cards below rise over its rounded bottom by
/// [overlap].
class HomeHeaderBand extends StatelessWidget {
  const HomeHeaderBand({
    super.key,
    required this.date,
    required this.greeting,
    required this.name,
    this.todayLine,
    this.compact = false,
  });

  /// The band's petrol. On the dark theme's near-black ground the brand's own
  /// petrol stands out only 1.38 to 1, so there it is lifted to #1B5566 (2.0 to
  /// 1 against the ground; paper text on it 7.6 to 1; col-est-accessibile,
  /// 9 Dec). The shell paints the status bar above it in the same colour.
  static Color get ground => AppColors.isDark ? const Color(0xFF1B5566) : AppColors.brandDeep;

  final String date;
  final String greeting;
  final String name;

  /// «Oggi: 2 cose da fare»; null while the reminders are read or when they
  /// could not be (nothing is said rather than something untrue).
  final String? todayLine;

  /// A short phone: a little less air.
  final bool compact;

  /// How far the first card below climbs over the band.
  static const overlap = 36.0;

  /// Side of the quokka.
  static const mascotSize = 72.0;

  @override
  Widget build(BuildContext context) {
    const paper = AppColors.brandPaper;
    final line = todayLine;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light icons in the phone's status bar over the petrol, in both themes.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Container(
        key: const ValueKey('home-header'),
        width: double.infinity,
        decoration: BoxDecoration(
          color: ground,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadii.xxl)),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          compact ? AppSpacing.lg : AppSpacing.xl,
          AppSpacing.lg,
          overlap + (compact ? AppSpacing.lg : AppSpacing.xl),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        key: const ValueKey('home-header-date'),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: paper,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        greeting,
                        style: AppTextStyles.title.copyWith(fontSize: 18, color: paper),
                      ),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.display.copyWith(fontSize: 34, color: paper),
                      ),
                      if (line != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          line,
                          key: const ValueKey('home-header-today'),
                          style: AppTextStyles.body.copyWith(color: paper),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Decorative: QuokkaLogo is excluded from semantics.
                const QuokkaLogo.headOnDark(size: mascotSize),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
