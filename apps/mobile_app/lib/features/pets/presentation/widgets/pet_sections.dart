import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';

class PetSection extends StatelessWidget {
  const PetSection({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.flat = false,
  });

  final String title;
  final String? subtitle;
  final bool flat;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: flat ? AppTextStyles.heading : AppTextStyles.title),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle!, style: AppTextStyles.bodySmall),
          ],
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      );
    return flat ? content : AppCard(child: content);
  }
}

class PetInfoRow extends StatelessWidget {
  const PetInfoRow({
    required this.label,
    required this.value,
    this.flat = false,
    super.key,
  });

  final String label;
  final String value;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final labelText = Text(
      label,
      style: AppTextStyles.caption.copyWith(
        color: flat ? AppColors.text : AppColors.mutedText,
        fontWeight: FontWeight.w700,
      ),
    );
    final valueText = Text(
      value,
      style: AppTextStyles.bodySmall.copyWith(color: flat ? AppColors.secondaryText : AppColors.text),
      textAlign: flat ? TextAlign.end : TextAlign.start,
    );
    // Large text: one under the other, the words stay whole.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;
    if (flat) {
      return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: stacked ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [labelText, valueText]) : Row(children: [Expanded(child: labelText), const SizedBox(width: 12), Expanded(child: valueText)]),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelText, valueText],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 120, child: labelText),
                Expanded(child: valueText),
              ],
            ),
    );
  }
}