import 'package:flutter/material.dart';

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
    return Scaffold(
      backgroundColor: AppColors.background,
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
            AppCard(
              canvasStyle: CanvasCardStyle.mint,
              child: Column(
                crossAxisAlignment: isEvent ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Icon(isEvent ? Icons.event_available_rounded : Icons.groups_rounded,
                    size: isEvent ? 64 : 44, color: AppColors.primary)),
                  const SizedBox(height: AppSpacing.md),
                  Text(activity.title, style: AppTextStyles.title,
                    textAlign: isEvent ? TextAlign.center : TextAlign.start),
                ],
              ),
            ),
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
            if (dateLabel != null) ...[
              _DetailLine(icon: Icons.schedule_rounded, label: dateLabel),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (activity.addressLabel != null)
              _DetailLine(icon: Icons.place_outlined, label: activity.addressLabel!),
            if (activity.description != null) ...[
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
