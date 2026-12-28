import 'package:flutter/material.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';

import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/l10n.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder_presentation.dart';
import '../../domain/reminder_category.dart';
import 'package:vet_app_mobile/l10n/date_formats.dart';
import 'package:vet_app_mobile/features/reminders/application/reminder_completion_service.dart';
import 'package:vet_app_mobile/features/notifications/presentation/exact_alarm_permission.dart';
import '../widgets/reminder_postpone_sheet.dart';
import '../reminder_category_labels.dart';
import '../widgets/reminder_completion_sheet.dart';
import '../widgets/reminder_page_parts.dart';
import 'reminder_create_edit_pages.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

class ReminderDetailPage extends StatefulWidget {
  const ReminderDetailPage({super.key, this.reminder, this.clock = DateTime.now, this.alertsCanRing});

  final ReminderEntry? reminder;
  final DateTime Function() clock;
  final Future<bool> Function(ReminderEntry reminder)? alertsCanRing;

  @override
  State<ReminderDetailPage> createState() => _ReminderDetailPageState();
}

class _ReminderDetailPageState extends State<ReminderDetailPage> {
  final _repository = RemindersRepository();
  late ReminderEntry? _reminder = widget.reminder;

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<ReminderEntry>(
      MaterialPageRoute<ReminderEntry>(
        builder: (_) => ReminderEditPage(reminder: _reminder),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _reminder = updated);
    }
  }

  Future<void> _delete() async {
    final reminder = _reminder;
    if (reminder == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.large)),
        title: Text(dialogContext.l10n.remindersDeleteConfirmTitle),
        content: Text(dialogContext.l10n.remindersDeleteConfirmBody(reminder.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _repository.deleteReminder(reminder.id);
    } on ReminderSyncException catch (error) {
      if (mounted) showReminderFailure(error.message);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _postpone(ReminderEntry reminder) async {
    final until = await askPostponeMoment(context, reminder, now: widget.clock, alertsCanRing: widget.alertsCanRing);
    if (until == null || !mounted) return;
    try {
      await ReminderCompletionService().postpone(reminder, until);
    } on ReminderSyncException catch (error) {
      if (mounted) showReminderFailure(error.message);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(context.l10n.remindersPostponedTo(
        postponeMomentLabel(until, widget.clock()),
      )),
    ));
    await maybeAskExactAlarmPermission(context);
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;

    if (reminder == null) {
      return ReminderPageShell(
        title: context.l10n.remindersNotFoundTitle,
        subtitle: context.l10n.remindersNotFoundSubtitle,
        child: EmptyState.icon(
          icon: Icons.search_off_rounded,
          title: context.l10n.remindersNotFoundPanelTitle,
          text: context.l10n.remindersNotFoundBody,
          padding: EdgeInsets.zero,
          action: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.remindersBackToList),
          ),
        ),
      );
    }

    final presentation = ReminderPresentation.of(reminder, now: widget.clock());

    return ReminderPageShell(
      title: context.l10n.remindersTitle,
      subtitle: '',
      actions: [
        OutlineIconButton(
          tonal: true,
          tooltip: context.l10n.commonEdit,
          onPressed: _openEdit,
          icon: Icons.edit_outlined,
        ),
      ],
      petName: reminder.petName,
      petId: reminder.petId,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReminderHero(reminder: reminder),
          const SizedBox(height: AppSpacing.lg),
          _DetailRow(
            icon: Icons.schedule_rounded,
            label: reminder.kind == EventKind.course
                ? context.l10n.remindersSummaryStatus
                : reminder.dueAt.hour == 0 && reminder.dueAt.minute == 0
                    ? context.l10n.remindersFieldDate : context.l10n.remindersFieldTime,
            value: presentation.dateLabel,
          ),
          _DetailRow(
            icon: Icons.repeat_rounded,
            label: context.l10n.remindersFormKind,
            value: presentation.kindLabel,
          ),
          _DetailRow(
            icon: presentation.icon,
            label: context.l10n.remindersFormCategory,
            value: reminder.effectiveCategory.label(context.l10n),
          ),
          if (reminder.note.isNotEmpty)
            _DetailRow(
              icon: Icons.notes_rounded,
              label: context.l10n.remindersFormNote,
              value: reminder.note,
            ),
          const SizedBox(height: AppSpacing.md),
          if (!reminder.isDone) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('reminder-detail-complete'),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  final handled = await askToCompleteReminder(context, reminder, now: widget.clock, alertsCanRing: widget.alertsCanRing);
                  if (handled && mounted) navigator.pop();
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(context.l10n.remindersDoneTitle),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('reminder-detail-postpone'),
                onPressed: () => _postpone(reminder),
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(context.l10n.remindersDonePostpone),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          LayoutBuilder(builder: (context, constraints) {
            final edit = OutlinedButton(
              key: const ValueKey('reminder-detail-edit-footer'),
              onPressed: _openEdit,
              child: Text(context.l10n.commonEdit, textAlign: TextAlign.center),
            );
            final delete = TextButton.icon(
              key: const ValueKey('reminder-detail-delete'),
              onPressed: _delete,
              icon: Icon(Icons.delete_outline_rounded,
                  size: 18, color: AppColors.danger),
              label: Text(context.l10n.remindersDeleteButton,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.danger)),
            );
            // Keep both existing actions explicit; on compact or high-scale
            // layouts they retain full-width targets rather than truncating.
            final sideBySide = constraints.maxWidth >= 340 &&
                MediaQuery.textScalerOf(context).scale(14) <= 17;
            return sideBySide
                ? Row(key: const ValueKey('reminder-detail-footer-inline'), children: [
                    Expanded(child: edit),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: delete),
                  ])
                : Column(key: const ValueKey('reminder-detail-footer-stacked'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [edit, delete]);
          }),
        ],
      ),
    );
  }
}

/// A compact, open hero: the category artwork is chosen from the stored
/// category, not by guessing a particular activity from a localized title.
class _ReminderHero extends StatelessWidget {
  const _ReminderHero({required this.reminder});

  final ReminderEntry reminder;

  @override
  Widget build(BuildContext context) {
    final category = reminder.effectiveCategory;
    final art = switch (category) {
      ReminderCategory.grooming => CanvasArt.brush,
      ReminderCategory.visit || ReminderCategory.exam ||
      ReminderCategory.vaccine || ReminderCategory.therapy => CanvasArt.med,
      ReminderCategory.other => CanvasArt.ball,
    };
    final date = formatAppWeekdayDayMonth(reminder.dueAt);
    final petName = reminderPetName(reminder);
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          CanvasArtwork(art, size: 128),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            header: true,
            child: Text(reminder.title,
                textAlign: TextAlign.center,
                style: AppTextStyles.display.copyWith(fontSize: 28)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(petName.isEmpty ? date : '$petName · $date',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

/// Allow multiline values at larger text scales; there is no fixed row height
/// and no truncation of recurrence or clinical notes.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(AppRadii.medium),
              ),
              child: Icon(icon, size: 21, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: Text(label, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.end,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}
