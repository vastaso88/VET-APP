import 'package:flutter/material.dart';

import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../shared/widgets/app_card.dart';
import '../walk_labels.dart';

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
    this.art,
  });

  /// Matched against an earned badge id as `'$idPrefix$petId'` - exact
  /// match, not just startsWith, so one pet's badges never light up
  /// another pet's tile when [walksForPet] accidentally includes more
  /// than one pet's walks.
  final String idPrefix;
  final IconData icon;
  final CanvasArt? art;
  final String Function(AppLocalizations l10n) name;
  final String Function(AppLocalizations l10n) description;
}

/// All current badge thresholds from evaluateBadges; exact pet-specific matching.
final List<_BadgeCatalogEntry> _walkBadgeCatalog = [
  _BadgeCatalogEntry(
    idPrefix: firstWalkBadgePrefix,
    icon: Icons.pets_rounded,
    art: CanvasArt.walk,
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
      art: CanvasArt.pin,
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
  String? petName,
  required List<WalkSession> walksForPet,
}) {
  final completed = walksForPet.where((walk) => walk.petId == petId && walk.status == WalkStatus.completed).toList()
    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final earned = evaluateBadges(completed).toSet();
  final recent = _latestUnlock(completed, earned);
  final unlockDates = <String, DateTime>{
    for (final id in earned)
      if (_latestUnlock(completed, {id}) case final unlock?) id: unlock.$2,
  };
  // Keep the entire threshold catalogue, with achieved badges first.
  final orderedCatalog = [
    for (final entry in _walkBadgeCatalog)
      if (earned.contains('${entry.idPrefix}$petId')) entry,
    for (final entry in _walkBadgeCatalog)
      if (!earned.contains('${entry.idPrefix}$petId')) entry,
  ];

  return showDialog<void>(
    context: context,
    builder: (context) {
      return Dialog.fullscreen(
        backgroundColor: AppColors.background,
        child: SafeArea(
          child: Column(
            children: [
              PageHeader(title: context.l10n.walksAchievementsTitle, showBack: true),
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
                        if (recent != null) ...[
                          _LatestBadgeCard(
                            entries: _walkBadgeCatalog.where((entry) =>
                                recent.$1.contains('${entry.idPrefix}$petId')).toList(),
                            date: recent.$2,
                            petName: petName,
                            onOpen: () => _showBadgeDetails(context,
                              _walkBadgeCatalog.where((entry) => recent.$1.contains('${entry.idPrefix}$petId')).toList(),
                              unlockDates, petId),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                        Semantics(header: true, child: Text(context.l10n.walksBadgeCollection, style: AppTextStyles.title)),
                        const SizedBox(height: AppSpacing.sm),
                        for (var start = 0; start < orderedCatalog.length; start += columns) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var column = 0; column < columns; column++) ...[
                                  if (column > 0) const SizedBox(width: AppSpacing.md),
                                  SizedBox(
                                    width: width,
                                    child: start + column < orderedCatalog.length
                                        ? _BadgeTile(
                                            entry: orderedCatalog[start + column],
                                            earned: earned.contains('${orderedCatalog[start + column].idPrefix}$petId'),
                                            date: unlockDates['${orderedCatalog[start + column].idPrefix}$petId'],
                                            onOpen: () => _showBadgeDetails(context, [orderedCatalog[start + column]], unlockDates, petId),
                                          )
                                        : null,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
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

/// All unlocked badges are computed from completed walk history, never from
/// fabricated dates or a second badge store. Binary search the earliest prefix
/// containing every currently earned badge to find the newest unlock.
(Set<String>, DateTime)? _latestUnlock(List<WalkSession> ordered, Set<String> all) {
  if (ordered.isEmpty || all.isEmpty) return null;
  var low = 1;
  var high = ordered.length;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    final partial = evaluateBadges(ordered.take(mid).toList()).toSet();
    if (partial.containsAll(all)) {
      high = mid;
    } else {
      low = mid + 1;
    }
  }
  final before = evaluateBadges(ordered.take(low - 1).toList()).toSet();
  return (all.difference(before), ordered[low - 1].startedAt);
}

Future<void> _showBadgeDetails(BuildContext context, List<_BadgeCatalogEntry> entries,
    Map<String, DateTime> unlockDates, String petId) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    scrollable: true,
    title: Text(context.l10n.walksAchievementsTitle),
    content: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      for (final entry in entries) ...[
        Text(entry.name(context.l10n), style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.xs),
        Text(entry.description(context.l10n)),
        const SizedBox(height: AppSpacing.xs),
        if (unlockDates['${entry.idPrefix}$petId'] case final date?)
          Text(walkDateLabel(date), style: AppTextStyles.bodySmall)
        else Text(context.l10n.walksAchievementLocked, style: AppTextStyles.bodySmall),
        const SizedBox(height: AppSpacing.md),
      ],
    ]),
    actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonClose))],
  ),
);

class _LatestBadgeCard extends StatelessWidget {
  const _LatestBadgeCard({required this.entries, required this.date, required this.petName, required this.onOpen});

  final List<_BadgeCatalogEntry> entries;
  final DateTime date;
  final String? petName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (entries.isNotEmpty)
                      Text(entries.first.name(context.l10n),
                          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                    if (entries.length > 1)
                      Tooltip(
                        message: entries.skip(1).map((entry) => entry.name(context.l10n)).join(', '),
                        child: Text('+${entries.length - 1}',
                            key: const ValueKey('walk-achievement-latest-more'),
                            style: AppTextStyles.bodySmall),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [if (petName?.trim().isNotEmpty ?? false) petName!.trim(), walkDateLabel(date)].join(' · '),
                  key: const ValueKey('walk-achievement-latest-context'),
                  style: AppTextStyles.bodySmall,
                ),
                TextButton.icon(key: const ValueKey('walk-achievement-latest-open'),
                  onPressed: onOpen, iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(context.l10n.walksAchievementOpen)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const ExcludeSemantics(child: CanvasArtwork(CanvasArt.award, size: 78)),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.entry, required this.earned, required this.date, required this.onOpen});

  final _BadgeCatalogEntry entry;
  final bool earned;
  final DateTime? date;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: earned ? AppColors.secondarySoft : AppColors.surface,
        border: Border.all(color: earned ? AppColors.secondaryMid : AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(children: [
            if (earned && entry.art != null)
              CanvasArtwork(entry.art!, size: 42)
            else
              ExcludeSemantics(child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: earned ? AppColors.secondaryMid : AppColors.backgroundDeep,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                earned ? entry.icon : Icons.lock_outline_rounded,
                color: earned ? AppColors.text : AppColors.secondaryText,
                size: 24,
              ),
            )),
            const Spacer(),
            ExcludeSemantics(child: Icon(Icons.north_east_rounded,
              size: 17, color: AppColors.secondaryText)),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text(
            entry.name(context.l10n),
            textAlign: TextAlign.start,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            date == null ? entry.description(context.l10n) : walkDateLabel(date!),
            textAlign: TextAlign.start,
            style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );

    return Semantics(checked: earned, button: true, child: InkWell(
      key: ValueKey('walk-achievement-${entry.idPrefix}'),
      borderRadius: BorderRadius.circular(AppRadii.large),
      onTap: onOpen,
      child: tile,
    ));
  }
}
