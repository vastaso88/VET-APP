import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../location/domain/coordinates.dart';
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
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapHeight = math.min(380.0, constraints.maxHeight * 0.53);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (categories.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(t.localEventsAll),
                          selected: selected == null,
                          onSelected: (_) => setState(() => _category = null),
                        ),
                        for (final category in categories) ...[
                          const SizedBox(width: AppSpacing.sm),
                          ChoiceChip(
                            label: Text(category.label),
                            selected: selected == category,
                            onSelected: (active) => setState(() => _category = active ? category : null),
                          ),
                        ],
                      ],
                    ),
                  ),
                Padding(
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
                            title: Text(item.label),
                            subtitle: Text(item.category.label),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: item.onTap,
                          ),
                        ),
                        const Divider(),
                      ],
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.info_outline_rounded),
                        title: Text(t.placesSourcesTitle),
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
