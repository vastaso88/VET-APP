import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../app/router/app_router.dart';
import '../../../../../l10n/date_formats.dart';
import '../../../../../l10n/l10n.dart';
import '../../../../../shared/date/calendar_days.dart';
import '../../application/reminder_completion_service.dart';
import '../../data/reminder_answers_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/course_doses.dart';
import '../../domain/reminder_completion.dart';
import '../../domain/reminder_presentation.dart';
import '../../domain/relative_date.dart';
import '../reminder_category_labels.dart';
import '../widgets/course_dose_parts.dart';
import '../widgets/kind_sign.dart';
import '../widgets/reminder_completion_sheet.dart';
import '../widgets/reminder_page_parts.dart';
import 'reminder_create_edit_pages.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../notifications/application/arrived_notices.dart';

class ReminderDetailPage extends StatefulWidget {
  const ReminderDetailPage({super.key, this.reminder});

  final ReminderEntry? reminder;

  @override
  State<ReminderDetailPage> createState() => _ReminderDetailPageState();
}

class _ReminderDetailPageState extends State<ReminderDetailPage> {
  final _repository = RemindersRepository();
  late ReminderEntry? _reminder = widget.reminder;

  @override
  void initState() {
    super.initState();
    if (widget.reminder case final reminder?) {
      unawaited(ArrivedNotices.instance.openedReminder(reminder.id));
      if (reminder.kind == EventKind.course) RemindersRepository.changes.addListener(_readAgain);
    }
  }

  @override
  void dispose() {
    RemindersRepository.changes.removeListener(_readAgain);
    super.dispose();
  }

  /// A course closes with its last dose, and opens again with it, while it is on screen.
  Future<void> _readAgain() async {
    final now = (await _repository.loadActiveReminders())
        .where((one) => one.id == _reminder?.id)
        .firstOrNull;
    if (now != null && mounted) setState(() => _reminder = now);
  }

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

