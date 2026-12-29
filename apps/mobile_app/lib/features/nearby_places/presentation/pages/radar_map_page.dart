import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../location/domain/coordinates.dart';
import '../../../location/domain/geo_math.dart';
import '../../../location/presentation/distance_label.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../radar_category.dart';
import '../widgets/radar_map.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import 'data_sources_page.dart';

/// Interactive radius map and the same real places as a list, so every place
/// can be reached without precise map gestures. Filtering is local only.
class RadarMapPage extends StatefulWidget {
  const RadarMapPage({
    super.key,
    required this.center,
    required this.radiusKm,
    required this.items,
  });

  final Coordinates center;
  final double radiusKm;
  final List<RadarMapItem> items;

  @override
  State<RadarMapPage> createState() => _RadarMapPageState();
}

class _RadarMapPageState extends State<RadarMapPage> {
  RadarCategory? _category;
  bool _listOnly = false;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final categories = RadarCategory.values.where(
      (category) => widget.items.any((item) => item.category == category),
    ).toList();
    final selected = categories.contains(_category) ? _category : null;
    final visible = widget.items.where(
      (item) => selected == null || item.category == selected,
    ).toList();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(
        title: t.placesMapTitle(
          formatKilometersIn(widget.radiusKm, UnitSettingsStore.instance.system),
        ),
        actions: [IconButton(
          key: const ValueKey('radar-map-list-toggle'),
          style: OutlineIconButton.tonalLook,
          tooltip: _listOnly ? t.placesShowMapAndList : t.placesShowListOnly,
          icon: Icon(_listOnly ? Icons.map_outlined : Icons.list_rounded),
          onPressed: () => setState(() => _listOnly = !_listOnly),
        )],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapHeight = math.min(350.0, constraints.maxHeight *
              (MediaQuery.textScalerOf(context).scale(14) > 18 ? .36 : .53));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (categories.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                    child: Row(
                      children: [
                        _RadarFilter(
                          key: const ValueKey('radar-filter-all'),
                          label: t.localEventsAll,
                          selected: selected == null,
                          onSelected: (_) => setState(() => _category = null),
                        ),
                        for (final category in categories) ...[
                          const SizedBox(width: AppSpacing.xs),
                          _RadarFilter(
                            key: ValueKey('radar-filter-${category.name}'),
                            label: category.label,
                            selected: selected == category,
                            onSelected: (active) => setState(() => _category = active ? category : null),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (!_listOnly) Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.large),
                    child: SizedBox(
                      height: mapHeight,
                      child: RadarMap(center: widget.center, radiusKm: widget.radiusKm, items: visible),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                    children: [
                      for (final item in visible) ...[
                        Semantics(
                          label: item.pending
                              ? t.placesMapMarkerPending(item.category.label, item.label)
                              : null,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: RadarCategoryBadge(category: item.category, pending: item.pending),
                            title: Text(item.label, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                            subtitle: Text(_itemSubtitle(item, widget.center), style: AppTextStyles.bodySmall),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: item.onTap,
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.info_outline_rounded),
                        title: Text(t.placesSourcesTitle, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const DataSourcesPage(),
                        )),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


/// Display the approximate straight-line distance from the very same map
/// reference and public marker coordinate, never a route or an inferred address.
String _itemSubtitle(RadarMapItem item, Coordinates center) {
  final meters = haversineMeters(center, item.location);
  return meters.isFinite && meters >= 0
      ? '${item.category.label} · ${formatDistance(meters)}'
      : item.category.label;
}

class _RadarFilter extends StatelessWidget {
  const _RadarFilter({super.key, required this.label, required this.selected, required this.onSelected});
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    labelStyle: AppTextStyles.caption.copyWith(
      color: selected ? AppColors.onPrimary : AppColors.text,
      fontWeight: FontWeight.w700,
    ),
    selected: selected,
    onSelected: onSelected,
    showCheckmark: false,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    backgroundColor: AppColors.secondarySoft,
    selectedColor: AppColors.primary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
    side: selected ? BorderSide.none : BorderSide(color: AppColors.borderStrong),
  );
}
