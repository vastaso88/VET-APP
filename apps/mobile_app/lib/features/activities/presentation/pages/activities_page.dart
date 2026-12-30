import 'dart:math' as math;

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

/// What there is to do outside the animals' pages: one band of colour each, all of them
/// on one screen (owner, 2026-12-28). Only very large text, or a very small phone,
/// makes the page scroll.
class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key, this.travelCardsRepository});

  /// Tests pass a fake; the app reads the real backend.
  final TravelCardsRepository? travelCardsRepository;

  /// A band is never lower than this, nor higher.
  static const _lowest = 58.0;
  static const _highest = 124.0;

  @override
  Widget build(BuildContext context) {
    void open(String name) => Navigator.of(context).push(restorableRoute<void>(name));
    void push(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

    final l10n = context.l10n;
    final entries = <_Entry>[
      _Entry(
        color: AppBandColors.coral,
        icon: Icons.calendar_month_outlined,
        title: l10n.calendarTitle,
        onTap: () => open('calendar'),
        face: true,
      ),
      _Entry(
        color: AppBandColors.lagoon,
        icon: Icons.place_outlined,
        title: l10n.activitiesNearbyTitle,
        onTap: () => open('local_events'),
      ),
      _Entry(
        color: AppBandColors.sunny,
        icon: Icons.event_outlined,
        title: l10n.activitiesEventsTitle,
        onTap: () => open('events'),
      ),
      _Entry(
        color: AppColors.background,
        on: AppColors.text,
        disc: AppColors.secondarySoft,
        onDisc: AppColors.text,
        night: AppColors.onInk,
        icon: Icons.newspaper_outlined,
        title: l10n.petNewsTitle,
        onTap: () => open('news_feed'),
      ),
      _Entry(
        color: AppBandColors.leaf,
        icon: Icons.photo_library_outlined,
        title: l10n.activitiesGalleryTitle,
        onTap: () => open('gallery_folders'),
      ),
      _Entry(
        color: AppBandColors.coral,
        icon: Icons.storefront_outlined,
        title: l10n.activitiesMarketplaceTitle,
        onTap: () => open('marketplace'),
      ),
      _Entry(
        color: AppColors.brandBand,
        on: AppColors.onInk,
        disc: AppBandColors.sunny,
        night: AppBandColors.sunny,
        icon: Icons.public,
        title: l10n.aroundWorldTitle,
        onTap: () => push(TravelGuidePage(repository: travelCardsRepository)),
      ),
      // Frozen (owner, 2026-11-16): the code stays, nothing reaches it.
      if (_petFriendEnabled)
        _Entry(
          color: AppColors.background,
          on: AppColors.text,
          icon: Icons.favorite_outline,
          title: l10n.activitiesPetFriendTitle,
          subtitle: l10n.activitiesComingSoonBadge,
          onTap: () => push(ComingSoonPage(
            title: l10n.activitiesPetFriendTitle,
            icon: Icons.favorite_outline,
            description: l10n.activitiesPetFriendDescription,
          )),
        ),
    ];
    return IslandPage.sliver(
      header: PageHeader(
        title: l10n.activitiesTitle,
        root: true,
        showBack: false,
        waveColor: IslandBand.groundOf(entries.first.color),
      ),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final room = constraints.viewportMainAxisExtent -
              constraints.precedingScrollExtent -
              MediaQuery.paddingOf(context).bottom;
          // Whole pixels, or seven roundings make a page that scrolls by a hair.
          final height = (room / entries.length).floorToDouble().clamp(_lowest, _highest);
          // A long title («Mercadillo de segunda mano») stays on one line, or its band grows
          // and the page scrolls. Not with very large text: it would undo the enlargement.
          final lines = MediaQuery.textScalerOf(context).scale(10) > 15 ? 2 : 1;
          return SliverToBoxAdapter(child: _bands(entries, height, lines));
        },
      ),
    );
  }

  static Widget _bands(List<_Entry> entries, double height, int titleLines) {
    // 0 on the smallest phone, 1 where there is room for the full measures.
    final roomy = ((height - _lowest) / (107 - _lowest)).clamp(0.0, 1.0);
    double between(double low, double high) => low + (high - low) * roomy;
    final wave = between(14, 26);
    final radius = math.min(28.0, (height - wave - 10) / 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in entries.indexed)
          IslandBand(
            color: entry.color,
            edge: entry.crest,
            on: entry.on ?? AppBandColors.on,
            next: index + 1 < entries.length ? entries[index + 1].color : AppColors.background,
            waveSecond: index.isEven,
            wave: wave,
            minHeight: height,
            titleSize: between(20, 26),
            titleLines: titleLines,
            title: entry.title,
            subtitle: entry.subtitle,
            onTap: entry.onTap,
            // Very large text needs its room.
            face: entry.face && titleLines == 1
                ? QuokkaFace(
                    mood: QuokkaMood.curious,
                    hat: QuokkaHat.of(AppColors.scene.scene),
                    width: between(40, 58),
                  )
                : null,
            trailing: CircleAvatar(
              radius: radius,
              // By night the disc carries the colour of the band.
              backgroundColor: AppColors.isDark ? entry.crest : entry.disc ?? AppColors.onInk,
              child: Icon(
                entry.icon,
                size: radius * 0.96,
                color: AppColors.isDark ? AppColors.ink : entry.onDisc ?? AppColors.ink,
              ),
            ),
          ),
      ],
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
    this.night,
    this.face = false,
  });

  final Color color;
  final Color? on;
  final Color? disc;
  final Color? onDisc;

  /// Crest and disc in the dark theme, when [color] is not one of the bands.
  final Color? night;
  Color get crest => night ?? color;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool face;
  final VoidCallback onTap;
}