  /// Dealt with: should the server refuse it, the notice says so over any page.
  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _reopen(ReminderEntry reminder) async {
    final l10n = context.l10n;
    try {
      final recordStays = await ReminderCompletionService().reopen(reminder);
      if (mounted) setState(() => _reminder = reminder.copyWith(isDone: false));
      AppRouter.scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
        content: Text(recordStays ? l10n.remindersReopenedRecordStays : l10n.remindersReopened),
      ));
    } on ReminderSyncException catch (error) {
      showReminderFailure(error.message);
    }
  }

  /// «Sabato 26 dicembre · 18:30», and under it «domani»; of a course its first and
  /// last day.
  static String _when(BuildContext context, ReminderEntry reminder) {
    final thisYear = DateTime.now().year;
    final day = reminder.dueAt;
    if (reminder.kind == EventKind.course) {
      final last = occurrenceDay(reminder);
      final withYear = day.year != thisYear || last.year != thisYear;
      final first = formatAppShortDay(day, withYear: withYear);
      return isSameDay(day, last)
          ? first
          : '$first – ${formatAppShortDay(last, withYear: withYear)}';
    }
    final allDay = context.l10n.remindersAllDay;
    final time = reminder.isAllDay
        ? allDay[0].toLowerCase() + allDay.substring(1)
        : formatDisplayTime(day.hour, day.minute);
    return '${formatAppWeekdayDayMonth(day, withYear: day.year != thisYear)} · $time\n'
        '${relativeDayLabel(day)}';
  }

  static String _status(BuildContext context, ReminderEntry reminder) {
    final l10n = context.l10n;
    if (reminder.isDone) return l10n.homeNowDone;
    if (occurrenceDay(reminder).isBefore(dayOnly(DateTime.now()))) return l10n.homeOverdueLabel;
    return reminder.kind == EventKind.course
        ? ReminderPresentation.of(reminder).dateLabel
        : l10n.remindersStatusToDo;
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;

    if (reminder == null) {
      return ReminderPageShell(
        title: context.l10n.remindersNotFoundTitle,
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

    if (reminder.kind == EventKind.course) return _coursePage(context, reminder);

    final presentation = ReminderPresentation.of(reminder);

    return ReminderPageShell(
      title: context.l10n.remindersDetailTitle,
      actions: [
        OutlineIconButton(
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
          _SummaryCard(
            title: reminder.title,
            body: reminder.note,
            icon: presentation.icon,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormPanel(
            title: context.l10n.remindersSummaryTitle,
            items: [
              _FormItem(
                  label: context.l10n.remindersSummaryPet,
                  value: reminder.petName.isEmpty ? '—' : reminder.petName),
              _FormItem(
                label: context.l10n.remindersFormKind,
                value: presentation.kindLabel,
                sign: ReminderKindSign(
                  reminder.kind,
                  color: AppColors.text,
                  size: 16,
                  spoken: false,
                ),
              ),
              _FormItem(
                  label: context.l10n.remindersFormCategory,
                  value: reminder.effectiveCategory.label(context.l10n)),
              _FormItem(label: context.l10n.remindersSummaryWhen, value: _when(context, reminder)),
              _FormItem(
                  label: context.l10n.remindersSummaryStatus, value: _status(context, reminder)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (reminder.isDone) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _reopen(reminder),
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(context.l10n.remindersMarkToDo),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ] else ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => unawaited(askToCompleteReminder(context, reminder,
                    onDealtWith: _close)),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(context.l10n.homeNowDone),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          _deleteButton(context),
        ],
      ),
    );
  }

  Widget _deleteButton(BuildContext context) => SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          onPressed: _delete,
          icon: Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
          label: Text(context.l10n.remindersDeleteButton,
              style: TextStyle(color: AppColors.danger)),
        ),
      );

  /// A course is its doses: those of today first, each with its own circle, then the days
  /// before. There is no «Fatto» for the whole, which would not say which dose it is about.
  Widget _coursePage(BuildContext context, ReminderEntry course) => ListenableBuilder(
        listenable: ReminderAnswersStore.instance,
        builder: (context, _) {
          final l10n = context.l10n;
          final now = DateTime.now();
          final doses = CourseDoses(
            course,
            now: now,
            answers: ReminderAnswersStore.instance.answers,
            askedFrom: ReminderAnswersStore.instance.askedFrom,
          );
          final today = doses.today;
          final earlier = [
            for (final dose in doses.all)
              if (dose.planned.isBefore(dayOnly(now)) && dose.state != DoseState.unasked) dose,
          ].reversed.toList();
          final open = doses.pastOpen;
          // The hours are in the card of today, each with its dose.
          final presentation = ReminderPresentation.of(course, doseTimes: false);
          final petName = reminderPetName(course);
          return ReminderPageShell(
            title: course.title,
            actions: [
              OutlineIconButton(
                tooltip: l10n.commonEdit,
                onPressed: _openEdit,
                icon: Icons.edit_outlined,
              ),
            ],
            petName: course.petName,
            petId: course.petId,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  [if (petName.isNotEmpty) petName, presentation.dateLabel].join(' · '),
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: 2),
                Text(_when(context, course), style: AppTextStyles.bodySmall),
                if (course.note.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(course.note.trim(), style: AppTextStyles.body),
                ],
                const SizedBox(height: AppSpacing.lg),
                if (today.any((dose) => dose.state != DoseState.unasked)) ...[
                  _DosesCard(
                    title: l10n.remindersTodayCapitalized,
                    rows: [
                      for (final dose in today)
                        if (dose.state != DoseState.unasked) DoseRow(dose: dose, now: now),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (earlier.isNotEmpty) ...[
                  _DosesCard(
                    title: l10n.dosesEarlierTitle,
                    rows: [
                      for (final dose in earlier) DoseRow(dose: dose, now: now, withDay: true),
                      if (open.length > 1)
                        TextButton(
                          key: const ValueKey('doses-all-unknown'),
                          onPressed: () => unawaited(forgetDoses(open)),
                          child: Text(l10n.dosesAllUnknown, textAlign: TextAlign.center),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (course.isDone)
                  OutlinedButton.icon(
                    onPressed: () => _reopen(course),
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: Text(l10n.remindersMarkToDo),
                  )
                else
                  TextButton(
                    onPressed: () =>
                        unawaited(askToConcludeCourse(context, course, onDealtWith: _close)),
                    child: Text(l10n.remindersCourseEnd),
                  ),
                _deleteButton(context),
              ],
            ),
          );
        },
      );
}

class _DosesCard extends StatelessWidget {
  const _DosesCard({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(title, style: AppTextStyles.title)),
            const SizedBox(height: AppSpacing.xs),
            ...rows,
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      width: double.infinity,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppColors.secondaryStrong),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormPanel extends StatelessWidget {
  const _FormPanel({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_FormItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xl),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _ReadValue(label: item.label, value: item.value, sign: item.sign),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormItem {
  const _FormItem({
    required this.label,
    required this.value,
    this.sign,
  });

  final String label;
  final String value;

  /// Before the value.
  final Widget? sign;
}

class _ReadValue extends StatelessWidget {
  const _ReadValue({
    required this.label,
    required this.value,
    this.sign,
  });

  final String label;
  final String value;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 2),
        Row(
          children: [
            if (sign != null) ...[sign!, const SizedBox(width: AppSpacing.sm)],
            Flexible(
              child: Text(value, style: AppTextStyles.body.copyWith(color: AppColors.text)),
            ),
          ],
        ),
      ],
    );
  }
}
