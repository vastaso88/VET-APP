import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';

/// "Chiedi a Quokka": the way from Home into a new chat.
class HomeAskQuokkaBand extends StatelessWidget {
  const HomeAskQuokkaBand({
    super.key,
    required this.onTap,
    this.opening = false,
  });

  final VoidCallback onTap;

  /// The chat is being opened: the arrow gives way to the small loader.
  final bool opening;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.brandBand,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('home-ask-quokka'),
            onTap: opening ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline_rounded,
                        size: 22, color: AppColors.brandPaper),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.l10n.homeAskQuokka,
                        style: AppTextStyles.button.copyWith(color: AppColors.brandPaper),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (opening)
                      const PetLoader.small(color: AppColors.brandPaper)
                    else
                      const Icon(Icons.chevron_right_rounded, color: AppColors.brandPaper),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
