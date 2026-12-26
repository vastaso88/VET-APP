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
  const MarketplaceInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final points = [
      (Icons.person_outline_rounded, l10n.marketplaceInfoPrivateOnly),
      (Icons.handshake_outlined, l10n.marketplaceInfoDeal),
      (Icons.verified_user_outlined, l10n.marketplaceInfoChecks),
      (Icons.gavel_rounded, l10n.marketplaceInfoPrivateSale),
      (Icons.chat_bubble_outline_rounded, l10n.marketplaceInfoContacts),
      (Icons.flag_outlined, l10n.marketplaceInfoReports),
      (Icons.block_rounded, l10n.marketplaceInfoForbidden),
      (Icons.lock_outline_rounded, l10n.marketplaceInfoPrivacy),
      (Icons.description_outlined, l10n.marketplaceInfoTerms),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: l10n.marketplaceInfoTitle),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const ValueKey('marketplace-info'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xl),
          children: [
            const Center(child: CanvasArtwork(CanvasArt.bag, size: 96)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(AppRadii.large),
              ),
              child: Text(l10n.marketplaceInfoWhat, style: AppTextStyles.body),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (icon, point) in points) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(AppRadii.small)),
                      child: Icon(icon, size: 22, color: AppColors.primary),
                    )),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(point, style: AppTextStyles.body)),
                  ],
                ),
              ),
              Divider(height: 1, color: AppColors.border),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens [MarketplaceInfoPage]; the same button everywhere it appears.
class MarketplaceInfoButton extends StatelessWidget {
  const MarketplaceInfoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlineIconButton(
      key: const ValueKey('marketplace-info-button'),
      tooltip: context.l10n.marketplaceInfoTitle,
      icon: Icons.info_outline_rounded,
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const MarketplaceInfoPage()),
      ),
    );
  }
}
