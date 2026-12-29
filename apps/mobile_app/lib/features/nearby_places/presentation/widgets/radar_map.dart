import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/maps/map_tiles.dart';
import '../../../../shared/maps/map_point_pin.dart';
import '../../../location/domain/coordinates.dart';
import '../radar_category.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/maps/map_attribution.dart';

/// One marker on the radar map, whatever it stands for (an OpenStreetMap
/// place, an event, a user-submitted service).
class RadarMapItem {
  const RadarMapItem({
    required this.category,
    required this.location,
    required this.label,
    required this.onTap,
    this.pending = false,
  });

  final RadarCategory category;
  final Coordinates location;
  final String label;
  final VoidCallback onTap;

  /// A user report not yet confirmed: drawn hollow with a "?".
  final bool pending;
}

/// Zoom that roughly fits a circle of [radiusKm] in the map viewport.
double radarZoomForRadius(double radiusKm) {
  if (radiusKm <= 5) return 12.5;
  if (radiusKm <= 10) return 11.5;
  if (radiusKm <= 25) return 10;
  return 9;
}

class RadarMap extends StatelessWidget {
  const RadarMap({
    super.key,
    required this.center,
    required this.radiusKm,
    required this.items,
    this.interactive = true,
  });

  final Coordinates center;
  final double radiusKm;
  final List<RadarMapItem> items;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final centerPoint = latlong.LatLng(center.latitude, center.longitude);
    return FlutterMap(
      // Re-created when the radius changes so the new zoom is applied.
      key: ValueKey('radar-map-$radiusKm'),
      options: MapOptions(
        initialCenter: centerPoint,
        initialZoom: radarZoomForRadius(radiusKm),
        interactionOptions: InteractionOptions(
          flags: interactive
              ? InteractiveFlag.pinchZoom | InteractiveFlag.drag | InteractiveFlag.doubleTapZoom
              : InteractiveFlag.none,
        ),
      ),
      children: [
        quokkaTileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
        CircleLayer(
          circles: [
            CircleMarker(
              point: centerPoint,
              radius: radiusKm * 1000,
              useRadiusInMeter: true,
              color: AppColors.map.primary.withValues(alpha: 0.06),
              borderColor: AppColors.map.primary.withValues(alpha: 0.5),
              borderStrokeWidth: 1.5,
            ),
          ],
        ),
        _ClusteredMarkers(items: items, interactive: interactive),
        MarkerLayer(
          markers: [
            Marker(
              point: centerPoint,
              width: 20,
              height: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.map.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.onMedia, width: 3),
                ),
              ),
            ),
          ],
        ),
        const QuokkaMapAttribution(),
      ],
    );
  }
}

/// Every item of the radius is on the map; items that would overlap at
/// the current zoom are merged into one numbered marker instead of being
/// left out. Tapping a cluster zooms into it. Recomputed on every camera
/// change (MapCamera.of registers the dependency).
class _ClusteredMarkers extends StatelessWidget {
  const _ClusteredMarkers({required this.items, required this.interactive});

  final List<RadarMapItem> items;
  final bool interactive;

  /// Side, in screen pixels, of the grid cell items are merged within.
  static const _cellPixels = 44.0;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final controller = MapController.of(context);

    final cells = <(int, int), List<RadarMapItem>>{};
    for (final item in items) {
      final point = camera.projectAtZoom(
        latlong.LatLng(item.location.latitude, item.location.longitude),
      );
      final key = ((point.dx / _cellPixels).floor(), (point.dy / _cellPixels).floor());
      cells.putIfAbsent(key, () => []).add(item);
    }

    return MarkerLayer(
      markers: cells.values.map((group) {
        if (group.length == 1) {
          return _itemMarker(context, group.single);
        }
        final center = latlong.LatLng(
          group.map((item) => item.location.latitude).reduce((a, b) => a + b) / group.length,
          group.map((item) => item.location.longitude).reduce((a, b) => a + b) / group.length,
        );
        return Marker(
          point: center,
          width: 44,
          height: 44,
          child: Semantics(
            label: context.l10n.placesMapClusterSemantics(group.length),
            button: interactive,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: interactive ? () => controller.move(center, camera.zoom + 2) : null,
              child: Center(child: Container(
                width: 36, height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.map.text,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.onMedia, width: 2),
                ),
                child: Text(
                  '${group.length}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onMedia,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )),
            ),
          ),
        );
      }).toList(),
    );
  }

  Marker _itemMarker(BuildContext context, RadarMapItem item) {
    return Marker(
      point: latlong.LatLng(item.location.latitude, item.location.longitude),
      width: 44,
      height: 44,
      // In flutter_map v8 a top-centred marker is above its coordinate.
      // The visible tip is at the bottom centre, never a displaced location.
      alignment: Alignment.topCenter,
      rotate: true,
      child: Semantics(
        label: item.pending
            ? context.l10n.placesMapMarkerPending(item.category.label, item.label)
            : context.l10n.placesMapMarker(item.category.label, item.label),
        button: interactive,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? item.onTap : null,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              MapPointPin(
                fill: item.pending ? AppColors.onMedia : item.category.mapColor,
                outline: item.pending ? item.category.mapColor : AppColors.onMedia,
                ink: item.pending ? item.category.mapColor : AppColors.onMedia,
                icon: item.category.icon,
              ),
              if (item.pending)
                const Positioned(top: 0, right: 0, child: RadarPendingMark(size: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which symbol/color means what, limited to the categories on screen.
class RadarLegend extends StatelessWidget {
  const RadarLegend({super.key, required this.categories});

  final Iterable<RadarCategory> categories;

  @override
  Widget build(BuildContext context) {
    final ordered = RadarCategory.values.where(categories.contains).toList();
    if (ordered.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: ordered
          .map(
            (category) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(category.icon, color: category.color, size: 16),
                const SizedBox(width: AppSpacing.xs),
                Text(category.label, style: AppTextStyles.caption),
              ],
            ),
          )
          .toList(),
    );
  }
}

/// A public venue's actual coordinate, never a fabricated surrounding POI or
/// a route. The marker is visible without map gestures and address stays text.
class PublicVenueMap extends StatelessWidget {
  const PublicVenueMap({super.key, required this.coordinates, required this.label, this.mapKey});
  final Coordinates coordinates;
  final String label;
  final Key? mapKey;

  @override
  Widget build(BuildContext context) {
    final point = latlong.LatLng(coordinates.latitude, coordinates.longitude);
    return FlutterMap(
      key: mapKey,
      options: MapOptions(
        initialCenter: point,
        initialZoom: 15,
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
      ),
      children: [
        quokkaTileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
        MarkerLayer(markers: [
          Marker(
            point: point,
            width: 44,
            height: 44,
            child: Semantics(
              label: label,
              child: Icon(Icons.location_on_rounded, color: AppColors.map.primary, size: 40),
            ),
          ),
        ]),
        const QuokkaMapAttribution(),
      ],
    );
  }
}

