import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../../shared/navigation/pop_once.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../notifications/presentation/exact_alarm_permission.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../application/course_dose_service.dart';
import '../../application/pet_calendar.dart';
import '../../data/done_events_repository.dart';
import '../../data/reminder_answers_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/course_doses.dart';
import '../../domain/done_event.dart';
import '../../domain/reminder_completion.dart';
import '../pages/reminder_detail_page.dart';
import 'clock_time_picker.dart';
import 'past_activity_sheet.dart';
import 'reminder_completion_sheet.dart';

String _clock(DateTime at) => formatDisplayTime(at.hour, at.minute);

/// «08:00»; «In giornata» for a course without hours.
String doseTimeLabel(AppLocalizations l10n, CourseDose dose) =>
    dose.hasTime ? _clock(dose.planned) : l10n.homeNowAllDay;

/// Where [dose] stands, in words; empty while there is nothing to say but its time.
String doseStateLabel(AppLocalizations l10n, CourseDose dose, DateTime now) {
  final moved = dose.movedTo;
  switch (dose.state) {
    case DoseState.given:
      final at = dose.givenAt!;
      return isSameDay(at, dose.planned)
          ? l10n.dosesGivenAt(_clock(at))
          : l10n.dosesGivenOn('${formatAppShortDay(at)}, ${_clock(at)}');
    case DoseState.notGiven:
      return l10n.dosesNotGiven;
    case DoseState.unknown:
      return l10n.dosesUnknown;
    case DoseState.unasked:
      return '';
    case DoseState.ahead || DoseState.open:
      if (moved != null && moved.isAfter(now)) return l10n.dosesMovedTo(_clock(moved));
      return dose.waits(now) ? l10n.dosesToMark : '';
  }
}

/// «08:00 · Da segnare».
String doseLine(AppLocalizations l10n, CourseDose dose, DateTime now) {
  final state = doseStateLabel(l10n, dose, now);
  return [doseTimeLabel(l10n, dose), if (state.isNotEmpty) state].join(' · ');
}

/// What stands at the end of the row of a dose: a circle only when it can be marked.
class DoseMark extends StatelessWidget {
  const DoseMark({super.key, required this.dose, required this.now});

  final CourseDose dose;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final moved = dose.movedTo;
    if (dose.isToCome || dose.state == DoseState.unasked) {
      return Icon(
        moved == null ? Icons.schedule_rounded : Icons.notifications_active_outlined,
        size: 22,
        color: AppColors.secondaryText,
      );
    }
    final given = dose.state == DoseState.given;
    final ink = dose.isOpen ? AppColors.text : AppColors.secondaryText;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: given ? AppColors.primary : null,
        border: given ? null : Border.all(color: ink, width: 2.5),
      ),
      child: switch (dose.state) {
        DoseState.given => Icon(Icons.check_rounded, size: 18, color: AppColors.onPrimary),
        DoseState.notGiven => Icon(Icons.remove_rounded, size: 18, color: ink),
        DoseState.unknown => Icon(Icons.question_mark_rounded, size: 15, color: ink),
        _ => null,
      },
    );
  }
}

/// The mark of a dose, to touch: see [tapDose].
class DoseMarkButton extends StatelessWidget {
  const DoseMarkButton({super.key, required this.dose, required this.now, required this.onTap});

  final CourseDose dose;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: dose.isOpen
          ? '${l10n.remindersDoneTooltip}: ${dose.course.title}, ${doseTimeLabel(l10n, dose)}'
          : '${dose.course.title}, ${doseLine(l10n, dose, now)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        key: ValueKey('dose-mark-${dose.key}'),
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(child: DoseMark(dose: dose, now: now)),
        ),
      ),
    );
  }
}

/// A tap on the circle of a dose. Near its time «Fatta» can only mean now, so it is done
/// at once; otherwise, and when it has an answer already, its sheet opens: a second tap
/// never takes anything away nor moves on to the next dose.
Future<void> tapDose(
  BuildContext context,
  CourseDose shown, {
  DateTime Function() now = DateTime.now,
}) async {
  // What is on screen may be of a minute ago.
  final dose = _asItIs(shown, now);
  if (dose.isNow(now())) return answerDose(dose, DoseAnswer.given, now: now);
  await showDoseSheet(context, dose, now: now);
}

CourseDose _asItIs(CourseDose shown, DateTime Function() now) =>
    CourseDoseService(now: now).dosesOf(shown.course).find(shown.planned, shown.time) ?? shown;

