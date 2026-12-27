import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../walk_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../pets/domain/pet_models.dart';
import '../../data/active_walk_controller.dart';
import '../pages/active_walk_page.dart';
import '../walk_completion_flow.dart';

/// The "Fine passeggiata / Pausa / Apri passeggiata" sheet, opened by
/// tapping the shell's "Passeggiata in corso" banner (owner request,
/// 2026-09-30 - previously the banner navigated straight to the page;
/// pet_detail_page.dart's own status button does that now instead, so this
/// sheet moved here as the one place left that needs it).
Future<void> showWalkControlSheet(BuildContext context, {required PetProfile pet}) async {
  final walk = ActiveWalkController.instance.walk;
  if (walk == null) return;

  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.md),
        children: [
          Row(children: [
            Expanded(child: Semantics(header: true, child: Text(context.l10n.walksNotifTitleWithPet(pet.name), style: AppTextStyles.title))),
            IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
          ]),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(AppRadii.medium)),
            child: LayoutBuilder(builder: (context, constraints) {
              final metrics = [
                _WalkSheetMetric(label: context.l10n.walksStatDistance, value: walkDistanceLabel(walk.distanceMeters)),
                _WalkSheetMetric(label: context.l10n.walksStatDuration, value: walkDurationLabel(ActiveWalkController.instance.activeSeconds)),
              ];
              if (constraints.maxWidth < 220 || MediaQuery.textScalerOf(context).scale(14) > 18) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: metrics);
              }
              return Row(children: [for (final metric in metrics) Expanded(child: metric)]);
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            key: const ValueKey('walk-control-finish'),
            onPressed: () => Navigator.of(context).pop('finish'),
            icon: const Icon(Icons.stop_circle_outlined),
            label: Text(context.l10n.walksSheetFinish),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            key: const ValueKey('walk-control-pause-resume'),
            style: OutlinedButton.styleFrom(backgroundColor: AppColors.secondarySoft,
              foregroundColor: AppColors.text, side: BorderSide.none),
            onPressed: () => Navigator.of(context).pop(walk.isPaused ? 'resume' : 'pause'),
            icon: Icon(walk.isPaused ? Icons.play_circle_outline : Icons.pause_circle_outline),
            label: Text(walk.isPaused ? context.l10n.walksActionResume : context.l10n.walksActionPause),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            key: const ValueKey('walk-control-open'),
            onPressed: () => Navigator.of(context).pop('open'),
            icon: const Icon(Icons.map_outlined),
            label: Text(context.l10n.walksSheetOpen),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(context.l10n.walksCaptureTakePhoto),
            onTap: () => Navigator.of(context).pop('photo'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.videocam_outlined),
            title: Text(context.l10n.walksCaptureRecordVideo),
            onTap: () => Navigator.of(context).pop('video'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;

  switch (action) {
    case 'open':
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<bool>(builder: (_) => ActiveWalkPage(pet: pet)),
      );
    // Photo and video open the walk page, which owns the camera flow and the
    // progress (and shows the new photo on the map).
    case 'photo' || 'video':
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<bool>(
          builder: (_) => ActiveWalkPage(
            pet: pet,
            autoCapture: action == 'photo' ? WalkCaptureKind.photo : WalkCaptureKind.video,
          ),
        ),
      );
    case 'pause':
      await ActiveWalkController.instance.pause();
    case 'resume':
      await ActiveWalkController.instance.resume();
    case 'finish':
      await _finishWithProgress(context, pet);
  }
}

class _WalkSheetMetric extends StatelessWidget {
  const _WalkSheetMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: AppTextStyles.title),
      Text(label, style: AppTextStyles.caption),
    ]),
  );
}

/// "Termina" on the walk notification (WalkTrackingService.kt): the app
/// opens and asks first - a tap in the shade is easy to make by mistake,
/// and ending a walk can't be undone.
Future<void> confirmAndFinishWalk(BuildContext context, {required PetProfile pet}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.walksConfirmFinishTitle(pet.name)),
      content: Text(dialogContext.l10n.walksConfirmFinishBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.l10n.commonContinue),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(dialogContext.l10n.walksActionFinish),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await _finishWithProgress(context, pet);
}

Future<void> _finishWithProgress(BuildContext context, PetProfile pet) async {
  // The sheet is gone and saving can take seconds: say so meanwhile.
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(minutes: 1),
      content: Row(
        children: [
          PetLoader.small(color: AppColors.onInverse),
          const SizedBox(width: 12),
          Text(context.l10n.walksSavingSnackbar),
        ],
      ),
    ),
  );
  try {
    await finishActiveWalk(context, pet, onSaved: messenger.hideCurrentSnackBar);
  } finally {
    messenger.hideCurrentSnackBar();
  }
}
