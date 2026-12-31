import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/formatters/date_input_formatter.dart';
import '../../../../../shared/widgets/typed_date_field.dart';
import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/l10n.dart';
import '../../../../../l10n/regional_defaults.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../notifications/domain/notification_plan.dart' show kDefaultNotificationHour;
import '../../../pets/data/pet_demo_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/clock_time.dart';
import '../../domain/reminder_category.dart';
import '../widgets/reminder_category_picker.dart';
import '../../../../../l10n/date_formats.dart';
import 'clock_time_picker.dart';
import 'kind_sign.dart';
import 'reminder_page_parts.dart';
import '../../../../shared/widgets/app_field.dart';

/// Shared create/edit form: a required kind selector (spot/recurring/
/// course) drives which fields show below it, since each kind needs
/// different data (a single date; a next date + interval; a start date +
/// duration). Used by both [ReminderCreatePage] and [ReminderEditPage].
class ReminderForm extends StatefulWidget {
  const ReminderForm({super.key, 
    required this.petName,
    this.petId,
    required this.initial,
    this.initialDay,
    required this.onSave,
    required this.onCancel,
    this.clock = DateTime.now,
  });

  final String petName;

  /// The pet's id for a new reminder; an edited one keeps its own.
  final String? petId;
  final ReminderEntry? initial;

  /// The day a new reminder starts on (the day chosen in the calendar); null, or
  /// a day already gone = tomorrow.
  final DateTime? initialDay;
  final FutureOr<void> Function(ReminderEntry) onSave;
  final VoidCallback onCancel;

  /// The time now, for the time proposed: tests give their own.
  final DateTime Function() clock;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController =
      TextEditingController(text: widget.initial?.title ?? '');
  late final _noteController =
      TextEditingController(text: widget.initial?.note ?? '');

  late EventKind _kind = widget.initial?.kind ?? EventKind.spot;

  // The category follows the title and kind (a guess) until the owner picks
  // one; a saved reminder keeps its own. Only what suits the animal is offered.
  late final List<ReminderCategory> _offeredCategories = () {
    final store = PetDemoStore.instance;
    final id = widget.initial?.petId ?? widget.petId;
    final pet = (id == null ? null : store.byId(id)) ??
        store.byName(widget.initial?.petName ?? widget.petName);
    return ReminderCategory.offeredFor(pet?.species, breed: pet?.breed);
  }();
  late ReminderCategory _category = _initialCategory();
  late String? _subtype = widget.initial?.subtype;
  late bool _categoryChosen = widget.initial?.category != null;

  ReminderCategory _initialCategory() {
    final initial = widget.initial;
    return _usable(initial?.effectiveCategory ?? ReminderCategory.other);
  }

  /// [category] when it suits the animal, else the neutral one.
  ReminderCategory _usable(ReminderCategory category) =>
      _offeredCategories.contains(category) ? category : ReminderCategory.other;

  void _followGuess() {
    if (_categoryChosen) return;
    final guess = _usable(legacyReminderCategory(title: _titleController.text, kind: _kind));
    if (guess == _category) return;
    setState(() {
      _category = guess;
      if (!guess.subtypes.contains(_subtype)) _subtype = null;
    });
  }
  late final _dateController = TextEditingController(
    text: formatDateForInput(_initialDate()),
  );
  // The time of day lives apart from the typed date: changing the date keeps it.
  // Null = all day, what a new reminder is until the owner adds a time.
  late TimeOfDay? _time = widget.initial == null
      ? _startingTime()
      : widget.initial!.isAllDay
          ? null
          : TimeOfDay.fromDateTime(widget.initial!.dueAt);

  /// The owner chose the time, or all day: it is no longer proposed.
  bool _timeChosen = false;

  /// All day rings at 09:00: made for today after that, it would never ring, so
  /// the next full hour is proposed instead.
  TimeOfDay? _startingTime() {
    final now = widget.clock();
    final day = parseStrictDate(_dateController.text.trim());
    return day != null && isSameDay(day, now) && now.hour >= kDefaultNotificationHour
        ? _proposedTime()
        : null;
  }

  /// The day has changed: the proposal follows it.
  void _dayChanged() {
    if (widget.initial != null || _timeChosen) return;
    final time = _startingTime();
    if (time != _time) setState(() => _time = time);
  }

