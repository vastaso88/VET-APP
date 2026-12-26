import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/auth/current_user.dart';
import '../domain/subscription_status.dart';
import '../domain/trial_reminder_rule.dart';
import 'pages/billing_page.dart';

/// Shows the trial countdown on a threshold day (see [TrialReminderRule]),
/// at most once per owner per day, remembered in shared_preferences.
Future<void> showTrialCountdownIfDue(
  BuildContext context,
  SubscriptionStatus status,
) async {
  final now = DateTime.now();
  final day = TrialReminderRule.dueDay(status, now);
  final owner = CurrentUser.get()?.id;
  if (day == null || owner == null) return;

  final preferences = await SharedPreferences.getInstance();
  final key = 'trial_countdown_shown.$owner.$day';
  if (preferences.getBool(key) ?? false) return;
  await preferences.setBool(key, true);

  if (!context.mounted) return;
  final daysLeft = TrialReminderRule.daysLeftFor(day);
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sheetContext.l10n.billingTrialDialogTitle(daysLeft),
                    style: AppTextStyles.title,
                  ),
                ),
                IconButton(
                  tooltip: sheetContext.l10n.commonClose,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              canvasStyle: CanvasCardStyle.mint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Icon(Icons.emoji_events_outlined,
                    size: 40, color: AppColors.primary)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(sheetContext.l10n.billingTrialDialogBody, style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const BillingPage()),
                        );
                      }
                    },
                    child: Text(sheetContext.l10n.billingTrialDialogSeePlans),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(sheetContext.l10n.billingTrialDialogLater),
            ),
          ],
        ),
      ),
    ),
  );
}
