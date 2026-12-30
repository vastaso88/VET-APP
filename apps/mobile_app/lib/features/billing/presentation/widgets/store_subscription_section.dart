import 'dart:async';

import '../../../../shared/auth/current_user.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/regional_defaults.dart';
import '../../../age/presentation/age_flow.dart';
import '../../data/billing_demo_store.dart';
import '../../data/store_billing_controller.dart';
import '../../domain/billing_models.dart';
import 'store_plan_offers.dart';

/// Native subscriptions in the billing page and the paywall: status (trial,
/// verified plan, renewal, cancellation, payment issue), store prices for
/// monthly/yearly, purchase, restore and a link to the store's own
/// subscription management. Shown only in the Android/iOS apps.
class StoreSubscriptionSection extends StatefulWidget {
  const StoreSubscriptionSection({super.key, this.onAccessGranted});

  /// Called once a verified purchase gave the account access (paywall).
  final VoidCallback? onAccessGranted;

  @override
  State<StoreSubscriptionSection> createState() => _StoreSubscriptionSectionState();
}

class _StoreSubscriptionSectionState extends State<StoreSubscriptionSection> {
  final _billing = StoreBillingController.instance;
  final _store = BillingDemoStore.instance;
  StorePurchasePhase _lastPhase = StorePurchasePhase.idle;

  @override
  void initState() {
    super.initState();
    unawaited(_billing.initialize());
    _billing.addListener(_onPhase);
  }

  @override
  void dispose() {
    _billing.removeListener(_onPhase);
    super.dispose();
  }

  void _onPhase() {
    final phase = _billing.phase;
    if (phase == _lastPhase || !mounted) return;
    _lastPhase = phase;
    final l10n = context.l10n;
    final message = switch (phase) {
      StorePurchasePhase.pending => l10n.storeBillingPending,
      StorePurchasePhase.verified => l10n.storeBillingVerified,
      StorePurchasePhase.failed => l10n.storeBillingFailed,
      StorePurchasePhase.ownedByOther => l10n.storeBillingOwnedByOther,
      _ => null,
    };
    if (phase == StorePurchasePhase.verified && _store.hasAccess) {
      widget.onAccessGranted?.call();
    }
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _buy(PlanTier tier) async {
    // A paid plan needs a declared age (and a parent's OK for a minor).
    if (!await ensureCanChoosePaidPlan(context) || !mounted) return;
    await _billing.buy(tier, _store.billingCycle);
  }

  String _date(BuildContext context, DateTime date) =>
      formatAppDate(date.toLocal(), appNumericDatePattern(context.l10n.settingsNumericDatePattern));

  @override
  Widget build(BuildContext context) {
    if (!StoreBillingController.platformSupported) return const SizedBox.shrink();
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([_billing, _store]),
      builder: (context, _) {
        final verified = _store.storeSubscription;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_store.isOnTrial)
              _StatusLine(
                icon: Icons.spa_outlined,
                text: l10n.storeBillingTrialDaysLeft('${_store.trialDaysLeft}'),
              ),
            if (verified != null) ...[
              if (verified.isPaymentIssue)
                _StatusLine(icon: Icons.error_outline, text: l10n.storeBillingPaymentIssue)
              else if (verified.isRefundedOrRevoked)
                _StatusLine(icon: Icons.block_outlined, text: l10n.storeBillingRefunded)
              else if (!verified.grantsAccess)
                _StatusLine(icon: Icons.event_busy_outlined, text: l10n.storeBillingExpired)
              else if (!verified.autoRenew && verified.expiresAt != null)
                _StatusLine(
                  icon: Icons.event_outlined,
                  text: l10n.storeBillingCanceledUntil(_date(context, verified.expiresAt!)),
                )
              else if (verified.expiresAt != null)
                _StatusLine(
                  icon: Icons.autorenew,
                  text: l10n.billingRenewalOn(_date(context, verified.expiresAt!)),
                ),
            ],
            if (!_billing.isAvailable)
              _StatusLine(icon: Icons.info_outline, text: l10n.storeBillingUnavailable)
            else ...[
              const SizedBox(height: AppSpacing.sm),
              StorePlanOffers(
                cycle: _store.billingCycle,
                onCycleChanged: _store.setBillingCycle,
                priceFor: (tier) => _billing.priceFor(tier, _store.billingCycle),
                yearlySavingFor: _billing.yearlySavingFor,
                featuresFor: _store.limitFeaturesFor,
                current: verified,
                storeName: defaultTargetPlatform == TargetPlatform.iOS ? 'Apple' : 'Google',
                busy: _billing.isBusy,
                onBuy: _buy,
                email: CurrentUser.get()?.email,
              ),
            ],
            if (_billing.phase == StorePurchasePhase.verifying)
              _StatusLine(icon: Icons.hourglass_top, text: l10n.storeBillingVerifying),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: _billing.isBusy ? null : () => unawaited(_billing.restore()),
              icon: const Icon(Icons.restore),
              label: Text(l10n.storeBillingRestore),
            ),
            TextButton.icon(
              onPressed: () => unawaited(_billing.openManagement(verified)),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.storeBillingManage),
            ),
          ],
        );
      },
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.secondaryText),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