  @override
  void initState() {
    super.initState();
    _dateController.addListener(_dayChanged);
  }
  late final List<String> _doseTimes = [...?widget.initial?.doseTimes];
  late IntervalUnit _intervalUnit =
      widget.initial?.intervalUnit ?? IntervalUnit.days;
  late int _intervalValue = widget.initial?.intervalValue ?? 30;
  /// Of a saved reminder, when none of the ready ones is its own.
  late bool _customInterval = widget.initial?.kind == EventKind.recurring &&
      !_IntervalPresetChips.has(_intervalUnit, _intervalValue);
  late final _customIntervalController = TextEditingController(
      text: (widget.initial?.intervalValue ?? 30).toString());
  late int _courseDuration = widget.initial?.courseDurationDays ?? 5;

  late RecurrenceEnd _recurrenceEnd =
      widget.initial?.recurrenceEnd ?? RecurrenceEnd.never;
  late int _occurrenceCount = widget.initial?.occurrenceCount ?? 6;
  late final _recurrenceEndDateController = TextEditingController(
    text: formatDateForInput(
      widget.initial?.recurrenceEndDate ?? DateTime.now().add(const Duration(days: 365)),
    ),
  );
  late final _occurrenceCountController = TextEditingController(
      text: (widget.initial?.occurrenceCount ?? 6).toString());

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    _recurrenceEndDateController.dispose();
    _customIntervalController.dispose();
    _occurrenceCountController.dispose();
    super.dispose();
  }

  /// The day of the reminder; for a new one the day chosen in the calendar, or
  /// tomorrow.
  DateTime _initialDate() {
    final initial = widget.initial?.dueAt;
    if (initial != null) return initial;
    final today = dayOnly(DateTime.now());
    final chosen = widget.initialDay;
    if (chosen == null || dayOnly(chosen).isBefore(today)) return addCalendarDays(today, 1);
    return chosen;
  }

  /// Where the clock opens when a time is added: 09:00, or the next full hour
  /// when the day is today and that has gone.
  TimeOfDay _proposedTime() {
    final now = widget.clock();
    final day = parseStrictDate(_dateController.text);
    if (day == null || !isSameDay(day, now) || now.hour < 8) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
    return now.hour == 23
        ? const TimeOfDay(hour: 23, minute: 59)
        : TimeOfDay(hour: now.hour + 1, minute: 0);
  }

  /// Closing a picker hands the focus back to the field that had it, which
  /// reopened the keyboard over the Save button: no field keeps it.
  void _dropFocus() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pickDate() async {
    _dropFocus();
    final initialDate = parseStrictDate(_dateController.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      // A new reminder starts today or later; one being edited may keep a past date.
      firstDate: widget.initial == null
          ? DateTime.now()
          : DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      // Typing already happens in the field next to this icon (with its
      // gg/mm/aaaa slashes); the dialog only needs to offer the calendar.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() => _dateController.text = formatDateForInput(picked));
    }
  }

  Future<void> _pickTime() async {
    _dropFocus();
    final picked = await showClockTimePicker(
      context: context,
      initialTime: _time ?? _proposedTime(),
    );
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeChosen = true;
      });
    }
  }

  Future<void> _addDoseTime() async {
    _dropFocus();
    final picked = await showClockTimePicker(
      context: context,
      initialTime: _doseTimes.isEmpty
          ? const TimeOfDay(hour: 8, minute: 0)
          : const TimeOfDay(hour: 20, minute: 0),
      helpText: context.l10n.remindersDosePickerHelp,
    );
    if (picked == null) return;
    final time = formatClockTime(picked.hour, picked.minute);
    if (_doseTimes.contains(time)) return;
    setState(() => _doseTimes
      ..add(time)
      ..sort());
  }

  Future<void> _pickRecurrenceEndDate() async {
    _dropFocus();
    // Not before the reminder itself.
    final first = parseStrictDate(_dateController.text) ?? dayOnly(DateTime.now());
    final typed = parseStrictDate(_recurrenceEndDateController.text) ?? first;
    final last = addCalendarDays(first, 365 * 10);
    final picked = await showDatePicker(
      context: context,
      initialDate: typed.isBefore(first) ? first : (typed.isAfter(last) ? last : typed),
      firstDate: first,
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() => _recurrenceEndDateController.text = formatDateForInput(picked));
    }
  }

  String? _validateDate(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return context.l10n.remindersDateRequired;
    if (parseStrictDate(raw) == null) return appDateInputText(context.l10n.remindersDateInvalid);
    return null;
  }

  /// The last day of a recurring one: before the first it would never come up.
  String? _validateLastDate(String? value) {
    final invalid = _validateDate(value);
    if (invalid != null) return invalid;
    final first = parseStrictDate(_dateController.text.trim());
    final last = parseStrictDate(value!.trim())!;
    return first != null && last.isBefore(first) ? context.l10n.remindersLastDateTooEarly : null;
  }

  static const _numberMax = 999;

  /// Every how many days or months, for how many times.
  String? _validateNumber(String? value) {
    final number = int.tryParse((value ?? '').trim());
    return number == null || number < 1 || number > _numberMax
        ? context.l10n.remindersNumberRange(1, _numberMax)
        : null;
  }

  /// The first (or only) date of a reminder. A NEW reminder cannot start in the past:
  /// the day is checked against today, and a spot or recurring one against the
  /// chosen time too, if any (today at an hour already gone). Editing an existing one is
  /// not checked: an overdue reminder stays editable, and a recurring one moves
  /// forward on its own. Dates are the phone's own, so time zones need no care.
  String? _validateStartDate(String? value) {
    final invalid = _validateDate(value);
    if (invalid != null) return invalid;
    if (widget.initial != null) return null;
    final day = parseStrictDate(value!.trim())!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day.isBefore(today)) return context.l10n.remindersDatePast;
    if (_timeInUse != null &&
        _combine(day).isBefore(now.subtract(const Duration(minutes: 1)))) {
      return context.l10n.remindersTimePast;
    }
    return null;
  }

  /// The time the reminder is saved with. A course has none of its own (it rings
  /// at its dose times): only one saved with it keeps it.
  TimeOfDay? get _timeInUse =>
      _kind == EventKind.course && widget.initial?.kind != EventKind.course ? null : _time;

  /// The typed day at the chosen time of day; midnight when it is all day.
  DateTime _combine(DateTime day) => DateTime(
      day.year, day.month, day.day, _timeInUse?.hour ?? 0, _timeInUse?.minute ?? 0);

  /// While the reminder is being saved (the server takes a few seconds), the
  /// button shows it is working and cannot be pressed twice.
  bool _saving = false;

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final dueAt = _combine(parseStrictDate(_dateController.text.trim())!);
    final monthly = _kind == EventKind.recurring && _intervalUnit == IntervalUnit.months;
    // A monthly series started on the 29th-31st remembers that day (31 Jan, 28 Feb, 31 Mar).
    final initial = widget.initial;
    final keptAnchor = initial != null && isSameDay(initial.dueAt, dueAt) ? initial.anchorDay : null;
    final anchorDay = !monthly ? null : (dueAt.day > 28 ? dueAt.day : keptAnchor);
    final reminder = ReminderEntry(
      id: widget.initial?.id ??
          'promemoria-${DateTime.now().microsecondsSinceEpoch}',
      petName: widget.initial?.petName ?? widget.petName,
      petId: widget.initial?.petId ?? widget.petId,
      title: _titleController.text.trim(),
      kind: _kind,
      dueAt: dueAt,
      allDay: _timeInUse == null,
      anchorDay: anchorDay,
      note: _noteController.text.trim(),
      intervalUnit: _kind == EventKind.recurring ? _intervalUnit : null,
      intervalValue: _kind == EventKind.recurring ? _intervalValue : null,
      recurrenceEnd: _kind == EventKind.recurring ? _recurrenceEnd : null,
      occurrenceCount: _kind == EventKind.recurring &&
              _recurrenceEnd == RecurrenceEnd.afterOccurrences
          ? _occurrenceCount
          : null,
      recurrenceEndDate:
          _kind == EventKind.recurring && _recurrenceEnd == RecurrenceEnd.onDate
              ? parseStrictDate(_recurrenceEndDateController.text.trim())
              : null,
      courseDurationDays: _kind == EventKind.course ? _courseDuration : null,
      doseTimes: _kind == EventKind.course ? List.unmodifiable(_doseTimes) : const [],
      isDone: widget.initial?.isDone ?? false,
      category: _category,
      subtype: _category.subtypes.contains(_subtype) ? _subtype : null,
    );

    setState(() => _saving = true);
    try {
      await widget.onSave(reminder);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      // Mirrors the pet form: a date typo shows its error as soon as the
      // owner types it, not only after they hit Salva.
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(context.l10n.remindersFormKind),
            _KindSelector(
                value: _kind,
                onChanged: (kind) {
                  setState(() => _kind = kind);
                  _followGuess();
                }),
            const SizedBox(height: AppSpacing.lg),
            AppField(
              label: context.l10n.remindersFormTitleLabel,
              child: _TextField(
                controller: _titleController,
                hintText: widget.petName.isEmpty
                    ? context.l10n.remindersFormTitleHint
                    : context.l10n.remindersFormTitleHintWithPet(widget.petName),
                onChanged: (_) => _followGuess(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? context.l10n.remindersTitleRequired
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ReminderCategoryPicker(
              offered: _offeredCategories,
              category: _category,
              subtype: _subtype,
              onCategory: (category) => setState(() {
                _categoryChosen = true;
                _category = category;
                if (!category.subtypes.contains(_subtype)) _subtype = null;
              }),
              onSubtype: (subtype) => setState(() => _subtype = subtype),
            ),
            const SizedBox(height: AppSpacing.lg),
            _DatePickerField(
              label: switch (_kind) {
                EventKind.spot => context.l10n.remindersFieldDate,
                EventKind.recurring => context.l10n.remindersFieldNextDue,
                EventKind.course => context.l10n.remindersFieldStartDate,
              },
              controller: _dateController,
              onPick: _pickDate,
              validator: _validateStartDate,
            ),
            // A course is notified at its dose times instead.
            if (_kind != EventKind.course) ...[
              const SizedBox(height: AppSpacing.md),
              FieldLabel(context.l10n.remindersFieldTime),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ReminderKindChip(
                    key: const ValueKey('reminder-all-day'),
                    label: context.l10n.remindersAllDay,
                    selected: _time == null,
                    onTap: () => setState(() {
                      _time = null;
                      _timeChosen = true;
                    }),
                  ),
                  ReminderKindChip(
                    key: const ValueKey('reminder-time'),
                    leading: (ink) => Icon(Icons.schedule_rounded, size: 18, color: ink),
                    label: _time == null
                        ? context.l10n.remindersAddTime
                        : formatDisplayTime(_time!.hour, _time!.minute),
                    selected: _time != null,
                    onTap: _pickTime,
                  ),
                ],
              ),
            ],
            if (_kind == EventKind.recurring) ...[
              const SizedBox(height: AppSpacing.lg),
              FieldLabel(context.l10n.remindersRepeats),
              _IntervalPresetChips(
                selectedUnit: _intervalUnit,
                selectedValue: _intervalValue,
                isCustom: _customInterval,
                onPreset: (unit, value) => setState(() {
                  _customInterval = false;
                  _intervalUnit = unit;
                  _intervalValue = value;
                }),
                onCustom: () => setState(() {
                  _customInterval = true;
                  // What is written is what is saved.
                  _customIntervalController.text = '$_intervalValue';
                }),
              ),
              if (_customInterval) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _TextField(
                        key: const ValueKey('reminder-interval'),
                        controller: _customIntervalController,
                        hintText: context.l10n.remindersCustomNumberHint,
                        keyboardType: TextInputType.number,
                        validator: _validateNumber,
                        onChanged: (value) {
                          final parsed = int.tryParse(value);
                          if (parsed != null && parsed > 0) {
                            setState(() => _intervalValue = parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _UnitToggle(
                        value: _intervalUnit,
                        onChanged: (unit) =>
                            setState(() => _intervalUnit = unit),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FieldLabel(context.l10n.remindersRecurrenceEndLabel),
              _RecurrenceEndChips(
                value: _recurrenceEnd,
                onChanged: (end) => setState(() => _recurrenceEnd = end),
              ),
              if (_recurrenceEnd == RecurrenceEnd.afterOccurrences) ...[
                const SizedBox(height: AppSpacing.md),
                _TextField(
                  key: const ValueKey('reminder-times'),
                  controller: _occurrenceCountController,
                  hintText: context.l10n.remindersOccurrenceCountHint,
                  keyboardType: TextInputType.number,
                  validator: _validateNumber,
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    if (parsed != null && parsed > 0) {
                      setState(() => _occurrenceCount = parsed);
                    }
                  },
                ),
              ],
              if (_recurrenceEnd == RecurrenceEnd.onDate) ...[
                const SizedBox(height: AppSpacing.md),
                _DatePickerField(
                  label: context.l10n.remindersLastDate,
                  controller: _recurrenceEndDateController,
                  onPick: _pickRecurrenceEndDate,
                  validator: _validateLastDate,
                ),
              ],
            ],
            if (_kind == EventKind.course) ...[
              const SizedBox(height: AppSpacing.lg),
              FieldLabel(context.l10n.remindersCourseDuration),
              _DurationStepper(
                days: _courseDuration,
                onChanged: (days) => setState(() => _courseDuration = days),
              ),
              const SizedBox(height: AppSpacing.lg),
              FieldLabel(context.l10n.remindersDoseTimes),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final time in _doseTimes)
                    InputChip(
                      label: Text(time),
                      onDeleted: () => setState(() => _doseTimes.remove(time)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: Text(context.l10n.remindersAddDoseTime),
                    onPressed: _addDoseTime,
                  ),
                ],
              ),
              if (_doseTimes.isEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.remindersNoDoseTimesNote,
                  style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.lg),
            AppField(
              label: context.l10n.remindersFormNote,
              child: _TextField(
                controller: _noteController,
                hintText: context.l10n.remindersFormNoteHint,
                maxLines: 2,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: Text(context.l10n.remindersSavingLabel,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              )
                            : Text(context.l10n.commonSave)),
                const SizedBox(height: AppSpacing.sm),
                TextButton(onPressed: widget.onCancel, child: Text(context.l10n.commonCancel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A `SegmentedButton` here used to force all three options into equal
/// thirds regardless of label length — at narrow widths "Ricorrente" had no
/// room and wrapped one character per line. This lays out icon-over-label
/// instead, each option sized by [Expanded] with the label capped to one
/// line, so it never wraps no matter how tight the screen is.
class _KindSelector extends StatelessWidget {
  const _KindSelector({required this.value, required this.onChanged});

  final EventKind value;
  final ValueChanged<EventKind> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final kind in EventKind.values) ...[
          if (kind != EventKind.values.first) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _KindOption(
              kind: kind,
              selected: value == kind,
              onTap: () => onChanged(kind),
            ),
          ),
        ],
      ],
    );
  }
}

class _KindOption extends StatelessWidget {
  const _KindOption({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final EventKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.secondarySoft,
          borderRadius: BorderRadius.circular(AppRadii.large),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReminderKindSign(
              kind,
              size: 20,
              spoken: false,
              color: selected ? AppColors.onPrimary : AppColors.secondaryText,
            ),
            const SizedBox(height: 4),
            // The same height for the three, whatever each name takes.
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(14) * 1.4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  reminderKindName(context.l10n, kind),
                  maxLines: 1,
                  style: AppTextStyles.caption.copyWith(
                    color: selected ? AppColors.onPrimary : AppColors.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A typed date field (`gg/mm/aaaa` or the country's order): digits format themselves as the owner types
/// (see [TypedDateField]), and the trailing calendar icon still opens the
/// native picker and fills the field for those who'd rather tap than type.
class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.controller,
    required this.onPick,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final FutureOr<void> Function() onPick;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return AppField(
      label: label,
      child: TypedDateField(
        controller: controller,
        validator: validator,
        onPick: onPick,
        pickIcon: Icon(Icons.calendar_today_outlined,
            size: 18, color: AppColors.primary),
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
        decoration: InputDecoration(
          hintText: appDateInputText(context.l10n.remindersDatePlaceholder),
        ),
      ),
    );
  }
}

class _IntervalPresetChips extends StatelessWidget {
  const _IntervalPresetChips({
    required this.selectedUnit,
    required this.selectedValue,
    required this.isCustom,
    required this.onPreset,
    required this.onCustom,
  });

  final IntervalUnit selectedUnit;
  final int selectedValue;
  final bool isCustom;
  final void Function(IntervalUnit unit, int value) onPreset;
  final VoidCallback onCustom;

  /// Whether there is a ready choice for it.
  static bool has(IntervalUnit unit, int value) => switch (unit) {
        IntervalUnit.days => value == 7 || value == 30,
        IntervalUnit.months => value == 6 || value == 12,
      };

  bool _isSelected(IntervalUnit unit, int value) =>
      !isCustom && selectedUnit == unit && selectedValue == value;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _presetChip(context.l10n.remindersPreset7Days, _isSelected(IntervalUnit.days, 7),
            () => onPreset(IntervalUnit.days, 7)),
        _presetChip(context.l10n.remindersPreset30Days, _isSelected(IntervalUnit.days, 30),
            () => onPreset(IntervalUnit.days, 30)),
        _presetChip(context.l10n.remindersPreset6Months, _isSelected(IntervalUnit.months, 6),
            () => onPreset(IntervalUnit.months, 6)),
        _presetChip(context.l10n.remindersPreset12Months, _isSelected(IntervalUnit.months, 12),
            () => onPreset(IntervalUnit.months, 12)),
        _presetChip(context.l10n.remindersPresetCustom, isCustom, onCustom),
      ],
    );
  }

  Widget _presetChip(String label, bool selected, VoidCallback onTap) {
    return ReminderKindChip(label: label, selected: selected, onTap: onTap);
  }
}

class _RecurrenceEndChips extends StatelessWidget {
  const _RecurrenceEndChips({required this.value, required this.onChanged});

  final RecurrenceEnd value;
  final ValueChanged<RecurrenceEnd> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ReminderKindChip(
          label: context.l10n.remindersEndAlways,
          selected: value == RecurrenceEnd.never,
          onTap: () => onChanged(RecurrenceEnd.never),
        ),
        ReminderKindChip(
          label: context.l10n.remindersEndAfterN,
          selected: value == RecurrenceEnd.afterOccurrences,
          onTap: () => onChanged(RecurrenceEnd.afterOccurrences),
        ),
        ReminderKindChip(
          label: context.l10n.remindersEndUntil,
          selected: value == RecurrenceEnd.onDate,
          onTap: () => onChanged(RecurrenceEnd.onDate),
        ),
      ],
    );
  }
}

