import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

/// "Come funziona il Mercatino": rules, deals between private people, safety
/// advice and how to report. Texts from the legal session
/// (docs/compliance/11_esclusioni_responsabilita.md §4 B), reachable from the
/// Mercatino's bar and from every conversation, with or without a plan.
class MarketplaceInfoPage extends StatelessWidget {
  const MarketplaceInfoPage({super.key, this.returnToListings = false});

  /// Only the market's own listing route enables this return action.
  final bool returnToListings;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: t.canvasMarket),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const ValueKey('marketplace-info'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xl),
          children: [
            const Center(child: CanvasArtwork(CanvasArt.bag, size: 96)),
            const SizedBox(height: AppSpacing.md),
            Semantics(header: true, child: Text(t.marketplaceInfoTitle,
                textAlign: TextAlign.center, style: AppTextStyles.heading)),
            const SizedBox(height: AppSpacing.sm),
            Text(t.noticeMarketplace, textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall),
            const SizedBox(height: AppSpacing.md),
            _InfoSection(
              key: const ValueKey('market-info-access'),
              icon: Icons.person_outline_rounded,
              title: t.ageMarketplaceTitle,
              paragraphs: [t.marketplaceInfoWhat, t.marketplaceInfoPrivateOnly],
            ),
            _InfoSection(
              key: const ValueKey('market-info-rules'),
              icon: Icons.description_outlined,
              title: t.marketplaceRulesTitle,
              paragraphs: [
                t.marketplaceInfoDeal, t.marketplaceInfoChecks,
                t.marketplaceInfoPrivateSale, t.marketplaceInfoForbidden,
                t.marketplaceInfoTerms,
              ],
            ),
            _InfoSection(
              key: const ValueKey('market-info-messages'),
              icon: Icons.chat_bubble_outline_rounded,
              title: t.marketplaceMessagesTitle,
              paragraphs: [t.marketplaceInfoContacts, t.marketplaceInfoReports, t.marketplaceInfoPrivacy],
            ),
            if (returnToListings) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: const ValueKey('market-info-return-listings'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(t.marketplaceSectionListings),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Every legal paragraph remains available without network access or plan.
/// The compact index is informational; the actual publish/accept flows and
/// their mandatory notices are not changed.
class _InfoSection extends StatelessWidget {
  const _InfoSection({super.key, required this.icon, required this.title, required this.paragraphs});
  final IconData icon;
  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) => Column(children: [
    ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(left: 48, bottom: AppSpacing.md),
      shape: const Border(),
      collapsedShape: const Border(),
      leading: ExcludeSemantics(child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(AppRadii.small)),
        child: Icon(icon, size: 22, color: AppColors.primary),
      )),
      title: Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
      children: [
        for (final paragraph in paragraphs)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Align(alignment: Alignment.centerLeft, child: Text(paragraph, style: AppTextStyles.body)),
          ),
      ],
    ),
    Divider(height: 1, color: AppColors.border),
  ]);
}

/// Opens [MarketplaceInfoPage]; the same button everywhere it appears.
class MarketplaceInfoButton extends StatelessWidget {
  const MarketplaceInfoButton({super.key, this.returnToListings = false});
  final bool returnToListings;

  @override
  Widget build(BuildContext context) {
    return OutlineIconButton(
      tonal: true,
      key: const ValueKey('marketplace-info-button'),
      tooltip: context.l10n.marketplaceInfoTitle,
      icon: Icons.info_outline_rounded,
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => MarketplaceInfoPage(returnToListings: returnToListings)),
      ),
    );
  }
}
