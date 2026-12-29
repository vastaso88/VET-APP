import 'package:flutter/material.dart';

import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../domain/badges.dart';
import '../../domain/walk_session.dart';
import '../pages/walk_detail_page.dart';
import 'badge_gallery_dialog.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../walk_labels.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

/// Celebrates newly-unlocked badges right after a walk ends. This is the
/// in-app "animation on achievement" the user asked for; push
/// notifications are separate, undecided infrastructure (docs/maps/) and
/// are not part of this dialog.
Future<void> showBadgeEarnedDialog(
    BuildContext context, List<String> earnedBadgeIds, {
    WalkSession? reviewWalk,
    String? petName,
    List<WalkSession> walksForPet = const [],
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.walksBadgeEarnedBarrier,
    barrierColor: AppColors.scrim,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero : const Duration(milliseconds: 300),
    pageBuilder: (context, _, __) =>
        _BadgeEarnedDialog(badgeIds: earnedBadgeIds, reviewWalk: reviewWalk,
          petName: petName, walksForPet: walksForPet),
    transitionBuilder: (context, animation, _, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return ScaleTransition(
        scale: curved,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class _BadgeEarnedDialog extends StatelessWidget {
  const _BadgeEarnedDialog({required this.badgeIds, required this.reviewWalk,
    required this.petName, required this.walksForPet});

  final List<String> badgeIds;
  final WalkSession? reviewWalk;
  final String? petName;
  final List<WalkSession> walksForPet;

  @override
  Widget build(BuildContext context) {
    final completed = reviewWalk;
    final compact = MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    return Dialog.fullscreen(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlineIconButton(
                tooltip: context.l10n.commonBack,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icons.arrow_back_rounded,
              ),
            ),
            SizedBox(height: compact ? AppSpacing.xs : AppSpacing.md),
            Center(child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero : const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: compact ? 116 : 128,
                height: compact ? 116 : 128,
                alignment: Alignment.center,
                child: ExcludeSemantics(child: CanvasArtwork(CanvasArt.award,
                  key: const ValueKey('badge-earned-art'), size: compact ? 112 : 124)),
              ),
            )),
            SizedBox(height: compact ? AppSpacing.xs : AppSpacing.md),
            Semantics(header: true, child: Text(
              context.l10n.walksBadgeEarnedTitle(badgeIds.length),
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            )),
            const SizedBox(height: AppSpacing.sm),
            for (final badgeId in badgeIds)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _AchievementText(badgeId: badgeId),
              ),
            SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
            if (completed != null && completed.status == WalkStatus.completed &&
                petName != null && walksForPet.any((walk) => walk.id == completed.id &&
                  walk.petId == completed.petId && walk.status == WalkStatus.completed)) ...[
              // These open the already-saved native detail and achievement catalogue.
              // Returning keeps the celebration open; dismissing continues the
              // existing completion/favorite prompt, never saves a second walk.
              FilledButton.icon(
                key: const ValueKey('badge-review-walk'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => WalkDetailPage(walk: completed, petName: petName!),
                )),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(context.l10n.walksBadgeReviewWalk),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: const ValueKey('badge-all-achievements'),
                onPressed: () => showBadgeGalleryDialog(context,
                  petId: completed.petId, walksForPet: walksForPet),
                icon: const Icon(Icons.emoji_events_outlined),
                label: Text(context.l10n.walksBadgeAllAchievements),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.walksBadgeEarnedAction),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.walksBadgeEarnedAction),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AchievementText extends StatelessWidget {
  const _AchievementText({required this.badgeId});
  final String badgeId;

  (String, String) _content(AppLocalizations t) {
    final distance = RegExp(r'^distance_(\d+)km_pet_').firstMatch(badgeId);
    if (distance != null) {
      final km = distance.group(1)!;
      return (t.walksBadgeNameKm(km), t.walksBadgeDescKm(km));
    }
    final count = RegExp(r'^walks_(\d+)_pet_').firstMatch(badgeId);
    if (count != null) {
      final walks = count.group(1)!;
      return (t.walksBadgeNameWalkCount(walks), t.walksBadgeDescWalkCount(walks));
    }
    if (badgeId.startsWith(firstWalkBadgePrefix)) return (t.walksBadgeNameFirstWalk, t.walksBadgeDescFirstWalk);
    if (badgeId.startsWith(singleWalkDuration30MinBadgePrefix)) return (t.walksBadgeName30Min, t.walksBadgeDesc30Min);
    if (badgeId.startsWith(singleWalkDuration1HourBadgePrefix)) return (t.walksBadgeName1Hour, t.walksBadgeDesc1Hour);
    if (badgeId.startsWith(sevenDayStreakBadgePrefix)) return (t.walksBadgeNameStreak, t.walksBadgeDescStreak);
    if (badgeId.startsWith(dawnWalkBadgePrefix)) return (t.walksBadgeNameDawn, t.walksBadgeDescDawn);
    if (badgeId.startsWith(nightWalkBadgePrefix)) return (t.walksBadgeNameNight, t.walksBadgeDescNight);
    return (badgeLabel(badgeId), '');
  }

  @override
  Widget build(BuildContext context) {
    final (title, description) = _content(context.l10n);
    return Column(
      children: [
        Semantics(header: true, child: Text(title, style: AppTextStyles.display, textAlign: TextAlign.center)),
        if (description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(description, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}
