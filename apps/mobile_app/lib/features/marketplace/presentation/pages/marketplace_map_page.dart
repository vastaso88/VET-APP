import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../dog_walks/presentation/walk_labels.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../dog_walks/presentation/widgets/walk_map_style.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../../location/domain/coordinates.dart';
import '../../data/marketplace_repository.dart';
import '../../domain/listing_filters.dart';
import '../marketplace_labels.dart';
import '../widgets/listing_category_artwork.dart';
import 'listing_detail_page.dart';
import '../widgets/marketplace_section_tabs.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/maps/map_point_pin.dart';

/// Milano center, the same fallback the marketplace list uses when nothing
/// else gives the map a center.
const _fallbackCenter = Coordinates(latitude: 45.4642, longitude: 9.1900);

/// Zoom that roughly fits a circle of [radiusKm] in the viewport.
double marketplaceZoomForRadius(double? radiusKm) {
  if (radiusKm == null) return 11;
  if (radiusKm <= 2) return 13.5;
  if (radiusKm <= 5) return 12.5;
  if (radiusKm <= 10) return 11.5;
  return 10;
}

/// Listings that share one map point. Positions are snapped to the ~1 km
/// grid, so every listing of the same cell lands on the same coordinate:
/// one marker with a count instead of markers stacked on top of each other.
class ListingCluster {
  const ListingCluster(this.location, this.matches);

  final Coordinates location;
  final List<ListingMatch> matches;
}

List<ListingCluster> clusterListingsByLocation(List<ListingMatch> matches) {
  final byLocation = <Coordinates, List<ListingMatch>>{};
  for (final match in matches) {
    byLocation.putIfAbsent(match.listing.location, () => []).add(match);
  }
  return byLocation.entries.map((entry) => ListingCluster(entry.key, entry.value)).toList();
}

/// The already-filtered listings (same filter as the list page) on a map.
/// Basemap and attribution come from walk_map_style.dart, the app-wide map
/// style switch, so this map always matches the walk maps. Pops `true` when
/// a listing was changed from a detail page.
class MarketplaceMapPage extends StatefulWidget {
  const MarketplaceMapPage({
    super.key,
    required this.matches,
    this.reference,
    this.radiusKm,
    this.repository,
    this.onSectionSelected,
  });

  final List<ListingMatch> matches;
  final Coordinates? reference;
  final double? radiusKm;
  final MarketplaceRepository? repository;
  final ValueChanged<MarketplaceSection>? onSectionSelected;

  @override
  State<MarketplaceMapPage> createState() => _MarketplaceMapPageState();
}

