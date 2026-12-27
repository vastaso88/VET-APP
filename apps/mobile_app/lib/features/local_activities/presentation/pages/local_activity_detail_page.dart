import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import '../../../../shared/maps/map_tiles.dart';
import '../../../../shared/maps/map_attribution.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../l10n/l10n.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../../location/presentation/distance_label.dart';
import '../../domain/local_activity.dart';
import '../local_activity_labels.dart';
import '../../../../shared/widgets/page_header.dart';

class LocalActivityDetailPage extends StatelessWidget {
  const LocalActivityDetailPage({super.key, required this.activity, this.distanceMeters});

  final LocalActivity activity;
  final double? distanceMeters;

  @override
  Widget build(BuildContext context) {
    final dateLabel = localActivityDateRangeLabel(activity);
    final isEvent = activity.kind == LocalActivityKind.event;
    final start = activity.startsAt;
    final end = activity.endsAt;
    final timeLabel = start == null ? null : [
      TimeOfDay.fromDateTime(start).format(context),
      if (end != null) TimeOfDay.fromDateTime(end).format(context),
    ].join(' – ');
    final shortServiceDescription = !isEvent && activity.description != null && activity.description!.trim().isNotEmpty && activity.description!.length <= 100;
    final validLocation = activity.location.latitude.isFinite && activity.location.longitude.isFinite &&
      activity.location.latitude.abs() <= 85 && activity.location.longitude.abs() <= 180;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: localActivityKindLabel(activity.kind)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            if (isEvent) ...[
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(color: AppColors.secondarySoft, shape: BoxShape.circle),
                  child: ExcludeSemantics(child: Icon(Icons.event_available_rounded,
                    size: 64, color: AppColors.primary)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(activity.title, style: AppTextStyles.display, textAlign: TextAlign.center),
              if (dateLabel != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(dateLabel, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
              ],
            ] else
              AppCard(
                canvasStyle: CanvasCardStyle.mint,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activity.title, style: AppTextStyles.title),
                        if (dateLabel != null || timeLabel != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text([if (dateLabel != null) dateLabel, if (timeLabel != null) timeLabel].join(' · '), style: AppTextStyles.bodySmall),
                        ],
                        if (shortServiceDescription) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(activity.description!, style: AppTextStyles.bodySmall),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(context.l10n.commonBack),
                        ),
                      ],
                    )),
                    const SizedBox(width: AppSpacing.sm),
                    ExcludeSemantics(child: Icon(Icons.groups_rounded,
                      size: 46, color: AppColors.primary)),
                  ],
                ),
              ),
            if (!isEvent && validLocation) ...[
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.large),
                child: SizedBox(
                  height: 190,
                  child: _ServiceLocationMap(activity: activity),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (activity.category != null || distanceMeters != null) Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (activity.category != null)
                  DashboardBadge(label: activity.category!, tone: DashboardTone.neutral),
                if (distanceMeters != null)
                  DashboardBadge(
                    label: formatDistance(distanceMeters!),
                    icon: Icons.location_on_outlined,
                    tone: DashboardTone.primary,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isEvent && timeLabel != null) ...[
              _DetailLine(icon: Icons.schedule_rounded,
                label: timeLabel),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (activity.addressLabel != null)
              _DetailLine(icon: Icons.place_outlined, label: activity.addressLabel!),
            if (activity.description != null && !shortServiceDescription) ...[
              const SizedBox(height: AppSpacing.xl),
              AppCard(canvasStyle: CanvasCardStyle.paper,
                child: Text(activity.description!, style: AppTextStyles.body)),
            ],
          ],
        ),
      ),
    );
  }
}

/// A public venue's actual coordinate, never a fabricated surrounding POI or
/// a route. The marker is visible without map gestures and address stays text.
class _ServiceLocationMap extends StatelessWidget {
  const _ServiceLocationMap({required this.activity});
  final LocalActivity activity;

  @override
  Widget build(BuildContext context) {
    final point = latlong.LatLng(activity.location.latitude, activity.location.longitude);
    return FlutterMap(
      key: const ValueKey('service-location-map'),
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
              label: activity.title,
              child: Icon(Icons.location_on_rounded, color: AppColors.map.primary, size: 40),
            ),
          ),
        ]),
        const QuokkaMapAttribution(),
      ],
    );
  }
}

/// Rows remain vertically expandable for longer localized addresses and text scaling.
class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => AppCard(
    canvasStyle: CanvasCardStyle.row,
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Row(children: [
      ExcludeSemantics(child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: AppColors.primary),
      )),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Text(label, style: AppTextStyles.body)),
    ]),
  );
}
