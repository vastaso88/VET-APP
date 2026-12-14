import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../billing/data/plan_access_refusal.dart';
import '../application/memorial_service.dart';

/// What the owner is told when the plan refuses a NEW pet: calmly, that the
/// profile was not created, the plan's number of pets (the server's `limit`, or
/// the limits the app already read from /subscription/status) and the plan above
/// when there is one. Without any number known, the generic pets-limit text.
String petCreateRefusedText(
  AppLocalizations l10n,
  PlanAccessRefusal refusal, {
  ({int? limit, String? upgradePlan}) Function()? planLimit,
}) {
  if (refusal.kind != PlanRefusalKind.planLimitReached || refusal.limitKind != 'pets') {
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
Future<void> showPetCreateRefused(BuildContext context, PlanAccessRefusal refusal) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('pet-create-refused'),
      content: Text(petCreateRefusedText(l10n, refusal)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.commonOk),
        ),
      ],
    ),
  );
}
