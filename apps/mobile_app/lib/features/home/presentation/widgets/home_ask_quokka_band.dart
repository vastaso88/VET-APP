import 'package:flutter/material.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';

/// "Chiedi a Quokka": the way from Home into a new chat, with the quokka that
/// waits for a question.
class HomeAskQuokkaBand extends StatelessWidget {
  const HomeAskQuokkaBand({
    super.key,
    required this.onTap,
    this.opening = false,
  });

  final VoidCallback onTap;

  /// The chat is being opened: the arrow gives way to the small loader.
  final bool opening;

  static const _face = 84.0;

  /// How much of the head stands out of the band; a hat goes higher.
  static const _rise = 22.0;

  @override
  Widget build(BuildContext context) {
    final hat = QuokkaHat.of(AppColors.scene.scene);
    return Padding(
      padding: EdgeInsets.only(top: _rise + (hat == null ? 0 : 14)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              child: Material(
                color: AppColors.brandBand,
                borderRadius: BorderRadius.circular(AppRadii.large),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('home-ask-quokka'),
                  onTap: opening ? null : onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 76),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg + _face + 26, AppSpacing.md, AppSpacing.md, AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: WholeWordsText(
                              context.l10n.homeAskQuokka,
                              maxLines: 4,
                              style: AppTextStyles.display
                                  .copyWith(fontSize: 21, height: 1.2, color: AppColors.brandPaper),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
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
          ),
          Positioned(
            left: AppSpacing.lg,
            top: -_rise,
            child: IgnorePointer(
              child: QuokkaFace(mood: QuokkaMood.curious, hat: hat, width: _face),
            ),
          ),
          Positioned(
            left: AppSpacing.lg + _face + 4,
            top: 8,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: 0.2,
                  child: Text(
                    '?',
                    textScaler: TextScaler.noScaling,
                    style: AppTextStyles.display.copyWith(
                        fontSize: 32, height: 1, fontWeight: FontWeight.w800, color: AppColors.sun),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
