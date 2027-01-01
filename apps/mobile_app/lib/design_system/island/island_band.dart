import 'package:flutter/material.dart';

import '../atoms/whole_words_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_text_styles.dart';
import 'island_landscape.dart';

/// A full-width strip of colour that opens something: the title large, a round
/// mark or a face on the right. It ends with a wave of the colour below ([next]),
/// so a column of them reads as one landscape.
///
/// In the dark theme the colour is not dimmed: the band is the night of the page
/// and [color] draws the crest of its wave (owner, 30 December).
class IslandBand extends StatelessWidget {
  const IslandBand({
    super.key,
    required this.color,
    required this.on,
    required this.next,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.face,
    this.titleSize = 26,
    this.titleLines = 2,
    this.minHeight = 92,
    this.waveSecond = false,
    this.wave = fullWave,
    this.edge,
  });

  final Color color;

  /// Text on [color], by day.
  final Color on;

  /// The colour of what follows, by day.
  final Color next;

  /// The crest in the dark theme, for a band whose [color] is a ground of the page
  /// and would not be seen there.
  final Color? edge;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Half hidden by the wave below, left of [trailing].
  final Widget? face;
  final double titleSize;

  /// On one line the title gets as much smaller as it needs.
  final int titleLines;
  final double minHeight;
  final bool waveSecond;
  final VoidCallback onTap;

  /// How high the wave at its foot is: lower when many bands share a screen.
  final double wave;

  static const fullWave = 26.0;

  /// What a band of [color] is painted with in the theme in use: also for the wave
  /// that comes before the first one.
  static Color groundOf(Color color) => AppColors.isDark ? AppColors.background : color;

  @override
  Widget build(BuildContext context) {
    final on = AppColors.isDark ? AppColors.text : this.on;
    return Semantics(
      button: true,
      child: Material(
        color: groundOf(color),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (face != null) Positioned(right: 102, bottom: 0, child: face!),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IslandWave(
                  color: groundOf(next),
                  height: wave,
                  second: waveSecond,
                  edge: AppColors.isDark ? edge ?? color : null,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, wave + 2),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight - wave - 2 - AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WholeWordsText(
                              title,
                              maxLines: titleLines,
                              style: AppTextStyles.display
                                  .copyWith(fontSize: titleSize, height: 1.15, color: on),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(color: on),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) ...[const SizedBox(width: AppSpacing.md), trailing!],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
