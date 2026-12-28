import 'package:flutter/material.dart';

import '../atoms/whole_words_text.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_text_styles.dart';
import 'island_landscape.dart';

/// A full-width strip of colour that opens something: the title large, a round
/// mark or a face on the right. It ends with a wave of the colour below ([next]),
/// so a column of them reads as one landscape.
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
  });

  final Color color;

  /// Text on [color].
  final Color on;

  /// The colour of what follows.
  final Color next;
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

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (face != null) Positioned(right: 102, bottom: 0, child: face!),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IslandWave(color: next, height: wave, second: waveSecond),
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
