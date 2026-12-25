import 'package:flutter/material.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/info_button.dart';

class PetSection extends StatelessWidget {
  const PetSection({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.info,
  });

  final String title;
  final String? subtitle;

  /// An explanation behind the «i» beside the title.
  final String? info;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      // As wide as the page also when what is inside is short.
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (info != null)
            Row(
              children: [
                Expanded(child: WholeWordsText(title, style: AppTextStyles.title)),
                InfoButton(about: title, text: info!),
              ],
            )
          else
            WholeWordsText(title, style: AppTextStyles.title),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle!, style: AppTextStyles.bodySmall),
          ],
          // The «i» is as tall as a finger: it already leaves room under the title.
          SizedBox(height: info != null && subtitle == null ? AppSpacing.xs : AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class PetInfoRow extends StatelessWidget {
  const PetInfoRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  static const _labelWidth = 120.0;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.caption.copyWith(
      color: AppColors.mutedText,
      fontWeight: FontWeight.w700,
    );
    final labelText = Text(label, style: labelStyle);
    final valueText = Text(
      value,
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
    );
    // Large text or a long word: one under the other, the words stay whole.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20 ||
        widestWord(context, [label], labelStyle) > _labelWidth;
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
                SizedBox(width: _labelWidth, child: labelText),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: valueText),
              ],
            ),
    );
  }
}
