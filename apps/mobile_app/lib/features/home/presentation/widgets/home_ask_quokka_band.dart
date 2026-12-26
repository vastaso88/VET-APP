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
    required this.subtitle,
    required this.onTap,
    this.opening = false,
  });

  final String subtitle;
  final VoidCallback onTap;

  /// The chat is being opened: the arrow gives way to the small loader.
  final bool opening;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        // A light card with a strong edge: «Adesso» is Home's one solid block
        // and the petrol stays a small share of the first screen (the owner
        // on the aesthetics round, 9 Dec). The quokka's petrol disc is the accent.
        child: Material(
          color: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('home-ask-quokka'),
            onTap: opening ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 53),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded,color:AppColors.onPrimary,size:22),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.homeAskQuokka,
                            style: AppTextStyles.button.copyWith(
                              fontSize: 16,
                              height: 1.2,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          Semantics(label:subtitle,child:const SizedBox.shrink()),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (opening)
                      PetLoader.small(color: AppColors.onPrimary)
                    else
                      Icon(Icons.arrow_forward_rounded, color: AppColors.onPrimary),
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
