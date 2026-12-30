import 'billing_models.dart';
import 'store_subscription.dart';
import 'usage_meter.dart';

/// Mirrors `GetOrCreateSubscriptionOutput`
/// (packages/core/application/services/get_or_create_subscription.py).
class SubscriptionStatus {
  const SubscriptionStatus({
    required this.trialEndsAt,
    required this.plan,
    required this.isDeveloper,
    required this.hasAccess,
    this.limits,
    this.planLimits = const {},
    this.maxMemorialPets,
    this.testPeriod = false,
    this.dataKeptUntil,
    this.storeSubscription,
    this.usage,
  });

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) {
    final subscription = json['subscription'] as Map<String, dynamic>;
    final rawLimits = json['limits'] as Map<String, dynamic>?;
    final rawCatalog = json['plan_limits'] as Map<String, dynamic>? ?? const {};
    return SubscriptionStatus(
      trialEndsAt: DateTime.parse(subscription['trial_ends_at'] as String),
      plan: planTierFromKey(subscription['plan'] as String?),
      isDeveloper: json['is_developer'] as bool,
      hasAccess: json['has_access'] as bool,
      testPeriod: json['test_period'] as bool? ?? false,
      // Positive numbers only: anything else means "not known", and the server decides.
      maxMemorialPets: switch (json['max_memorial_pets']) {
        final int cap when cap > 0 => cap,
        _ => null,
      },
      // tryParse: a malformed date must never break the access gate.
      dataKeptUntil: DateTime.tryParse(json['data_kept_until'] as String? ?? ''),
      usage: UsageMeter.fromJson(json['usage']),
      limits: rawLimits == null ? null : PlanLimits.fromJson(rawLimits),
      storeSubscription: json['store_subscription'] is Map<String, dynamic>
          ? StoreSubscription.fromJson(json['store_subscription'] as Map<String, dynamic>)
          : null,
      planLimits: {
        for (final entry in rawCatalog.entries)
          if (planTierFromKey(entry.key) case final tier?)
            tier: PlanLimits.fromJson(entry.value as Map<String, dynamic>),
      },
    );
  }

  final DateTime trialEndsAt;

  /// The chosen plan; null while on the trial or once it has ended.
  final PlanTier? plan;
  final bool isDeveloper;
  final bool hasAccess;

  /// What the account may do right now; null = no limits (developer).
  final PlanLimits? limits;

  /// The limits of every plan, as the backend enforces them.
  final Map<PlanTier, PlanLimits> planLimits;

  /// How many pets the account may keep in Ricordi (the same for every plan;
  /// a setting of the backend, never a number of this app); null = not known.
  final int? maxMemorialPets;

  /// True during a public test of the app: every account is on [plan]
  /// (reported by the backend, set by its environment) and nobody pays, so
  /// the app must not ask for a payment or a choice of plan.
  final bool testPeriod;

  /// When the data of an account without access is erased if nothing changes
  /// (four months after the access was lost); null while it has access.
  /// Parsed only: no screen shows it until the legal texts for it exist.
  final DateTime? dataKeptUntil;

  /// What the account has used of this week's and this month's allowances (counted by the
  /// server); null for a developer account and when the backend did not send it.
  final UsageMeter? usage;

  /// The verified App Store / Google Play subscription, if any.
  final StoreSubscription? storeSubscription;

  bool get isTrialActive => DateTime.now().isBefore(trialEndsAt);

  int get trialDaysLeft {
    final remaining = trialEndsAt.difference(DateTime.now());
    return remaining.isNegative ? 0 : remaining.inDays + 1;
  }
}

/// A plan key from the backend, or null for no plan. A key this build does
/// not know (a retired plan such as "free", or one added later) reads as no
/// plan: a parse failure here would make the access gate fail open.
PlanTier? planTierFromKey(String? key) {
  for (final tier in PlanTier.values) {
    if (tier.name == key) return tier;
  }
  return null;
}
