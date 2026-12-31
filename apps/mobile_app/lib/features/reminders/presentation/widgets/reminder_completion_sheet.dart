import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/formatters/date_input_formatter.dart';
import '../../../../shared/navigation/pop_once.dart';
import '../../../../shared/widgets/typed_date_field.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../notifications/presentation/exact_alarm_permission.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../application/reminder_completion_service.dart';
import '../../data/reminders_repository.dart';
import '../../domain/done_event.dart';
import '../../domain/reminder_category.dart';
import '../../domain/reminder_completion.dart';
import 'reminder_category_picker.dart';
import 'reminder_postpone_sheet.dart';
import '../../../../shared/widgets/app_field.dart';

/// What the owner answered to "Fatto?".
sealed class ReminderAnswer {
  const ReminderAnswer();
}

class ReminderDone extends ReminderAnswer {
  const ReminderDone({
    required this.category,
    required this.eventDate,
    required this.title,
    this.subtype,
    this.notes = '',
  });

  final ReminderCategory category;
  final DateTime eventDate;
  final String title;
  final String? subtype;
  final String notes;
}

class ReminderPostponed extends ReminderAnswer {
  const ReminderPostponed(this.until);

  /// The moment chosen in "Quando vuoi che te lo ricordi?".
  final DateTime until;
}

class ReminderNotDone extends ReminderAnswer {
  const ReminderNotDone();
}

/// «Concludi il ciclo», already confirmed.
class ReminderCourseEnded extends ReminderAnswer {
  const ReminderCourseEnded();
}

/// The animal's name for [reminder]: the one in the pet list by id first (a
/// reminder read back from the server or a notification may carry no name),
/// then the name saved on the reminder. Empty when neither is known.
String reminderPetName(ReminderEntry reminder) {
  final petId = reminder.petId;
  final pet = petId == null ? null : PetDemoStore.instance.byId(petId);
  return (pet?.name ?? reminder.petName).trim();
}

/// Asks "Fatto? Registralo nello storico" for [reminder] and carries out the
/// answer (see [ReminderCompletionService]). Returns true when the reminder was
/// dealt with (done or "non fatto"), false when postponed (to the moment asked
/// for by [askPostponeMoment]), dismissed, or about a course still under way,
/// which keeps its days after «Fatto» as after "non fatto".
///
/// [onDealtWith] is called when it is going to return true, without waiting for the
/// server: a page about this reminder can close at once.
///
/// Used by the reminders list and detail, the pet's Promemoria tab, the app's
/// own question when a reminder falls due and the notification tap, so all of
/// them behave the same.
Future<bool> askToCompleteReminder(
  BuildContext context,
  ReminderEntry reminder, {
  ReminderCompletionService? service,
  DateTime Function() now = DateTime.now,
  Future<bool> Function(ReminderEntry reminder)? alertsCanRing,
  VoidCallback? onDealtWith,
}) async {
  final answer = await showModalBottomSheet<ReminderAnswer>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.large)),
    ),
    builder: (_) => _CompletionSheet(
      reminder: reminder,
      now: now,
      askPostpone: (sheetContext) => askPostponeMoment(
        sheetContext,
        reminder,
        now: now,
        alertsCanRing: alertsCanRing,
      ),
    ),
  );
  if (answer == null) return false;
  return _carryOut(answer, reminder, service: service, now: now, onDealtWith: onDealtWith);
}

/// «Concludi il ciclo» for the course [reminder]: asks first, saying how many
/// days go. Returns true when the course was ended.
Future<bool> askToConcludeCourse(
  BuildContext context,
  ReminderEntry reminder, {
  ReminderCompletionService? service,
  DateTime Function() now = DateTime.now,
  VoidCallback? onDealtWith,
}) async {
  if (!await _confirmCourseEnd(context, reminder, now())) return false;
  return _carryOut(const ReminderCourseEnded(), reminder,
      service: service, now: now, onDealtWith: onDealtWith);
}

Future<bool> _confirmCourseEnd(BuildContext context, ReminderEntry course, DateTime now) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.remindersCourseEnd),
        content: Text(dialogContext.l10n.remindersCourseEndBody(courseDaysAfterToday(course, now))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.remindersCourseEnd),
          ),
        ],
      ),
    ) ??
    false;

