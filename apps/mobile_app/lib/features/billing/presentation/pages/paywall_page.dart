import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../widgets/billing_account_panel.dart';

import '../../../../shared/widgets/pet_loader.dart';
import '../../../../shared/widgets/quokka_logo.dart';

import '../../../../app/router/app_router.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../account/presentation/pages/delete_account_page.dart';
import '../../../account/presentation/pages/export_data_page.dart';
import '../../../auth/data/auth_repository_factory.dart';
import '../../../notifications/application/notification_scheduler.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/presentation/pages/memorial_choose_page.dart';
import '../../../age/presentation/age_flow.dart';
import '../../../age/presentation/widgets/marketplace_age_gate.dart';
import '../../../marketplace/presentation/pages/marketplace_page.dart';
import '../../data/billing_demo_store.dart';
import '../../data/store_billing_controller.dart';
import '../../data/subscription_remote_data_source.dart';
import '../../domain/billing_models.dart';
import '../plan_over_pet_limit.dart';
import '../widgets/cancel_subscription_section.dart';
import '../widgets/plan_feature_list.dart';
import '../widgets/store_subscription_section.dart';
import '../../../../shared/widgets/app_card.dart';

/// Blocking screen shown when the free trial has ended and no plan has
/// been chosen (packages/core/domain/subscription/models.py:
/// Subscription.has_access). No back button, no bottom nav — reached
/// directly from SubscriptionGate, replacing the whole navigation stack.
///
/// Without a plan the owner still reaches their own data: export and account
/// deletion are always possible, and the emergency guidance stays visible.
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  final _dataSource = HttpSubscriptionRemoteDataSource();
  final _store = BillingDemoStore.instance;
  PlanTier? _selecting;
  bool _signingOut = false;
  final _plansKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_store.syncFromBackend(dataSource: _dataSource));
    // The pets, for the "a pet is no longer with you" entry (reading is always allowed).
    unawaited(PetDemoStore.instance.ensureHydrated());
  }

  Future<void> _selectPlan(PlanTier tier, {bool afterAgeQuestion = false}) async {
    if (_selecting != null) return;
    // A paid plan needs a declared age (and a parent's OK for a minor).
    if (!_store.isTestPeriod && !await ensureCanChoosePaidPlan(context)) return;
    if (!mounted) return;
    // More pets than this plan has places for: say it before, not after.
    if (!afterAgeQuestion && !await confirmPlanFitsPets(context, tier)) return;
    if (!mounted) return;
    setState(() => _selecting = tier);
    final result = await _dataSource.selectPlan(tier);
    if (!mounted) return;
    setState(() => _selecting = null);
    result.fold(
      onSuccess: (_) {
        _store.switchToPlan(tier);
        Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.homeShell, (route) => false);
      },
      onFailure: (error) {
        // The backend wants the date / the parent's OK (the phone's own check
        // did not): ask, then try once more.
        if (isAgePlanBlock(error) && !afterAgeQuestion) {
          unawaited(_askThenRetry(tier));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      },
    );
  }

  Future<void> _askThenRetry(PlanTier tier) async {
    if (await ensureCanChoosePaidPlan(context) && mounted) {
      await _selectPlan(tier, afterAgeQuestion: true);
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(dialogContext.l10n.settingsLogout),
        content: Text(dialogContext.l10n.settingsLogoutConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(dialogContext.l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(dialogContext.l10n.commonConfirm)),
        ],
      ),
    );
    if (confirm != true || !mounted || _signingOut) return;
    setState(() => _signingOut = true);
    final result = await const AuthRepositoryFactory().create().signOut();
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        unawaited(NotificationScheduler.instance.clearAll());
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(AppRouter.auth, (_) => false);
      },
      onFailure: (error) {
        setState(() => _signingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      },
    );
  }

  void _showPlans() {
    final target = _plansKey.currentContext;
    if (target != null) unawaited(Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 250), alignment: 0.02));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _store,
            builder: (context, _) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Center(child: QuokkaHeadRound(size: 82)),
                const SizedBox(height: 18),
                Text(context.l10n.billingPaywallTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.display.copyWith(fontSize: 30)),
                const SizedBox(height: AppSpacing.sm),
                Text(context.l10n.billingPaywallSubtitle,
                  textAlign: TextAlign.center, style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.lg),
                const _EmergencyNote(),
                if (StoreBillingController.platformSupported || BillingAccountPanel.demoEnabled ||
                    (kIsWeb && BillingAccountPanel.accountUrl != null)) ...[
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    key: const ValueKey('paywall-show-plans'),
                    onPressed: _showPlans,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(context.l10n.billingTrialDialogSeePlans),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                _DataActionRow(
                  key: const ValueKey('paywall-browse-marketplace'),
                  icon: Icons.storefront_outlined,
                  label: context.l10n.billingPaywallBrowseMarketplace,
                  onTap: () => _open(const MarketplaceAgeGate(child: MarketplacePage())),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(context.l10n.billingPaywallDataTitle,
                    style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.xs),
                Text(context.l10n.billingPaywallDataBody, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                // Whoever loses an animal must not meet a paywall to stop its
                // reminders (owner decision 2026-11-16): shown only when there is a
                // pet to move, calm, no plan or payment in it.
                ValueListenableBuilder<int>(
                  valueListenable: PetDemoStore.changes,
                  builder: (context, _, __) => PetDemoStore.instance.list().isEmpty
                      ? const SizedBox.shrink()
                      : _DataActionRow(
                          key: const ValueKey('paywall-move-to-memories'),
                          icon: Icons.auto_awesome_outlined,
                          label: context.l10n.billingPaywallMoveToMemories,
                          onTap: () => _open(const MemorialChoosePage()),
                        ),
                ),
                _DataActionRow(
                  key: const ValueKey('paywall-export-data'),
                  icon: Icons.download_outlined,
                  label: context.l10n.settingsAccountExport,
                  onTap: () => _open(const ExportDataPage()),
                ),
                _DataActionRow(
                  key: const ValueKey('paywall-delete-account'),
                  icon: Icons.delete_outline_rounded,
                  label: context.l10n.settingsAccountDelete,
                  color: AppColors.danger,
                  onTap: () => _open(const DeleteAccountPage()),
                ),
                _DataActionRow(
                  key: const ValueKey('paywall-logout'),
                  icon: Icons.logout_rounded,
                  label: context.l10n.settingsLogout,
                  onTap: () => unawaited(_signOut()),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(key: _plansKey, child: const IncludedInAllPlansCard()),
                const SizedBox(height: AppSpacing.xl),
                const BillingAccountPanel(),
                const CancelSubscriptionSection(),
                StoreSubscriptionSection(
                  onAccessGranted: () => Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRouter.homeShell, (route) => false),
                ),
                if (BillingAccountPanel.demoEnabled)
                  for (final plan in BillingDemoStore.plans) ...[
                  _PaywallPlanCard(
                    plan: plan,
                    features: _store.limitFeaturesFor(plan.tier),
                    isLoading: _selecting == plan.tier,
                    onSelect: () => _selectPlan(plan.tier),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.lg),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _DataActionRow extends StatelessWidget {
  const _DataActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// The text colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              ExcludeSemantics(child: Container(
                key: const ValueKey('paywall-action-icon'),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: this.color == null
                      ? AppColors.secondarySoft
                      : color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                ),
                child: Icon(icon, size: 20, color: this.color ?? AppColors.secondaryStrong),
              )),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
              ),
              ExcludeSemantics(child: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed guidance, no model involved: someone whose animal is in danger
/// must find it here even with no plan.
class _EmergencyNote extends StatelessWidget {
  const _EmergencyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.local_hospital_outlined, color: AppColors.danger, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.billingPaywallEmergencyTitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(context.l10n.billingPaywallEmergencyBody, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaywallPlanCard extends StatelessWidget {
  const _PaywallPlanCard({
    required this.plan,
    required this.features,
    required this.isLoading,
    required this.onSelect,
  });

  final SubscriptionPlan plan;
  final List<PlanFeature> features;
  final bool isLoading;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final priceLabel =
        '${l10n.billingPricePerYear(formatPlanAmount(plan.priceFor(BillingCycle.yearly)))}'
        ' · ${l10n.billingPricePerMonth(formatPlanAmount(plan.priceFor(BillingCycle.monthly)))}';

    return AppCard(
      selected: plan.badge != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(plan.displayName, style: AppTextStyles.title.copyWith(fontSize: 18)),
              if (plan.badge != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(plan.badge!, style: AppTextStyles.caption.copyWith(color: AppColors.primary)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(priceLabel, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.md),
          PlanFeatureList(features: features),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isLoading ? null : onSelect,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: PetLoader.small(),
                    )
                  : Text(l10n.billingChoosePlan(plan.displayName)),
            ),
          ),
        ],
      ),
    );
  }
}