/// Says it at once, with «Annulla»; only the last thing said stays.
Future<void> answerDose(
  CourseDose dose,
  DoseAnswer answer, {
  DateTime? givenAt,
  DateTime Function() now = DateTime.now,
}) async {
  final service = CourseDoseService(now: now);
  final before = dose.isAnswered ? dose : null;
  final result = await service.answer([dose], answer, givenAt: givenAt);
  final after = _asItIs(dose, now);
  final state = doseStateLabel(appL10n, after, now());
  _say(
    '${dose.course.title}, ${doseTimeLabel(appL10n, dose)}'
    '${state.isEmpty ? '' : ' · $state'}',
    onUndo: answer == DoseAnswer.reopened
        ? null
        : () => unawaited(service.answer(
              [dose],
              switch (before?.state) {
                DoseState.given => DoseAnswer.given,
                DoseState.notGiven => DoseAnswer.notGiven,
                DoseState.unknown => DoseAnswer.unknown,
                _ => DoseAnswer.reopened,
              },
              givenAt: before?.givenAt,
            )),
  );
  unawaited(result.saved.then((saved) {
    switch (saved) {
      case DoseKept():
        break;
      case DoseAlreadyGiven(:final givenAt):
        _say(appL10n.dosesAlreadyGiven(_clock(givenAt)));
      case DoseRefused(:final message):
        _say(message);
    }
  }));
}

/// «Non ricordo» for all of [doses], the ones of the days before.
Future<void> forgetDoses(List<CourseDose> doses, {DateTime Function() now = DateTime.now}) async {
  if (doses.isEmpty) return;
  final service = CourseDoseService(now: now);
  final result = await service.answer(doses, DoseAnswer.unknown);
  _say(
    '${doses.first.course.title} · ${appL10n.dosesUnknown}',
    onUndo: () => unawaited(service.answer(doses, DoseAnswer.reopened)),
  );
  unawaited(result.saved.then((saved) {
    if (saved case DoseRefused(:final message)) _say(message);
  }));
}

void _say(String message, {VoidCallback? onUndo}) => AppRouter.scaffoldMessengerKey.currentState
  // One left from the dose before would answer for this one.
  ?..clearSnackBars()
  ..showSnackBar(SnackBar(
    content: Text(message),
    persist: false,
    duration: Duration(seconds: onUndo == null ? 4 : 6),
    action: onUndo == null
        ? null
        : SnackBarAction(label: appL10n.memorialUndo, onPressed: onUndo),
  ));

sealed class _Choice {
  const _Choice();
}

class _Answer extends _Choice {
  const _Answer(this.answer, [this.givenAt]);

  final DoseAnswer answer;
  final DateTime? givenAt;
}

class _Move extends _Choice {
  const _Move(this.at);

  final DateTime at;
}

class _Note extends _Choice {
  const _Note();
}

class _OpenCourse extends _Choice {
  const _OpenCourse();
}

/// The window of one dose: what it is, what was answered, and what can be done now.
/// [fromCourse]: the page of its course is under it already.
Future<void> showDoseSheet(
  BuildContext context,
  CourseDose dose, {
  DateTime Function() now = DateTime.now,
  bool fromCourse = false,
}) async {
  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.large)),
    ),
    builder: (_) => _DoseSheet(dose: dose, now: now, fromCourse: fromCourse),
  );
  switch (choice) {
    case null:
      return;
    case _Answer(:final answer, :final givenAt):
      await answerDose(dose, answer, givenAt: givenAt, now: now);
    case _Move(:final at):
      final service = CourseDoseService(now: now);
      final before = dose.movedTo;
      at == dose.planned ? await service.undoMove(dose) : await service.move(dose, at);
      _say(
        '${dose.course.title}, ${doseTimeLabel(appL10n, dose)}'
        '${at == dose.planned ? '' : ' · ${appL10n.dosesMovedTo(_clock(at))}'}',
        onUndo: () => unawaited(service.undoMove(dose, before: before)),
      );
      // An hour was just chosen.
      await maybeAskExactAlarmPermission(AppRouter.navigatorKey.currentContext);
    case _Note():
      if (context.mounted) await _openNote(context, dose);
    case _OpenCourse():
      if (context.mounted) openCoursePage(context, dose.course);
  }
}

void openCoursePage(BuildContext context, ReminderEntry course) => unawaited(Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => ReminderDetailPage(reminder: course))));