class _UnitToggle extends StatelessWidget {
  const _UnitToggle({required this.value, required this.onChanged});

  final IntervalUnit value;
  final ValueChanged<IntervalUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<IntervalUnit>(
      segments: [
        ButtonSegment(value: IntervalUnit.days, label: Text(context.l10n.remindersUnitDays)),
        ButtonSegment(value: IntervalUnit.months, label: Text(context.l10n.remindersUnitMonths)),
      ],
      selected: {value},
      showSelectedIcon: false,
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

/// Course length in days: typed directly (long courses) or nudged with
/// −/+. Part of the reminder [Form], so an empty or out-of-range number
/// blocks "Salva" with a message under the field.
class _DurationStepper extends StatefulWidget {
  const _DurationStepper({required this.days, required this.onChanged});

  static const minDays = 1;
  static const maxDays = 365;

  final int days;
  final ValueChanged<int> onChanged;

  @override
  State<_DurationStepper> createState() => _DurationStepperState();
}

class _DurationStepperState extends State<_DurationStepper> {
  late final _controller = TextEditingController(text: '${widget.days}');

  @override
  void didUpdateWidget(_DurationStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // −/+ changed the value: show it, unless the field already says so
    // (typing "1" on the way to "12" must not be rewritten).
    if (int.tryParse(_controller.text) != widget.days) {
      _controller.text = '${widget.days}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          tooltip: context.l10n.remindersOneDayLess,
          onPressed:
              days > _DurationStepper.minDays ? () => widget.onChanged(days - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.secondaryStrong,
        ),
        Expanded(
          child: TextFormField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.text, fontWeight: FontWeight.w700),
            onChanged: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null &&
                  parsed >= _DurationStepper.minDays &&
                  parsed <= _DurationStepper.maxDays) {
                widget.onChanged(parsed);
              }
            },
            validator: (value) {
              final parsed = int.tryParse(value ?? '');
              if (parsed == null ||
                  parsed < _DurationStepper.minDays ||
                  parsed > _DurationStepper.maxDays) {
                return context.l10n.remindersDurationRange(
                  _DurationStepper.minDays,
                  _DurationStepper.maxDays,
                );
              }
              return null;
            },
            decoration: InputDecoration(
              suffixText: context.l10n.remindersDurationUnit(days),
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.remindersOneDayMore,
          onPressed:
              days < _DurationStepper.maxDays ? () => widget.onChanged(days + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.secondaryStrong,
        ),
      ],
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    super.key,
    required this.controller,
    this.hintText,
    this.validator,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.text),
      decoration: InputDecoration(
        hintText: hintText,
        errorMaxLines: 3,
      ),
    );
  }
}
