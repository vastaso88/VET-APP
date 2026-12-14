import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../data/billing_demo_store.dart';
import '../../domain/usage_meter.dart';

/// Which allowance a bar shows.
enum UsageKind { questionsWeek, questionsMonth, deepAnswersMonth }

extension UsageKindText on UsageKind {
  UsageEntry entryOf(UsageMeter meter) => switch (this) {
        UsageKind.questionsWeek => meter.questionsWeek,
        UsageKind.questionsMonth => meter.questionsMonth,
        UsageKind.deepAnswersMonth => meter.deepAnswersMonth,
      };

  String label(BuildContext context) => switch (this) {
        UsageKind.questionsWeek => context.l10n.usageQuestionsWeek,
        UsageKind.questionsMonth => context.l10n.usageQuestionsMonth,
        UsageKind.deepAnswersMonth => context.l10n.usageDeepAnswersMonth,
      };

  /// «Si azzera venerdì alle 6:00» for the week, «Si azzera il 1° gennaio alle 6:00» for the
  /// months. The day and hour are the rule's own; only the month's name comes from the server's date.
  String resets(BuildContext context, UsageEntry entry) {
    if (this == UsageKind.questionsWeek) return context.l10n.usageResetsFriday;
    return context.l10n.usageResetsFirstOfMonth(appLongMonths()[entry.resetsOn.month - 1]);
  }
}

/// «Il tuo consumo»: two bars for the questions (this week, this month) and one for the
/// in-depth answers (this month), like the usage view of the Claude app. Every number is the
/// server's (`usage` of `/subscription/status`); the card is left out when there is none
/// (a developer account, or a backend that does not send it).
class UsageMeterCard extends StatelessWidget {
  const UsageMeterCard({super.key, required this.meter});

  final UsageMeter meter;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('usage-meter-card'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.large),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.usageMeterTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.md),
          for (final kind in UsageKind.values) ...[
            UsageBar(kind: kind, entry: kind.entryOf(meter)),
            if (kind != UsageKind.values.last) const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

/// One progress bar: the label, «used di limit», the bar, when it starts over. The bar turns
/// from the accent to the warning colour past 80% and never to an alarming one.
class UsageBar extends StatelessWidget {
  const UsageBar({super.key, required this.kind, required this.entry});

  final UsageKind kind;
  final UsageEntry entry;

  @override
  Widget build(BuildContext context) {
    final color = entry.isNearLimit ? AppColors.warning : AppColors.primary;
    return Semantics(
      container: true,
      label: '${kind.label(context)}: ${context.l10n.usageOfTotal(entry.used, entry.limit)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(kind.label(context),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
              ),
              Text(
                context.l10n.usageOfTotal(entry.used, entry.limit),
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.secondaryText),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: entry.fraction,
              minHeight: 8,
              backgroundColor: AppColors.backgroundDeep,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            kind.resets(context, entry),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

/// A small, calm line above the chat's field once an allowance is past 80%: which one, how much
/// is used and when it starts over. Nothing when the account has room, or no usage is known.
/// It follows the store, and asks the server again after every reply of the chat
/// ([refreshKey] changes then), so the number is the server's, never a count made here.
class UsageNudge extends StatefulWidget {
  const UsageNudge({super.key, this.refreshKey = 0});

  final int refreshKey;

  @override
  State<UsageNudge> createState() => _UsageNudgeState();
}

class _UsageNudgeState extends State<UsageNudge> {
  final _store = BillingDemoStore.instance;

  @override
  void didUpdateWidget(UsageNudge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) {
      unawaited(_store.syncFromBackend());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final meter = _store.currentUsage;
        if (meter == null) return const SizedBox.shrink();
        // The allowance closest to its end: the one the owner meets first.
        UsageKind? worst;
        for (final kind in UsageKind.values) {
          final entry = kind.entryOf(meter);
          if (!entry.isNearLimit) continue;
          if (worst == null || entry.fraction > worst.entryOf(meter).fraction) worst = kind;
        }
        if (worst == null) return const SizedBox.shrink();
        final entry = worst.entryOf(meter);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            context.l10n.usageNudgeLine(
              worst.label(context),
              entry.used,
              entry.limit,
              worst.resets(context, entry),
            ),
            key: const ValueKey('chat-usage-nudge'),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
          ),
        );
      },
    );
  }
}
