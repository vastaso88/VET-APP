import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/quokka_logo.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import 'home_surface.dart';

/// In the place of today when there is no animal: the way to add the first one, or
/// why they are not here.
class HomeNoPetsSection extends StatelessWidget {
  const HomeNoPetsSection({
    super.key,
    required this.failed,
    required this.onlyMemories,
    required this.onAdd,
    required this.onRetry,
  });

  /// The last read failed, with nothing to show.
  final bool failed;

  /// No animal here, but at least one in Ricordi: no push to add another.
  final bool onlyMemories;

  final VoidCallback onAdd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => failed
      ? HomeSectionNotice(
          text: Text(context.l10n.petsListErrorDefault, style: AppTextStyles.bodySmall),
          action: TextButton.icon(
            key: const ValueKey('home-pets-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.l10n.commonRetry),
          ),
        )
      : _NoPets(onlyMemories: onlyMemories, onAdd: onAdd);
}

/// No animal here. For an owner whose animals are all in Ricordi the wording is
/// the soft one of the Animali page: nothing is asked of them.
class _NoPets extends StatelessWidget {
  const _NoPets({required this.onlyMemories, required this.onAdd});

  final bool onlyMemories;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // With the quokka who will answer rather than a generic paw
    // (col-est-artdirector, 9 Dec).
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      child: Column(
        children: [
          if (!onlyMemories) ...[
            QuokkaHeadRound(size: petRingAvatarExtent(context, 48)),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            onlyMemories ? l10n.petsListEmptyOnlyMemoriesTitle : l10n.petsListEmptyTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(fontSize: 17),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            onlyMemories ? l10n.petsListEmptyOnlyMemoriesSubtitle : l10n.petsListEmptySubtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          if (onlyMemories)
            TextButton(
              key: const ValueKey('home-add-pet'),
              onPressed: onAdd,
              child: Text(l10n.petsListEmptyOnlyMemoriesAction),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('home-add-pet'),
                onPressed: onAdd,
                child: Text(l10n.petsListEmptyOnlyMemoriesAction, textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
    );
  }
}
