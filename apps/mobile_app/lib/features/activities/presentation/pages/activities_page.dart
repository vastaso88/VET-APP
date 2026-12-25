import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/launch/restorable_pages.dart';
import '../../../../design_system/island/island_band.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/coming_soon_page.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../travel_guide/data/travel_cards_repository.dart';
import '../../../travel_guide/presentation/pages/travel_guide_page.dart';

/// The "Pet friend" entry is frozen: set to true to bring it back.
const _petFriendEnabled = false;

/// What there is to do outside the animals' pages: one band of colour each.
class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key, this.travelCardsRepository});

  /// Tests pass a fake; the app reads the real backend.
  final TravelCardsRepository? travelCardsRepository;

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage> {
  /// "Around the world": shown only once at least one approved travel card exists
  /// (docs/product/18 §9): a section without verified cards would be an offer of
  /// information nobody has checked. While the cards load, or if they cannot be
  /// reached, the row is simply not there.
  bool _aroundWorld = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lookForTravelCards());
  }

  Future<void> _lookForTravelCards() async {
    try {
      final cards =
          await (widget.travelCardsRepository ?? BackendTravelCardsRepository()).fetchAll();
      if (mounted && cards.isNotEmpty) setState(() => _aroundWorld = true);
    } on TravelCardsUnavailable {
      // No row.
    }
  }

  void _open(String name) => Navigator.of(context).push(restorableRoute<void>(name));

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = <_Entry>[
      _Entry(
        color: AppBandColors.shown(AppBandColors.coral),
        icon: Icons.calendar_month_outlined,
        title: l10n.calendarTitle,
        onTap: () => _open('calendar'),
        face: true,
      ),
      _Entry(
        color: AppBandColors.shown(AppBandColors.lagoon),
        icon: Icons.place_outlined,
        title: l10n.activitiesNearbyTitle,
        onTap: () => _open('local_events'),
      ),
      _Entry(
        color: AppBandColors.shown(AppBandColors.sunny),
        icon: Icons.event_outlined,
        title: l10n.activitiesEventsTitle,
        onTap: () => _open('events'),
      ),
      _Entry(
        color: AppColors.background,
        on: AppColors.text,
        disc: AppColors.secondarySoft,
        onDisc: AppColors.text,
        icon: Icons.newspaper_outlined,
        title: l10n.petNewsTitle,
        onTap: () => _open('news_feed'),
      ),
      _Entry(
        color: AppBandColors.shown(AppBandColors.leaf),
        icon: Icons.photo_library_outlined,
        title: l10n.activitiesGalleryTitle,
        onTap: () => _open('gallery_folders'),
      ),
      _Entry(
        color: AppBandColors.shown(AppBandColors.coral),
        icon: Icons.storefront_outlined,
        title: l10n.activitiesMarketplaceTitle,
        onTap: () => _open('marketplace'),
      ),
      if (_aroundWorld)
        _Entry(
          color: AppColors.brandBand,
          on: AppColors.onInk,
          disc: AppBandColors.sunny,
          icon: Icons.public,
          title: l10n.aroundWorldTitle,
          onTap: () => _push(TravelGuidePage(repository: widget.travelCardsRepository)),
        ),
      // Frozen (owner, 2026-11-16): the code stays, nothing reaches it.
      if (_petFriendEnabled)
        _Entry(
          color: AppColors.background,
          on: AppColors.text,
          icon: Icons.favorite_outline,
          title: l10n.activitiesPetFriendTitle,
          subtitle: l10n.activitiesComingSoonBadge,
          onTap: () => _push(ComingSoonPage(
            title: l10n.activitiesPetFriendTitle,
            icon: Icons.favorite_outline,
            description: l10n.activitiesPetFriendDescription,
          )),
        ),
    ];
    return IslandPage(
      header: PageHeader(
        title: l10n.activitiesTitle,
        root: true,
        showBack: false,
        waveColor: entries.first.color,
      ),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, entry) in entries.indexed)
            IslandBand(
              color: entry.color,
              on: entry.on ?? AppBandColors.on,
              next: index + 1 < entries.length ? entries[index + 1].color : AppColors.background,
              waveSecond: index.isEven,
              minHeight: 107,
              title: entry.title,
              subtitle: entry.subtitle,
              onTap: entry.onTap,
              face: entry.face
                  ? QuokkaFace(
                      mood: QuokkaMood.curious,
                      hat: QuokkaHat.of(AppColors.scene.scene),
                      width: 58,
                    )
                  : null,
              trailing: CircleAvatar(
                radius: 28,
                backgroundColor: entry.disc ?? AppColors.onInk,
                child: Icon(entry.icon, size: 27, color: entry.onDisc ?? AppColors.ink),
              ),
            ),
        ],
      ),
    );
  }
}

class _Entry {
  const _Entry({
    required this.color,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.on,
    this.disc,
    this.onDisc,
    this.face = false,
  });

  final Color color;
  final Color? on;
  final Color? disc;
  final Color? onDisc;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool face;
  final VoidCallback onTap;
}
