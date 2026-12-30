import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/pet_loader.dart';
import '../../billing/data/billing_demo_store.dart';
import '../../billing/data/plan_access_refusal.dart';
import '../application/memorial_service.dart';
import '../data/pet_demo_store.dart';
import 'pages/pet_create_page.dart';

/// What the owner is told when the plan refuses a NEW pet: calmly, that the
/// profile was not created, the plan's number of pets (the server's `limit`, or
/// the limits the app already read from /subscription/status) and the plan above
/// when there is one. Without any number known, the generic pets-limit text.
String petCreateRefusedText(
  AppLocalizations l10n,
  PlanAccessRefusal refusal, {
  ({int? limit, String? upgradePlan}) Function()? planLimit,
}) {
  if (refusal.kind != PlanRefusalKind.planLimitReached ||
      refusal.limitKind != 'pets') {
    return refusal.message;
  }
  final plan = (planLimit ?? MemorialService.currentPlanLimit)();
  final limit = refusal.limit ?? plan.limit;
  if (limit == null) return refusal.message;
  final upgrade = plan.upgradePlan;
  return upgrade == null
      ? l10n.petsCreateRefusedLimitFull(limit)
      : l10n.petsCreateRefusedLimitUpgrade(limit, upgrade);
}

/// The text as a dialog with one button (it is long; a snackbar would vanish).
Future<void> showPetCreateRefused(
  BuildContext context,
  PlanAccessRefusal refusal, {
  ({int? limit, String? upgradePlan}) Function()? planLimit,
}) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('pet-create-refused'),
      content: Text(petCreateRefusedText(l10n, refusal, planLimit: planLimit)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.commonOk),
        ),
      ],
    ),
  );
}

/// True when the plan's pet limit is already reached by the ACTIVE pets (pets
/// in Ricordi do not count). Unknown limit (null) means the server decides.
bool petLimitReached({
  ({int? limit, String? upgradePlan}) Function()? planLimit,
  int? activePets,
}) {
  final limit = (planLimit ?? MemorialService.currentPlanLimit)().limit;
  if (limit == null) return false;
  return (activePets ?? PetDemoStore.instance.list().length) >= limit;
}

/// Opens the "new pet" form, unless the plan's pet limit is already reached:
/// then the owner gets the refusal dialog (number and next plan) at once, not
/// after four steps. The server-side refusal stays as the safety net.
/// Returns true when the form was opened.
Future<bool> openPetCreateChecked(
  BuildContext context, {
  ({int? limit, String? upgradePlan}) Function()? planLimit,
  int? activePets,
  Future<void> Function()? readPlan, // tests: replaces the read of the plan
}) async {
  var reached = petLimitReached(planLimit: planLimit, activePets: activePets);
  if (reached && (planLimit == null || readPlan != null)) {
    // The plan may have changed since the app last read it (collaudo giro 17:
    // a stale Pro suggested Ultra): read it again, briefly, before refusing.
    // The wait is shown (giro 54: up to 3 seconds of silence after «Aggiungi»).
    final navigator = Navigator.of(context, rootNavigator: true);
    final waiting = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: Center(child: PetLoader())),
    );
    unawaited(navigator.push(waiting));
    try {
      await (readPlan ?? BillingDemoStore.instance.syncFromBackend)()
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Unreachable: the plan already known decides; the server stays the net.
    }
    if (waiting.isActive) navigator.removeRoute(waiting);
    if (!context.mounted) return false;
    reached = petLimitReached(planLimit: planLimit, activePets: activePets);
  }
  if (reached) {
    await showPetCreateRefused(
      context,
      const PlanAccessRefusal(PlanRefusalKind.planLimitReached,
          limitKind: 'pets'),
      planLimit: planLimit,
    );
    return false;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PetCreatePage()),
  );
  return true;
}
