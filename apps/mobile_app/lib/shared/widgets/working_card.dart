import 'package:flutter/material.dart';

import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_radii.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';
import 'pet_loader.dart';

/// Something going on that takes a while (a photo on its way to the account): what it is,
/// how far, and «Annulla» while it can still be stopped. On its own ground, so the words
/// are read over a map or a photo too.
class WorkingCard extends StatelessWidget {
  const WorkingCard({this.label, this.fraction, this.onCancel, this.canCancel = true, super.key});

  final String? label;

  /// 0..1 when it is known.
  final double? fraction;

  /// Null hides the button; [canCancel] false shows it already pressed.
  final VoidCallback? onCancel;
  final bool canCancel;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Material(
          color: AppColors.surface,
          elevation: 3,
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const PetLoader(size: 32),
                    if (label case final label?) ...[
                      const SizedBox(width: AppSpacing.md),
                      Flexible(
                        child: Text(
                          label,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
                        ),
                      ),
                    ],
                  ],
                ),
                if (fraction case final fraction?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  LinearProgressIndicator(value: fraction),
                ],
                if (onCancel != null)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: canCancel ? onCancel : null,
                      child: Text(context.l10n.commonCancel),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
