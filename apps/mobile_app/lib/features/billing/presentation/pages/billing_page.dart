import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';

import '../widgets/billing_account_panel.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/coming_soon_page.dart';
import '../../../age/presentation/age_flow.dart';
import '../../data/billing_demo_store.dart';
import '../../data/subscription_remote_data_source.dart';
import '../../domain/billing_models.dart';
import '../plan_over_pet_limit.dart';
import '../widgets/cancel_subscription_section.dart';
import '../widgets/plan_feature_list.dart';
import '../widgets/usage_meter_card.dart';
import '../widgets/store_subscription_section.dart';
import '../../../../l10n/regional_defaults.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_field.dart';

/// "Abbonamento e metodi di pagamento" — reached from Impostazioni.
/// Structured like the subscription/billing screen of most consumer apps:
/// current plan status, a plan comparison, then saved payment methods.
class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  final _store = BillingDemoStore.instance;
  final _subscriptionDataSource = HttpSubscriptionRemoteDataSource();
  bool _switchingPlan = false;

  @override
  void initState() {
    super.initState();
    unawaited(_store.syncFromBackend(dataSource: _subscriptionDataSource));
  }

  Future<void> _switchToPlan(PlanTier tier, {bool afterAgeQuestion = false}) async {
    if (_switchingPlan) return;
    // A paid plan needs a declared age (and a parent's OK for a minor).
    if (!_store.isTestPeriod && !await ensureCanChoosePaidPlan(context)) return;
    if (!mounted) return;
    // More pets than this plan has places for: say it before, not after.
    if (!afterAgeQuestion && !await confirmPlanFitsPets(context, tier)) return;
    if (!mounted) return;
    setState(() => _switchingPlan = true);
    final result = await _subscriptionDataSource.selectPlan(tier);
    if (!mounted) return;
    setState(() => _switchingPlan = false);
    result.fold(
      onSuccess: (status) {
        _store.switchToPlan(tier);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.billingPlanSwitched(BillingDemoStore.planFor(tier).displayName),
            ),
          ),
        );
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
      await _switchToPlan(tier, afterAgeQuestion: true);
    }
  }

  void _openPaymentHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComingSoonPage(
          title: context.l10n.billingPaymentHistory,
          icon: Icons.receipt_long_outlined,
          description: context.l10n.billingPaymentHistoryComingSoon,
        ),
      ),
    );
  }

  Future<void> _addPaymentMethod() async {
    final method = await showDialog<PaymentMethod>(
      context: context,
      builder: (_) => const _AddPaymentMethodDialog(),
    );
    if (method != null) {
      _store.addPaymentMethod(method);
    }
  }

  @override
  Widget build(BuildContext context) =>
      // The plan arrives after the page is open: the whole page follows it.
      ListenableBuilder(listenable: _store, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    if (!BillingAccountPanel.demoEnabled && !_store.isTestPeriod) {
      return Scaffold(
        appBar: PageHeader(title: context.l10n.billingTitle),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            _CurrentPlanCard(store: _store, showTrialDuration: true),
            const CancelSubscriptionSection(),
            if (_store.currentUsage case final usage?) ...[
              const SizedBox(height: AppSpacing.md),
              UsageMeterCard(meter: usage),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: StoreSubscriptionSection(),
            ),
            const BillingAccountPanel(),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: context.l10n.billingTitle),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.xxxl,
              ),
              children: [
                if (_store.isOnTrial) ...[
                  _TrialBanner(daysLeft: _store.trialDaysLeft),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_store.isDeveloperAccount) ...[
                  const _DeveloperBanner(),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_store.isTestPeriod) ...[
                  _TestPeriodBanner(
                      planName: _store.currentPlan?.displayName ?? ''),
                  const SizedBox(height: AppSpacing.md),
                ],
                _CurrentPlanCard(store: _store),
                const CancelSubscriptionSection(),
                if (_store.currentUsage case final usage?) ...[
                  const SizedBox(height: AppSpacing.md),
                  UsageMeterCard(meter: usage),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (_store.isTestPeriod) ...[
                  const IncludedInAllPlansCard(),
                  const SizedBox(height: AppSpacing.md),
                  _TestPeriodLimits(
                      features: _store.limitFeaturesFor(
                          _store.currentTier ?? PlanTier.pro)),
                ] else ...[
                  _SectionLabel(context.l10n.billingComparePlans),
                  _BillingCycleToggle(store: _store),
                  const SizedBox(height: AppSpacing.md),
                  const IncludedInAllPlansCard(),
                  const SizedBox(height: AppSpacing.md),
                  for (final plan in BillingDemoStore.plans) ...[
                    _PlanCard(
                      plan: plan,
                      features: _store.limitFeaturesFor(plan.tier),
                      cycle: _store.billingCycle,
                      isCurrent: plan.tier == _store.currentTier,
                      onSelect: () => _switchToPlan(plan.tier),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _SectionLabel(context.l10n.billingPaymentMethodsSection),
                  for (final method in _store.paymentMethods)
                    _PaymentMethodTile(
                      method: method,
                      onSetDefault: () =>
                          _store.setDefaultPaymentMethod(method.id),
                      onRemove: () => _store.removePaymentMethod(method.id),
                    ),
                  _AddPaymentMethodRow(onTap: _addPaymentMethod),
                  _SectionLabel(context.l10n.billingInvoicingSection),
                  _Row(
                    icon: Icons.receipt_long_outlined,
                    iconColor: AppColors.mutedText,
                    title: context.l10n.billingPaymentHistory,
                    onTap: _openPaymentHistory,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

String _priceLabel(BuildContext context, SubscriptionPlan plan, BillingCycle cycle) {
  final l10n = context.l10n;
  final amount = formatPlanAmount(plan.priceFor(cycle));
  return cycle == BillingCycle.yearly
      ? l10n.billingPricePerYear(amount)
      : l10n.billingPricePerMonth(amount);
}

class _TrialBanner extends StatelessWidget {
  const _TrialBanner({required this.daysLeft});

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.celebration_outlined, color: AppColors.info, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.billingTrialBannerTitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.info,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  daysLeft > 0
                      ? context.l10n.billingTrialBannerDaysLeft(daysLeft)
                      : context.l10n.billingTrialBannerEnding,
                  style: AppTextStyles.caption.copyWith(color: AppColors.info),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TestPeriodBanner extends StatelessWidget {
  const _TestPeriodBanner({required this.planName});

  final String planName;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('billing-test-period-banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, color: AppColors.info, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.billingTestPeriodTitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.info,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.billingTestPeriodBody(planName),
                  style: AppTextStyles.caption.copyWith(color: AppColors.info),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TestPeriodLimits extends StatelessWidget {
  const _TestPeriodLimits({required this.features});

  final List<PlanFeature> features;

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();
    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      width: double.infinity,
      child: PlanFeatureList(features: features),
    );
  }
}

class _DeveloperBanner extends StatelessWidget {
  const _DeveloperBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: AppColors.success, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              context.l10n.billingDeveloperBanner,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentPlanCard extends StatelessWidget {
  const _CurrentPlanCard({required this.store, this.showTrialDuration = false});

  final BillingDemoStore store;
  final bool showTrialDuration;

  @override
  Widget build(BuildContext context) {
    final plan = store.currentPlan;
    final renewal = store.renewalDate;
    final compact = MediaQuery.sizeOf(context).width < 360;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.billingCurrentPlanLabel,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan?.displayName ??
                          (store.isOnTrial
                              ? context.l10n.billingTrialPlanName
                              : context.l10n.billingNoPlanName),
                      style: AppTextStyles.display.copyWith(fontSize: compact ? 22 : 33, color: AppColors.text),
                    ),
                  ],
                ),
              ),
              CanvasArtwork(CanvasArt.award, size: compact ? 40 : 76),
            ],
          ),
          if (showTrialDuration && store.isOnTrial) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              store.trialDaysLeft > 0
                  ? context.l10n.billingTrialBannerDaysLeft(store.trialDaysLeft)
                  : context.l10n.billingTrialBannerEnding,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
            ),
          ],
          if (renewal != null) ...[
            const SizedBox(height: 2),
            // The whole width of the card: «Disdici» below stays on the first screen.
            Text(
              context.l10n.billingRenewalOn(
                formatAppDate(
                  renewal,
                  appNumericDatePattern(context.l10n.settingsNumericDatePattern),
                ),
              ),
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.secondaryText),
            ),
          ],
        ],
      ),
    );
  }
}