/// What to do about a course as a whole: the dose to mark now, when there is just one
/// answer to give; otherwise its page, with all of them.
Future<void> openCourseDoses(
  BuildContext context,
  ReminderEntry course, {
  DateTime Function() now = DateTime.now,
}) async {
  final doses = CourseDoseService(now: now).dosesOf(course);
  final open = [
    ...doses.pastOpen,
    for (final dose in doses.today)
      if (dose.isOpen) dose,
  ];
  if (open.length == 1) return showDoseSheet(context, open.single, now: now);
  openCoursePage(context, course);
}

/// The note of the day in the medical history; of the dose where there is none.
Future<void> _openNote(BuildContext context, CourseDose dose) async {
  final course = dose.course;
  final pets = PetDemoStore.instance;
  final pet = (course.petId == null ? null : pets.byId(course.petId!)) ?? pets.byName(course.petName);
  if (pet == null) return;
  MedicalRecordEntry? record;
  DoneEvent? event;
  try {
    record = (await MedicalRecordsRepository().loadRecords())
        .where((one) => one.id == completedRecordId(course, on: dose.day))
        .firstOrNull;
    if (record == null) {
      event = (await DoneEventsRepository().load(petId: pet.id))
          .where((one) => one.id == 'done-${dose.key}')
          .firstOrNull;
    }
  } catch (_) {
    // Opened empty, a note would be written over the one that could not be read.
    _say(appL10n.remindersSyncErrorBody);
    return;
  }
  if (!context.mounted) return;
  await showPastActivity(
    context,
    activity: PastActivity(
      day: dose.day,
      reminder: course,
      record: record,
      event: event ??
          DoneEvent.ofDose(
            course,
            AnsweredOccurrence.dose(
              reminderId: course.id,
              dueAt: dose.planned,
              dose: dose.time,
              answer: switch (dose.state) {
                DoseState.given => DoseAnswer.given,
                DoseState.notGiven => DoseAnswer.notGiven,
                _ => DoseAnswer.unknown,
              },
              at: dose.givenAt ?? dose.planned,
            ),
            petId: pet.id,
          ),
    ),
    pet: pet,
  );
}

class _DoseSheet extends StatefulWidget {
  const _DoseSheet({required this.dose, required this.now, required this.fromCourse});

  final CourseDose dose;
  final DateTime Function() now;
  final bool fromCourse;

