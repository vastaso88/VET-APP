import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';

enum MarketplaceSection { listings, map, mine, inbox }

/// The real sections of the same marketplace. The parent owns routing and
/// preserves the search filters; the current section is announced as selected.
class MarketplaceSectionTabs extends StatelessWidget {
  const MarketplaceSectionTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.showMap,
  });

  final MarketplaceSection selected;
  final ValueChanged<MarketplaceSection> onSelected;
  final bool showMap;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget tab(MarketplaceSection section, String label, {IconData? icon, String? semanticLabel}) {
      final active = selected == section;
      final style = TextButton.styleFrom(
        backgroundColor: active ? AppColors.primary : AppColors.secondarySoft,
        foregroundColor: active ? AppColors.onPrimary : AppColors.primary,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        textStyle: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700),
      );
      return Semantics(
        selected: active,
        label: semanticLabel,
        child: icon == null
            ? TextButton(
                key: ValueKey('marketplace-section-${section.name}'),
                style: style,
                onPressed: () { if (!active) onSelected(section); },
                child: Text(label),
              )
            : TextButton.icon(
                key: ValueKey('marketplace-section-${section.name}'),
                style: style,
                onPressed: () { if (!active) onSelected(section); },
                icon: Icon(icon, size: 16),
                label: Text(label),
              ),
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        tab(MarketplaceSection.listings, t.marketplaceSectionListings),
        if (showMap) tab(MarketplaceSection.map, t.marketplaceMapAction, icon: Icons.map_outlined),
        KeyedSubtree(
          key: const ValueKey('marketplace-my-listings'),
          child: tab(MarketplaceSection.mine, t.marketplaceSectionMine, semanticLabel: t.marketplaceMyListings),
        ),
        tab(MarketplaceSection.inbox, t.marketplaceSectionChat, semanticLabel: t.marketplaceMessagesTitle),
      ],
    );
  }
}
