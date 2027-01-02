import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../medical_records/data/pet_conditions_repository.dart';
import '../../../medical_records/presentation/medical_records_controller.dart';
import '../../../medical_records/presentation/pages/pet_condition_form_page.dart';
import '../../../medical_records/presentation/record_file_actions.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/pet_calendar.dart';
import '../../data/done_events_repository.dart';
import '../../data/reminder_answers_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/done_event.dart';
import '../pages/reminder_detail_page.dart';
import 'month_calendar.dart';
import 'past_activity_sheet.dart';
import 'reminder_completion_sheet.dart';

/// Under an animal's reminders: its own calendar, with what is to come and everything that
/// has happened, notes included (owner, 30 Dec). «Storico» keeps only the medical part.
class PetCalendarSection extends StatefulWidget {
  const PetCalendarSection({
    super.key,
    required this.pet,
    required this.reminders,
    required this.pinnedAbove,
    required this.onAdd,
    this.recordsRepository,
    this.conditionsRepository,
    this.eventsRepository,
  });

  final PetProfile pet;

  /// All the reminders read, the closed ones included.
  final List<ReminderEntry> reminders;

  /// How much of the top of the page is always covered.
  final double pinnedAbove;

  /// A new reminder for this animal on that day.
  final ValueChanged<DateTime> onAdd;
  final MedicalRecordsRepository? recordsRepository;
  final PetConditionsRepository? conditionsRepository;
  final DoneEventsRepository? eventsRepository;

  @override
  State<PetCalendarSection> createState() => _PetCalendarSectionState();
}

class _PetCalendarSectionState extends State<PetCalendarSection> {
  final MonthCalendarController _month = MonthCalendarController();
  late final MedicalRecordsController _history = MedicalRecordsController(
    repository: widget.recordsRepository ?? MedicalRecordsRepository(),
    conditionsPetId: widget.pet.id,
    conditionsRepository: widget.conditionsRepository,
  );
  late final DoneEventsRepository _events = widget.eventsRepository ?? DoneEventsRepository();

  List<DoneEvent> _done = const [];
  int _reading = 0;

  @override
  void initState() {
    super.initState();
    unawaited(LayoutSettingsStore.instance.ensureLoaded());
    DoneEventsRepository.changes.addListener(_readEvents);
    _readEvents();
    unawaited(_bringFromPhone());
  }

  @override
  void dispose() {
    DoneEventsRepository.changes.removeListener(_readEvents);
    _history.dispose();
    _month.dispose();
    super.dispose();
  }

  /// The calendar does not wait for them; unread, what was there stays.
  void _readEvents() => unawaited(() async {
        final reading = ++_reading;
        try {
          final done = await _events.load(petId: widget.pet.id);
          if (mounted && reading == _reading) setState(() => _done = done);
        } catch (_) {}
      }());

  Future<void> _bringFromPhone() async {
    await ReminderAnswersStore.instance.ensureLoaded();
    await _events.fillOnce(doneEventsOnThisPhone(
      widget.reminders,
      ReminderAnswersStore.instance.answers,
      PetDemoStore.instance.list(),
    ));
  }

  void _push(Widget page) => unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)));

  void _openReminder(ReminderEntry shown) => _push(ReminderDetailPage(
      reminder: widget.reminders.firstWhere((one) => one.id == shown.id, orElse: () => shown)));

  void _open(PetCalendar calendar, ReminderEntry entry, DateTime day) {
    if (!calendar.doneOn(entry, day)) return _openReminder(entry);
    final past = calendar.past(entry, day);
    if (past.condition case final condition?) {
      return _push(PetConditionFormPage(pet: widget.pet, existing: condition));
    }
    final record = past.record;
    final reminder = past.reminder;
    unawaited(showPastActivity(
      context,
      activity: past,
      pet: widget.pet,
      events: _events,
      records: widget.recordsRepository,
      onOpen: record != null
          ? () {
              if (!mounted) return;
              unawaited(showRecordActions(context,
                  record: record, onChanged: () => unawaited(_history.reload())));
            }
          : reminder != null
              ? () {
                  if (mounted) _openReminder(reminder);
                }
              : null,
    ));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([
          _month,
          _history,
          ReminderAnswersStore.instance,
          LayoutSettingsStore.instance,
        ]),
        builder: (context, _) {
          final calendar = PetCalendar.of(
            pet: widget.pet,
            reminders: widget.reminders,
            now: DateTime.now(),
            answers: ReminderAnswersStore.instance.answers,
            askedFrom: ReminderAnswersStore.instance.askedFrom,
            records: _history.records ?? const [],
            conditions: _history.conditions ?? const [],
            events: _done,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(context.l10n.calendarTitle, style: AppTextStyles.heading),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(context.l10n.petsDetailCalendarHint(widget.pet.name),
                  style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSpacing.md),
              MonthCalendarView.box(
                controller: _month,
                reminders: calendar.entries,
                doneOn: calendar.doneOn,
                pets: [widget.pet],
                pinnedAbove: widget.pinnedAbove,
                onAdd: widget.onAdd,
                onOpenReminder: (entry, day) => _open(calendar, entry, day),
                onMarkDone: (reminder) => unawaited(askToCompleteReminder(context, reminder)),
                noteOf: (entry, day) => calendar.past(entry, day).notes,
              ),
            ],
          );
        },
      );
}