Future<bool> _carryOut(
  ReminderAnswer answer,
  ReminderEntry reminder, {
  required ReminderCompletionService? service,
  required DateTime Function() now,
  VoidCallback? onDealtWith,
}) async {
  final completion = service ?? ReminderCompletionService();
  final l10n = appL10n;
  final goesOn = courseGoesOn(reminder, now());
  String? message;
  MedicalRecordEntry? written;
  var undoable = false;
  var handled = true;
  if (switch (answer) {
    ReminderDone() => !goesOn,
    ReminderNotDone() => !keepsRunningWhenNotDone(reminder, now()),
    ReminderCourseEnded() => true,
    ReminderPostponed() => false,
  }) {
    onDealtWith?.call();
  }
  try {
    switch (answer) {
      case ReminderDone():
        final record = await completion.confirmDone(
          reminder,
          category: answer.category,
          eventDate: answer.eventDate,
          title: answer.title,
          subtype: answer.subtype,
          notes: answer.notes,
        );
        written = record;
        // A course that goes on without an entry of the day: nothing was written.
        undoable = !goesOn || record != null;
        final petName = reminderPetName(reminder);
        final recorded = record == null || petName.isEmpty
            ? null
            : l10n.remindersDoneRecorded(petName);
        if (goesOn) {
          // Nothing but the entry of the day was written, if any.
          message = [if (recorded != null) recorded, l10n.remindersDoneCourseContinues].join(' ');
          handled = false;
        } else {
          message = recorded ?? l10n.remindersDoneMarked;
        }
      case ReminderNotDone():
        final closed = await completion.dismiss(reminder);
        // A course still under way keeps its days: nothing was closed.
        message = closed ? l10n.remindersDoneDismissed : l10n.remindersDoneCourseContinues;
        handled = closed;
        undoable = closed;
      case ReminderCourseEnded():
        await completion.concludeCourse(reminder);
        message = l10n.remindersCourseEnded;
        undoable = true;
      case ReminderPostponed(:final until):
        await completion.postpone(reminder, until);
        message = l10n.remindersPostponedTo(postponeMomentLabel(until, now()));
        handled = false;
    }
  } on MedicalRecordSaveException catch (error) {
    message = error.message;
    handled = false;
  } on ReminderSyncException catch (error) {
    message = error.message;
    handled = false;
  }
  AppRouter.scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
    content: Text(message),
    // With an action it would stay until touched.
    persist: false,
    duration: Duration(seconds: undoable ? 8 : 4),
    action: undoable
        ? SnackBarAction(
            label: l10n.memorialUndo,
            onPressed: () => unawaited(_undo(completion, reminder, written)),
          )
        : null,
  ));
  if (answer is ReminderPostponed) {
    // An hour was just chosen. Waited for, so that the next question of
    // ReminderCompletionPrompter does not open over this window.
    await maybeAskExactAlarmPermission(AppRouter.navigatorKey.currentContext);
  }
  return handled;
}

/// «Annulla» in the notice after an answer.
Future<void> _undo(
  ReminderCompletionService completion,
  ReminderEntry before,
  MedicalRecordEntry? written,
) async {
  String? failure;
  try {
    await completion.undo(before, written: written);
  } on MedicalRecordSaveException catch (error) {
    failure = error.message;
  } on ReminderSyncException catch (error) {
    failure = error.message;
  }
  if (failure == null) return;
  AppRouter.scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(failure)));
}

class _CompletionSheet extends StatefulWidget {
  const _CompletionSheet({
    required this.reminder,
    required this.now,
    required this.askPostpone,
  });

  final ReminderEntry reminder;
  final DateTime Function() now;
  final Future<DateTime?> Function(BuildContext context) askPostpone;

  @override
  State<_CompletionSheet> createState() => _CompletionSheetState();
}

class _CompletionSheetState extends State<_CompletionSheet> {
  late final List<ReminderCategory> _offered;
  late ReminderCategory _category;
  String? _subtype;
  late final TextEditingController _title = TextEditingController(text: widget.reminder.title);
  late final TextEditingController _date = TextEditingController(
    text: formatDateForInput(defaultEventDay(widget.reminder, widget.now())),
  );
  final TextEditingController _notes = TextEditingController();
  String? _dateError;

