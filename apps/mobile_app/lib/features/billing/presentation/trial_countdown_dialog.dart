import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/canvas/canvas_artwork.dart';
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
    // The countdown belongs to the whole app, not to one tab's navigator.
    // Cover underlying navigation while it is modal, then return to the tab.
    useRootNavigator: true,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.md),
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      sheetContext.l10n.billingTrialDialogTitle(daysLeft),
                      style: AppTextStyles.title,
                    ),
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
              padding: const EdgeInsets.all(AppSpacing.md),
              child: LayoutBuilder(builder: (layoutContext, constraints) {
                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sheetContext.l10n.billingTrialDialogBody, style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        if (context.mounted) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const BillingPage()),
                          );
                        }
                      },
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(sheetContext.l10n.billingTrialDialogSeePlans),
                    ),
                  ],
                );
                const medal = CanvasArtwork(CanvasArt.award, size: 64);
                if (constraints.maxWidth >= 240 && MediaQuery.textScalerOf(layoutContext).scale(14) <= 18) {
                  return Row(children: [
                    Expanded(child: info),
                    const SizedBox(width: AppSpacing.sm),
                    medal,
                  ]);
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const CanvasArtwork(CanvasArt.award, size: 44),
                  const SizedBox(height: AppSpacing.sm),
                  info,
                ]);
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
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