class _MarketplaceMapPageState extends State<MarketplaceMapPage> {
  Future<void> _openCluster(ListingCluster cluster) async {
    if (cluster.matches.length == 1) {
      await _openListing(cluster.matches.single);
      return;
    }
    final picked = await showModalBottomSheet<ListingMatch>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
          children: [
            Text(
              context.l10n.marketplaceMapClusterTitle(cluster.matches.length),
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.md),
            ...cluster.matches.map(
              (match) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: DashboardListRow(
                  title: match.listing.title,
                  subtitle:
                      [
                    listingCategoryLabel(match.listing.category),
                    listingPriceLabel(match.listing.priceCents, country: match.listing.country),
                    if (isForeignListing(match.listing)) countryFlag(match.listing.country),
                  ].join(' · '),
                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
                  onTap: () => Navigator.of(context).pop(match),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) await _openListing(picked);
  }

  Future<void> _openListing(ListingMatch match) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ListingDetailPage(
          listing: match.listing,
          distanceMeters: match.distanceMeters,
          repository: widget.repository,
        ),
      ),
    );
    // The list behind owns the data: go back so it reloads.
    if (changed == true && mounted) Navigator.of(context).pop(true);
  }

  Coordinates _center() {
    if (widget.reference != null) return widget.reference!;
    if (widget.matches.isEmpty) return _fallbackCenter;
    final latitudes = widget.matches.map((match) => match.listing.location.latitude);
    final longitudes = widget.matches.map((match) => match.listing.location.longitude);
    return Coordinates(
      latitude: latitudes.reduce((a, b) => a + b) / widget.matches.length,
      longitude: longitudes.reduce((a, b) => a + b) / widget.matches.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final center = _center();
    final centerPoint = latlong.LatLng(center.latitude, center.longitude);
    final clusters = clusterListingsByLocation(widget.matches);
    final reference = widget.reference;
    final radiusKm = widget.radiusKm;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.marketplaceMapHeading),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.onSectionSelected != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: MarketplaceSectionTabs(selected: MarketplaceSection.map, showMap: true,
                  onSelected: (section) {
                    widget.onSectionSelected!(section);
                    Navigator.of(context).pop();
                  }),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Text(
                widget.matches.isEmpty
                    ? context.l10n.marketplaceMapEmpty
                    : context.l10n.marketplaceMapSummary(widget.matches.length),
                style: AppTextStyles.caption,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.large),
                child: SizedBox(
                  height: math.min(380.0, constraints.maxHeight *
                      (MediaQuery.textScalerOf(context).scale(14) > 18 ? .32 : .53)),
                  child: FlutterMap(
            options: MapOptions(
              initialCenter: centerPoint,
              initialZoom: marketplaceZoomForRadius(radiusKm),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom |
                    InteractiveFlag.drag |
                    InteractiveFlag.doubleTapZoom |
                    InteractiveFlag.scrollWheelZoom,
              ),
            ),
            children: [
              buildWalkTileLayer(),
              if (reference != null && radiusKm != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: latlong.LatLng(reference.latitude, reference.longitude),
                      radius: radiusKm * 1000,
                      useRadiusInMeter: true,
                      color: AppColors.map.primary.withValues(alpha: 0.06),
                      borderColor: AppColors.map.primary.withValues(alpha: 0.5),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (reference != null)
                    Marker(
                      point: latlong.LatLng(reference.latitude, reference.longitude),
                      width: 18,
                      height: 18,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.map.info,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.onMedia, width: 3),
                        ),
                      ),
                    ),
                  ...clusters.map(
                    (cluster) => Marker(
                      point: latlong.LatLng(cluster.location.latitude, cluster.location.longitude),
                      width: 44,
                      height: 44,
                      // Single listings point to their existing privacy-snapped cell.
                      alignment: cluster.matches.length == 1 ? Alignment.topCenter : Alignment.center,
                      rotate: true,
                      child: _ClusterMarker(
                        cluster: cluster,
                        onTap: () => _openCluster(cluster),
                      ),
                    ),
                  ),
                ],
              ),
              buildWalkMapAttribution(),
            ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                itemCount: widget.matches.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final match = widget.matches[index];
                  final listing = match.listing;
                  return LayoutBuilder(builder: (context, rowConstraints) {
                    final compact = rowConstraints.maxWidth < 310 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18;
                    final price = listingPriceLabel(listing.priceCents, country: listing.country);
                    final distance = walkDistanceLabel(match.distanceMeters);
                    return ListTile(
                      key: ValueKey('market-map-listing-${listing.id}'),
                      contentPadding: EdgeInsets.zero,
                      leading: ListingCategoryArtwork(listing: listing, size: 36),
                      title: Text(listing.title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        if (compact) price,
                        distance,
                        if (isForeignListing(listing)) listing.country.toUpperCase(),
                      ].join(' · ')),
                      trailing: compact
                          ? const Icon(Icons.chevron_right_rounded)
                          : Row(mainAxisSize: MainAxisSize.min, children: [
                              Text(price, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(Icons.chevron_right_rounded),
                            ]),
                      onTap: () => _openListing(match),
                    );
                  });
                },
              ),
            ),
          ],
        )),
      ),
    );
  }
}

class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({required this.cluster, required this.onTap});

  final ListingCluster cluster;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = cluster.matches.length;
    final single = count == 1 ? cluster.matches.single.listing : null;
    return Semantics(
      button: true,
      label: single?.title ?? context.l10n.marketplaceListingsCount(count),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: single != null
            ? Align(alignment: Alignment.bottomCenter, child: MapPointPin(
                fill: AppColors.map.primary,
                outline: AppColors.onMedia,
                ink: AppColors.onMedia,
                icon: listingCategoryIcon(single.category),
              ))
            : Container(
                decoration: BoxDecoration(
                  color: AppColors.map.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.onMedia, width: 2.5),
                  boxShadow: [BoxShadow(color: AppColors.map.shadow, blurRadius: 6)],
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: AppTextStyles.button.copyWith(color: AppColors.onMedia),
                ),
              ),
      ),
    );
  }
}