  @override
  State<_DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends State<_DoseSheet> {
  String? _error;

  CourseDose get _dose => widget.dose;

  void _answer(DoseAnswer answer, [DateTime? at]) => popOnce(context, _Answer(answer, at));

  Future<void> _pickGiven() async {
    final now = widget.now();
    final picked = await showClockTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
          _dose.givenAt ?? (_dose.hasTime && !_dose.at.isAfter(now) ? _dose.at : now)),
    );
    if (picked == null || !mounted) return;
    final at = doseMoment(_dose, picked.hour, picked.minute, (at) => !at.isAfter(now));
    if (at == null) {
      setState(() => _error = context.l10n.dosesTimeAhead);
    } else {
      _answer(DoseAnswer.given, at);
    }
  }

  /// Between now and the next dose, and never before the one that precedes it.
  ({DateTime from, DateTime to}) get _room {
    final around = CourseDoseService(now: widget.now).dosesOf(_dose.course).around(_dose);
    final now = widget.now();
    final before = around.before;
    return (
      from: before != null && before.isAfter(now) ? before : now,
      to: around.after ?? _dose.planned.add(const Duration(hours: 18)),
    );
  }

  Future<void> _pickMove({required bool later}) async {
    final room = _room;
    final inAnHour = widget.now().add(const Duration(hours: 1));
    final picked = await showClockTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
          later ? (inAnHour.isBefore(room.to) ? inAnHour : widget.now()) : _dose.at),
    );
    if (picked == null || !mounted) return;
    final at = doseMoment(
        _dose, picked.hour, picked.minute, (at) => at.isAfter(room.from) && at.isBefore(room.to));
    if (at == null) {
      setState(() =>
          _error = context.l10n.dosesMoveRange(_clock(room.from), _clock(room.to)));
    } else {
      popOnce(context, _Move(at));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = widget.now();
    final dose = _dose;
    final petName = reminderPetName(dose.course);
    final today = isSameDay(dose.planned, now);
    final day = today
        ? l10n.remindersTodayCapitalized
        : formatAppWeekdayDayMonth(dose.planned, withYear: dose.planned.year != now.year);
    final canWait = dose.hasTime && _room.to.isAfter(now.add(const Duration(minutes: 1)));

    Widget main(String label, VoidCallback onPressed) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onPressed, child: Text(label)),
          ),
        );
    Widget also(String label, VoidCallback onPressed) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton(onPressed: onPressed, child: Text(label)),
          ),
        );
    Widget quiet(String label, VoidCallback onPressed) => SizedBox(
          width: double.infinity,
          child: TextButton(onPressed: onPressed, child: Text(label, textAlign: TextAlign.center)),
        );
    Widget said(String text) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(text, style: AppTextStyles.title),
        );

    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('dose-sheet'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${dose.course.title} · ${doseTimeLabel(l10n, dose)}', style: AppTextStyles.heading),
            const SizedBox(height: AppSpacing.xs),
            Text(petName.isEmpty ? day : '$petName · $day', style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Semantics(
                  liveRegion: true,
                  child: Text(error,
                      style: AppTextStyles.body.copyWith(color: AppColors.dangerStrong)),
                ),
              ),
            ...switch (dose.state) {
              DoseState.ahead => [
                  if (dose.movedTo case final moved?) said(l10n.dosesMovedTo(_clock(moved))),
                  said(isSameDay(dose.opensAt, now)
                      ? l10n.dosesOpensAt(_clock(dose.opensAt))
                      : l10n.dosesOpensOn(
                          formatAppDayMonth(dose.opensAt), _clock(dose.opensAt))),
                  if (dose.hasTime) ...[
                    also(l10n.dosesMoveOne, () => unawaited(_pickMove(later: false))),
                    Text(l10n.dosesMoveHint, style: AppTextStyles.bodySmall),
                  ],
                ],
              DoseState.open => [
                  // Always, near its time too: the notice may be answered later than the
                  // dose was given.
                  said(l10n.dosesWhenGiven),
                  if (dose.hasTime && now.difference(dose.at).inMinutes > 0)
                    main(l10n.dosesAtTime(_clock(dose.at)),
                        () => _answer(DoseAnswer.given, dose.at)),
                  // Of an earlier day, «now» would be today's one.
                  if (today)
                    main(l10n.dosesNowAt(_clock(now)),
                        () => _answer(DoseAnswer.given, widget.now())),
                  also(l10n.dosesOtherTime, () => unawaited(_pickGiven())),
                  also(l10n.dosesNotGiven, () => _answer(DoseAnswer.notGiven)),
                  if (!today) also(l10n.dosesUnknown, () => _answer(DoseAnswer.unknown)),
                  if (today && canWait)
                    quiet(l10n.dosesRemindLater, () => unawaited(_pickMove(later: true))),
                ],
              DoseState.unasked => const <Widget>[],
              _ => [
                  said(doseStateLabel(l10n, dose, now)),
                  if (dose.state == DoseState.given)
                    also(l10n.dosesChangeTime, () => unawaited(_pickGiven())),
                  also(l10n.medFieldNotes, () => popOnce(context, const _Note())),
                  if (!dose.course.isDone || _closedByItself)
                    quiet(l10n.remindersMarkToDo, () => _answer(DoseAnswer.reopened)),
                ],
            },
            if (!widget.fromCourse)
              quiet(l10n.dosesOpenCourse, () => popOnce(context, const _OpenCourse())),
          ],
        ),
      ),
    );
  }

  /// Ended with its last dose, not by «Concludi il ciclo»: opening a dose opens it again.
  bool get _closedByItself => !ReminderAnswersStore.instance.answers
      .any((one) => one.reminderId == _dose.course.id && one.concluded);
}

/// The row of a dose where its course is already said: on the course's page.
class DoseRow extends StatelessWidget {
  const DoseRow({super.key, required this.dose, required this.now, this.withDay = false});

  final CourseDose dose;
  final DateTime now;

  /// «gio 31 dic · 08:00».
  final bool withDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = doseStateLabel(l10n, dose, now);
    final time = doseTimeLabel(l10n, dose);
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: ValueKey('dose-row-${dose.key}'),
            onTap: () => unawaited(showDoseSheet(context, dose, fromCourse: true)),
            borderRadius: BorderRadius.circular(AppRadii.medium),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    withDay ? '${formatAppShortDay(dose.planned)} · $time' : time,
                    style: AppTextStyles.title.copyWith(fontSize: 17),
                  ),
                  if (state.isNotEmpty)
                    Text(
                      state,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: dose.waits(now) ? FontWeight.w700 : null,
                        color: dose.waits(now) ? AppColors.text : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        DoseMarkButton(dose: dose, now: now, onTap: () => unawaited(tapDose(context, dose))),
      ],
    );
  }
}
