import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/navigation/pop_once.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../pets/domain/pet_models.dart';
import '../../application/pet_calendar.dart';
import '../../data/done_events_repository.dart';
import '../../data/reminders_repository.dart';
import '../../domain/done_event.dart';

/// What was chosen in the sheet; closing it leaves everything as it was.
sealed class _Choice {
  const _Choice();
}

class _SaveNote extends _Choice {
  const _SaveNote(this.notes);

  /// Empty: the note goes, the activity stays.
  final String notes;
}

class _OpenIt extends _Choice {
  const _OpenIt();
}

/// Something done by [pet]: when it was, and its note, to write, change or take away
/// (owner, 30 Dec). [onOpen] opens the reminder or the entry of the history it is from.
Future<void> showPastActivity(
  BuildContext context, {
  required PastActivity activity,
  required PetProfile pet,
  DoneEventsRepository? events,
  MedicalRecordsRepository? records,
  VoidCallback? onOpen,
}) async {
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.large)),
    ),
    builder: (_) => _PastActivitySheet(activity: activity, canOpen: onOpen != null),
  );
  switch (choice) {
    case null:
      return;
    case _OpenIt():
      onOpen?.call();
    case _SaveNote(:final notes):
      Future<void> save(String text) =>
          _saveNote(activity, pet, text, events: events, records: records);
      final l10n = appL10n;
      final saved = await _tried(() => save(notes));
      if (saved != null) {
        _say(saved);
      } else {
        _say(
          notes.isEmpty ? l10n.remindersNoteDeleted : l10n.remindersNoteSaved,
          onUndo: notes.isEmpty
              ? () => unawaited(() async {
                    final failure = await _tried(() => save(activity.notes));
                    if (failure != null) _say(failure);
                  }())
              : null,
        );
      }
  }
}

/// The note goes where the activity is kept: in the entry of the medical history, the
/// one «Storico» and its PDF show, or in the row of the done events.
Future<void> _saveNote(
  PastActivity activity,
  PetProfile pet,
  String notes, {
  DoneEventsRepository? events,
  MedicalRecordsRepository? records,
}) async {
  if (activity.record case final record?) {
    await (records ?? MedicalRecordsRepository()).updateRecordDetails(record.copyWith(notes: notes));
    return;
  }
  final reminder = activity.reminder;
  final event = activity.event ??
      (reminder == null
          ? null
          : DoneEvent.of(reminder, petId: pet.id, doneAt: activity.day, on: activity.day));
  if (event != null) await (events ?? DoneEventsRepository()).saveNotes(event, notes);
}

/// What to say when it fails; null when it went well.
Future<String?> _tried(Future<void> Function() action) async {
  try {
    await action();
    return null;
  } on MedicalRecordSaveException catch (error) {
    return error.message;
  } on ReminderSyncException catch (error) {
    return error.message;
  }
}

void _say(String message, {VoidCallback? onUndo}) => AppRouter.scaffoldMessengerKey.currentState
  // About the same note: the one before has nothing more to say.
  ?..removeCurrentSnackBar()
  ..showSnackBar(SnackBar(
    content: Text(message),
    persist: false,
    duration: Duration(seconds: onUndo == null ? 4 : 8),
    action: onUndo == null
        ? null
        : SnackBarAction(label: appL10n.memorialUndo, onPressed: onUndo),
  ));

class _PastActivitySheet extends StatefulWidget {
  const _PastActivitySheet({required this.activity, required this.canOpen});

  final PastActivity activity;
  final bool canOpen;

  @override
  State<_PastActivitySheet> createState() => _PastActivitySheetState();
}

class _PastActivitySheetState extends State<_PastActivitySheet> {
  late final TextEditingController _notes = TextEditingController(text: widget.activity.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activity = widget.activity;
    final day = activity.day;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(activity.title, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${l10n.homeNowDone} · '
                '${formatAppWeekdayDayMonth(day, withYear: day.year != DateTime.now().year)}',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.md),
              AppField(
                label: l10n.medFieldNotes,
                child: TextField(
                  key: const ValueKey('past-activity-note'),
                  controller: _notes,
                  minLines: 3,
                  maxLines: 8,
                  maxLength: DoneEvent.maxNotes,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(),
                ),
              ),
              if (activity.record != null)
                Text(l10n.remindersNoteAlsoInHistory, style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => popOnce(context, _SaveNote(_notes.text.trim())),
                  child: Text(l10n.commonSave),
                ),
              ),
              if (activity.notes.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => popOnce(context, const _SaveNote('')),
                    child: Text(l10n.remindersNoteDelete,
                        style: TextStyle(color: AppColors.danger)),
                  ),
                ),
              if (widget.canOpen)
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => popOnce(context, const _OpenIt()),
                    child: Text(activity.record != null
                        ? l10n.remindersOpenInHistory
                        : l10n.remindersOpenReminder),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
