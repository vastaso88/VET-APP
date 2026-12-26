import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/canvas/canvas_feature.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/coming_soon_page.dart';
import '../../../../app/launch/restorable_pages.dart';
import '../../../travel_guide/data/travel_cards_repository.dart';
import '../../../location/data/location_preference_store.dart';
import '../../../location/domain/coordinates.dart';
import '../../../travel_guide/presentation/pages/travel_guide_page.dart';
import '../../../../shared/widgets/page_header.dart';

/// The "Pet friend" entry is frozen: set to true to bring it back.
const _petFriendEnabled = false;

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key, this.travelCardsRepository});

  /// Tests pass a fake; the app reads the real backend.
  final TravelCardsRepository? travelCardsRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            PageHeader.top,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            PageHeader(
              title: context.l10n.activitiesTitle,
              root: true,
              showBack: false,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 7),
            const _NearbyFeature(),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, constraints) {
              final items = [
                CanvasFeature(key: const ValueKey('canvas-activity-events'), art: CanvasArt.calendar, compact: true, warm: true, title: context.l10n.activitiesEventsTitle, subtitle: context.l10n.eventsWindowDefault(30), onTap: () => Navigator.of(context).push(restorableRoute<void>('events'))),
                CanvasFeature(key: const ValueKey('canvas-activity-news'), art: CanvasArt.news, compact: true, warm: false, title: context.l10n.petNewsTitle, subtitle: context.l10n.canvasNewsForYou, onTap: () => Navigator.of(context).push(restorableRoute<void>('news_feed'))),
                CanvasFeature(key: const ValueKey('canvas-activity-gallery'), art: CanvasArt.gallery, compact: true, warm: false, title: context.l10n.activitiesGalleryTitle, subtitle: context.l10n.settingsSectionPhotosVideos, onTap: () => Navigator.of(context).push(restorableRoute<void>('gallery_folders'))),
                CanvasFeature(key: const ValueKey('canvas-activity-marketplace'), art: CanvasArt.bag, compact: true, warm: true, title: context.l10n.canvasMarket, subtitle: context.l10n.canvasUsedItems, onTap: () => Navigator.of(context).push(restorableRoute<void>('marketplace'))),
              ];
              final twoColumns = constraints.maxWidth >= 280 && MediaQuery.textScalerOf(context).scale(16) <= 23;
              if (!twoColumns) {
                return Column(children: [
                  for (final tile in items) Padding(padding:const EdgeInsets.only(bottom:12), child:tile),
                ]);
              }
              return Column(children: [
                for (var i=0;i<items.length;i+=2) ...[
                  IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    Expanded(child:items[i]), const SizedBox(width:12), Expanded(child:items[i+1]),
                  ])),
                  if(i+2<items.length) const SizedBox(height:12),
                ],
              ]);
            }),
            const SizedBox(height: 12),
            _AroundWorldRow(repository: travelCardsRepository),
            // Frozen (owner, 2026-11-16): the code stays, nothing reaches it.
            if (_petFriendEnabled)
              _ActivityRow(
                icon: Icons.favorite_outline,
                iconTone: AppColors.secondaryStrong,
                title: context.l10n.activitiesPetFriendTitle,
                subtitle: context.l10n.activitiesPetFriendSubtitle,
                badge: context.l10n.activitiesComingSoonBadge,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ComingSoonPage(
                      title: context.l10n.activitiesPetFriendTitle,
                      icon: Icons.favorite_outline,
                      description: context.l10n.activitiesPetFriendDescription,
                    ),
                  ),
                ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Only show the locally saved city when residence is the chosen reference.
/// Never request GPS or display a street address on this dashboard.
class _NearbyFeature extends StatefulWidget {
  const _NearbyFeature();

  @override
  State<_NearbyFeature> createState() => _NearbyFeatureState();
}

class _NearbyFeatureState extends State<_NearbyFeature> {
  @override
  void initState() {
    super.initState();
    unawaited(LocationPreferenceStore.instance.ensureLoaded());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: LocationPreferenceStore.instance,
        builder: (context, _) {
          final preference = LocationPreferenceStore.instance.preference;
          final city = preference.mode == LocationMode.homeResidence && preference.home != null
              ? preference.homeCity?.trim() : null;
          return CanvasFeature(
            key: const ValueKey('canvas-activity-nearby'),
            art: CanvasArt.pin,
            title: context.l10n.activitiesNearbyTitle,
            subtitle: city != null && city.isNotEmpty ? city : context.l10n.activitiesNearbySubtitle,
            actionLabel: context.l10n.canvasExploreMap,
            onTap: () => Navigator.of(context).push(restorableRoute<void>('local_events')),
          );
        },
      );
}

/// "Around the world": shown only once at least one approved travel card exists
/// (docs/product/18 §9): a section without verified cards would be an offer of
/// information nobody has checked. While the cards load, or if they cannot be
/// reached, the row is simply not there.
class _AroundWorldRow extends StatefulWidget {
  const _AroundWorldRow({this.repository});

  final TravelCardsRepository? repository;

  @override
  State<_AroundWorldRow> createState() => _AroundWorldRowState();
}

class _AroundWorldRowState extends State<_AroundWorldRow> {
  late final Future<bool> _available = _check();

  Future<bool> _check() async {
    try {
      final cards = await (widget.repository ?? BackendTravelCardsRepository()).fetchAll();
      return cards.isNotEmpty;
    } on TravelCardsUnavailable {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _available,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return ListTile(
          key: const ValueKey('canvas-activity-travel'),
          contentPadding: EdgeInsets.zero,
          leading: const CanvasArtwork(CanvasArt.plane, size: 44),
          title: Text(context.l10n.aroundWorldTitle,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(context.l10n.aroundWorldActivitySubtitle, style: AppTextStyles.bodySmall),
          trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TravelGuidePage(repository: widget.repository),
            ),
          ),
        );
      },
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.iconTone,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final Color iconTone;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconTone.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                ),
                child: Icon(icon, color: iconTone, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              badge!,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