  @override
  void initState() {
    super.initState();
    final petId = widget.reminder.petId;
    final pet = (petId == null ? null : PetDemoStore.instance.byId(petId)) ??
        PetDemoStore.instance.byName(widget.reminder.petName);
    _offered = ReminderCategory.offeredFor(pet?.species, breed: pet?.breed);
    final current = widget.reminder.effectiveCategory;
    // A category that makes no sense for this animal (a vaccine for a fish)
    // is not offered: start from the first clinical one that is.
    _category = _offered.contains(current) ? current : _offered.first;
    final saved = widget.reminder.subtype;
    _subtype = saved != null && _category.subtypes.contains(saved) ? saved : null;
  }

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = widget.now();
    final typed = parseStrictDate(_date.text) ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: typed.isAfter(today) ? today : typed,
      firstDate: DateTime(2000),
      lastDate: today,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() {
        _date.text = formatDateForInput(picked);
        _dateError = null;
      });
    }
  }

  void _confirm() {
    final date = parseStrictDate(_date.text.trim());
    if (_category.isClinical) {
      final error = date == null
          ? context.l10n.remindersDateInvalid
          // It has happened: never a day still to come.
          : date.isAfter(widget.now())
              ? context.l10n.monitoringErrorDateFuture
              : null;
      if (error != null) {
        setState(() => _dateError = error);
        return;
      }
    }
    popOnce(
      context,
      ReminderDone(
        category: _category,
        eventDate: date ?? widget.now(),
        title: _title.text.trim(),
        subtype: _subtype,
        notes: _notes.text.trim(),
      ),
    );
  }

  /// "Rimanda": closing the choice without choosing leaves this sheet as it was.
  Future<void> _postpone() async {
    if (!isTopRoute(context)) return;
    final until = await widget.askPostpone(context);
    if (until == null || !mounted) return;
    popOnce(context, ReminderPostponed(until));
  }

  /// «Concludi il ciclo»: a «no» to the question leaves this sheet as it was.
  Future<void> _endCourse() async {
    if (!isTopRoute(context)) return;
    if (!await _confirmCourseEnd(context, widget.reminder, widget.now()) || !mounted) return;
    popOnce(context, const ReminderCourseEnded());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reminder = widget.reminder;
    final clinical = _category.isClinical;
    final petName = reminderPetName(reminder);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.remindersDoneTitle, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.xs),
              Text(
                petName.isEmpty ? reminder.title : '${reminder.title} · $petName',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                clinical && petName.isNotEmpty
                    ? l10n.remindersDoneRecordHint(petName)
                    : l10n.remindersDonePlainHint,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              ReminderCategoryPicker(
                offered: _offered,
                category: _category,
                subtype: _subtype,
                showSubtypes: clinical,
                onCategory: (category) => setState(() {
                  _category = category;
                  if (!category.subtypes.contains(_subtype)) _subtype = null;
                }),
                onSubtype: (subtype) => setState(() => _subtype = subtype),
              ),
              if (clinical) ...[
                const SizedBox(height: AppSpacing.md),
                AppField(
                  label: l10n.remindersDoneFieldTitle,
                  child: TextField(controller: _title, decoration: _decoration()),
                ),
                const SizedBox(height: AppSpacing.md),
                AppField(
                  label: l10n.remindersDoneFieldDate,
                  child: TypedDateField(
                    controller: _date,
                    onPick: _pickDate,
                    pickIcon: Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.primary),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
                    decoration: _decoration(hint: l10n.remindersDatePlaceholder, error: _dateError),
                    onChanged: (_) {
                      if (_dateError != null) setState(() => _dateError = null);
                    },
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppField(
                label: l10n.remindersDoneFieldNotes,
                child: TextField(
                  controller: _notes,
                  maxLength: clinical ? null : DoneEvent.maxNotes,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoration(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _confirm,
                  child: Text(clinical
                      ? l10n.remindersDoneConfirmRecord
                      : l10n.remindersDoneConfirmPlain),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _postpone,
                      child: Text(l10n.remindersDonePostpone),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => popOnce(context, const ReminderNotDone()),
                      child: Text(l10n.remindersDoneNotDone),
                    ),
                  ),
                ],
              ),
              if (courseGoesOn(reminder, widget.now()))
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _endCourse,
                    child: Text(l10n.remindersCourseEnd,
                        style: TextStyle(color: AppColors.danger)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration({String? hint, String? error}) => InputDecoration(
        hintText: hint,
        errorText: error,
      );
}
