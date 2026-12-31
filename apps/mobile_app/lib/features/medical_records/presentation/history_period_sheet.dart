import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../domain/history_period.dart';

/// Asks which part of the history goes in the PDF; null when the owner goes back.
Future<HistoryPeriod?> askHistoryPeriod(BuildContext context, {DateTime? now}) async {
  final today = now ?? DateTime.now();
  final l10n = context.l10n;
  final choices = <(IconData, String, HistoryPeriod?)>[
    (Icons.all_inclusive_rounded, l10n.medPeriodAll, const HistoryPeriod.all()),
    (Icons.history_rounded, l10n.medPeriodLastYear, HistoryPeriod.lastTwelveMonths(today)),
    (
      Icons.calendar_today_outlined,
      l10n.medPeriodThisYear('${today.year}'),
      HistoryPeriod.thisYear(today)
    ),
    (Icons.date_range_outlined, l10n.medPeriodPick, null),
  ];
  final chosen = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.medPeriodTitle, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.sm),
            for (final (index, (icon, label, _)) in choices.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, color: AppColors.secondaryStrong),
                title: Text(label),
                onTap: () => Navigator.of(sheetContext).pop(index),
              ),
          ],
        ),
      ),
    ),
  );
  if (chosen == null) return null;
  final (_, _, period) = choices[chosen];
  if (period != null || !context.mounted) return period;
  final range = await showDateRangePicker(
    context: context,
    firstDate: DateTime(1990),
    lastDate: today.add(const Duration(days: 365)),
    helpText: l10n.medPeriodPick,
  );
  return range == null ? null : HistoryPeriod(from: range.start, to: range.end);
}
