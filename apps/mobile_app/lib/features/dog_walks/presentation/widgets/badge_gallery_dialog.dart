import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../domain/badges.dart';
import '../../domain/walk_session.dart';

class _BadgeCatalogEntry {
  const _BadgeCatalogEntry({
    required this.idPrefix,
    required this.icon,
    required this.name,
    required this.description,
  });

  /// Matched against an earned badge id as `'$idPrefix$petId'` - exact
  /// match, not just startsWith, so one pet's badges never light up
  /// another pet's tile when [walksForPet] accidentally includes more
  /// than one pet's walks.
  final String idPrefix;
  final IconData icon;
  final String Function(AppLocalizations l10n) name;
  final String Function(AppLocalizations l10n) description;
}

/// All current badge thresholds from evaluateBadges; exact pet-specific matching.
final List<_BadgeCatalogEntry> _walkBadgeCatalog = [
  _BadgeCatalogEntry(
    idPrefix: firstWalkBadgePrefix,
    icon: Icons.pets_rounded,
    name: (l10n) => l10n.walksBadgeNameFirstWalk,
    description: (l10n) => l10n.walksBadgeDescFirstWalk,
  ),
  _kmEntry(1, Icons.directions_walk_rounded),
  _kmEntry(5, Icons.directions_walk_rounded),
  _kmEntry(10, Icons.directions_run_rounded),
  _kmEntry(50, Icons.directions_run_rounded),
  _kmEntry(100, Icons.emoji_events_rounded),
  _BadgeCatalogEntry(
    idPrefix: singleWalkDuration30MinBadgePrefix,
    icon: Icons.timer_rounded,
    name: (l10n) => l10n.walksBadgeName30Min,
    description: (l10n) => l10n.walksBadgeDesc30Min,
  ),
  _BadgeCatalogEntry(
    idPrefix: singleWalkDuration1HourBadgePrefix,
    icon: Icons.timer_rounded,
    name: (l10n) => l10n.walksBadgeName1Hour,
    description: (l10n) => l10n.walksBadgeDesc1Hour,
  ),
  _BadgeCatalogEntry(
    idPrefix: sevenDayStreakBadgePrefix,
    icon: Icons.local_fire_department_rounded,
    name: (l10n) => l10n.walksBadgeNameStreak,
    description: (l10n) => l10n.walksBadgeDescStreak,
  ),
  _BadgeCatalogEntry(
    idPrefix: dawnWalkBadgePrefix,
    icon: Icons.wb_twilight_rounded,
    name: (l10n) => l10n.walksBadgeNameDawn,
    description: (l10n) => l10n.walksBadgeDescDawn,
  ),
  _BadgeCatalogEntry(
    idPrefix: nightWalkBadgePrefix,
    icon: Icons.nightlight_round,
    name: (l10n) => l10n.walksBadgeNameNight,
    description: (l10n) => l10n.walksBadgeDescNight,
  ),
  _walkCountEntry(10, Icons.looks_one_rounded),
  _walkCountEntry(30, Icons.looks_3_rounded),
  _walkCountEntry(50, Icons.military_tech_rounded),
  _walkCountEntry(100, Icons.emoji_events_rounded),
];

_BadgeCatalogEntry _kmEntry(int km, IconData icon) => _BadgeCatalogEntry(
      idPrefix: 'distance_${km}km_pet_',
      icon: icon,
      name: (l10n) => l10n.walksBadgeNameKm('$km'),
      description: (l10n) => l10n.walksBadgeDescKm('$km'),
    );

_BadgeCatalogEntry _walkCountEntry(int count, IconData icon) => _BadgeCatalogEntry(
      idPrefix: 'walks_${count}_pet_',
      icon: icon,
      name: (l10n) => l10n.walksBadgeNameWalkCount('$count'),
      description: (l10n) => l10n.walksBadgeDescWalkCount('$count'),
    );

/// Full-screen gallery of every badge, with explicit locked status
/// (owner request, 2026-09-29) - reuses evaluateBadges (badges.dart) rather
/// than any separate persisted "earned" state, since a badge is entirely a
/// function of [walksForPet]'s stored distance/duration/startedAt fields.
Future<void> showBadgeGalleryDialog(
  BuildContext context, {
  required String petId,
  required List<WalkSession> walksForPet,
}) {
  final earned = evaluateBadges(walksForPet).toSet();

  return showDialog<void>(
    context: context,
    builder: (context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.background,
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(title: context.l10n.walksBadgeGalleryTitle, showBack: true),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final available = constraints.maxWidth - 2 * AppSpacing.page;
                    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                    final columns = available >= 320 && scale <= 1.35 ? 2 : 1;
                    final width = (available - (columns - 1) * AppSpacing.md) / columns;
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.page),
                      children: [
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.md,
                          children: [
                            for (final entry in _walkBadgeCatalog)
                              SizedBox(
                                width: width,
                                child: _BadgeTile(
                                  entry: entry,
                                  earned: earned.contains('${entry.idPrefix}$petId'),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.entry, required this.earned});

  final _BadgeCatalogEntry entry;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: earned ? AppColors.secondarySoft : AppColors.surface,
        border: Border.all(color: earned ? AppColors.primary : AppColors.border, width: earned ? 2 : 1),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: earned ? AppColors.primary : AppColors.border,
              shape: BoxShape.circle,
            ),
            child: Icon(
              earned ? entry.icon : Icons.lock_outline_rounded,
              color: earned ? AppColors.onPrimary : AppColors.secondaryText,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            entry.name(context.l10n),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            entry.description(context.l10n),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );

    return Semantics(checked: earned, child: tile);
  }
}
