import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../data/billing_demo_store.dart';
import '../../domain/billing_models.dart';
import '../../../../shared/widgets/app_card.dart';

/// Check-marked list of what a plan includes.
class PlanFeatureList extends StatelessWidget {
  const PlanFeatureList({super.key, required this.features});

  final List<PlanFeature> features;

  @override
  Widget build(BuildContext context) {
    // The labels come from the global texts: this repaints them when the language changes.
    Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final feature in features)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_rounded, size: 18, color: AppColors.success),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(feature.label, style: AppTextStyles.bodySmall),
                      // The owner's answers to the chat's clarifying questions are questions too.
                      if (feature.id == PlanFeatureId.limitQuestions)
                        Text(
                          context.l10n.billingQuestionsCountNote,
                          key: const ValueKey('questions-count-note'),
                          style: AppTextStyles.caption,
                        ),
                      // Owner decision 2026-11-16: pets in Ricordi do not count.
                      if (feature.id == PlanFeatureId.limitPets)
                        Text(
                          context.l10n.billingPetsMemorialNote,
                          key: const ValueKey('pets-memorial-note'),
                          style: AppTextStyles.caption,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The baseline shared by every plan, shown once above the plan cards.
class IncludedInAllPlansCard extends StatelessWidget {
  const IncludedInAllPlansCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.billingIncludedInAllPlans, style: AppTextStyles.title.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.sm),
          const PlanFeatureList(features: BillingDemoStore.includedInAllPlans),
        ],
      ),
    );
  }
}