class _BillingCycleToggle extends StatelessWidget {
  const _BillingCycleToggle({required this.store});

  final BillingDemoStore store;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CyclePill(
            label: context.l10n.billingCycleMonthly,
            selected: store.billingCycle == BillingCycle.monthly,
            onTap: () => store.setBillingCycle(BillingCycle.monthly),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _CyclePill(
            label: context.l10n.billingCycleYearly,
            selected: store.billingCycle == BillingCycle.yearly,
            onTap: () => store.setBillingCycle(BillingCycle.yearly),
          ),
        ),
      ],
    );
  }
}

class _CyclePill extends StatelessWidget {
  const _CyclePill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: selected ? AppColors.primary : AppColors.borderStrong),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.features,
    required this.cycle,
    required this.isCurrent,
    required this.onSelect,
  });

  final SubscriptionPlan plan;
  final List<PlanFeature> features;
  final BillingCycle cycle;
  final bool isCurrent;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      canvasStyle: CanvasCardStyle.paper,
      selected: isCurrent,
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
                  child: Text(
                    plan.badge!,
                    style: AppTextStyles.caption.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(_priceLabel(context, plan, cycle), style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.md),
          PlanFeatureList(features: features),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: isCurrent
                ? OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      disabledForegroundColor: AppColors.mutedText,
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
                    ),
                    child: Text(context.l10n.billingCurrentPlanButton),
                  )
                : FilledButton(
                    onPressed: onSelect,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
                    ),
                    child: Text(context.l10n.billingSwitchToPlan(plan.displayName)),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.onSetDefault,
    required this.onRemove,
  });

  final PaymentMethod method;
  final VoidCallback onSetDefault;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Icon(Icons.credit_card_outlined, size: 18, color: AppColors.info),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${method.brandLabel} •••• ${method.last4}',
                  style: AppTextStyles.body.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  method.isDefault
                      ? context.l10n.billingCardExpiresDefault(method.expiryLabel)
                      : context.l10n.billingCardExpires(method.expiryLabel),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: AppColors.mutedText),
            onSelected: (value) => value == 'default' ? onSetDefault() : onRemove(),
            itemBuilder: (context) => [
              if (!method.isDefault)
                PopupMenuItem(value: 'default', child: Text(context.l10n.billingSetDefault)),
              PopupMenuItem(value: 'remove', child: Text(context.l10n.billingRemove)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddPaymentMethodRow extends StatelessWidget {
  const _AddPaymentMethodRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Row(
      icon: Icons.add_circle_outline_rounded,
      iconColor: AppColors.secondaryStrong,
      title: context.l10n.billingAddPaymentMethod,
      onTap: onTap,
    );
  }
}

class _AddPaymentMethodDialog extends StatefulWidget {
  const _AddPaymentMethodDialog();

  @override
  State<_AddPaymentMethodDialog> createState() => _AddPaymentMethodDialogState();
}

class _AddPaymentMethodDialogState extends State<_AddPaymentMethodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _last4Controller = TextEditingController();
  CardBrand _brand = CardBrand.visa;
  int _expiryMonth = DateTime.now().month;
  int _expiryYear = DateTime.now().year + 1;

  @override
  void dispose() {
    _last4Controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PaymentMethod(
        id: 'pm_${DateTime.now().microsecondsSinceEpoch}',
        brand: _brand,
        last4: _last4Controller.text,
        expiryMonth: _expiryMonth,
        expiryYear: _expiryYear,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.large)),
      title: Text(context.l10n.billingAddPaymentMethod, style: AppTextStyles.title.copyWith(fontSize: 17)),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppField(
              label: context.l10n.billingCardBrandLabel,
              child: DropdownButtonFormField<CardBrand>(
                initialValue: _brand,
                items: CardBrand.values
                    .map((brand) => DropdownMenuItem(value: brand, child: Text(brand.label)))
                    .toList(),
                onChanged: (value) => setState(() => _brand = value ?? _brand),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppField(
              label: context.l10n.billingCardLast4Label,
              child: TextFormField(
                controller: _last4Controller,
                keyboardType: TextInputType.number,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) =>
                    (value == null || !RegExp(r'^\d{4}$').hasMatch(value)) ? context.l10n.billingCardLast4Error : null,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: AppField(
                    label: context.l10n.billingExpiryMonthLabel,
                    child: DropdownButtonFormField<int>(
                      initialValue: _expiryMonth,
                      items: [
                        for (var month = 1; month <= 12; month++)
                          DropdownMenuItem(value: month, child: Text(month.toString().padLeft(2, '0'))),
                      ],
                      onChanged: (value) => setState(() => _expiryMonth = value ?? _expiryMonth),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppField(
                    label: context.l10n.billingExpiryYearLabel,
                    child: DropdownButtonFormField<int>(
                      initialValue: _expiryYear,
                      items: [
                        for (var year = DateTime.now().year; year <= DateTime.now().year + 10; year++)
                          DropdownMenuItem(value: year, child: Text('$year')),
                      ],
                      onChanged: (value) => setState(() => _expiryYear = value ?? _expiryYear),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(onPressed: _submit, child: Text(context.l10n.commonAdd)),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.xs),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.caption.copyWith(letterSpacing: 0.8),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
