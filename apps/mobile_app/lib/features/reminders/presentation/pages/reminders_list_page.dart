import 'dart:async';
import 'dart:math' as math;
import '../../domain/clock_time.dart';
import '../../domain/reminder_category.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

import 'package:flutter/material.dart';

import '../../../../../design_system/responsive.dart';
import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/date_formats.dart';
import '../../../../../shared/date/calendar_days.dart';
import '../../../../../l10n/l10n.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder_calendar.dart';
import '../../domain/reminder_completion.dart';
import '../../domain/reminder_presentation.dart';
import '../widgets/reminder_completion_sheet.dart';
import '../../../../shared/widgets/min_tap_target.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../widgets/reminder_page_parts.dart';
import 'reminder_create_edit_pages.dart';
import 'reminder_detail_page.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/pet_loader.dart';

enum _ViewMode { list, calendar }

/// Collapses spot+recurring into one "Eventi" filter, alongside Cicli —
/// simpler than the underlying 3-way [EventKind] split, which read as too
/// granular for a filter strip.
enum _KindFilterOption {
  all,
  events,
  courses;

  bool matches(EventKind kind) => switch (this) {
        _KindFilterOption.all => true,
        _KindFilterOption.events =>
          kind == EventKind.spot || kind == EventKind.recurring,
        _KindFilterOption.courses => kind == EventKind.course,
      };
}

class RemindersListPage extends StatefulWidget {
  const RemindersListPage({super.key, this.initialCalendar = false, this.repository, this.clock = DateTime.now});

  /// The Home calendar opens the weekly view, while existing list entries
  /// still default to the full reminder list.
  final bool initialCalendar;
  final RemindersRepository? repository;
  final DateTime Function() clock;

  @override
  State<RemindersListPage> createState() => _RemindersListPageState();
}

class _RemindersListPageState extends State<RemindersListPage> {
  late final RemindersRepository _repository = widget.repository ?? RemindersRepository();

  _KindFilterOption _kindFilter = _KindFilterOption.all;
  /// The id of the pet the list is filtered on (two pets may share a name).
  String? _petFilter;
  late _ViewMode _viewMode = widget.initialCalendar ? _ViewMode.calendar : _ViewMode.list;

  Future<void> _reload() async {
    // The list already rebuilds on its own via RemindersRepository.changes
    // (see the ValueListenableBuilder in build()) — this just forces one
    // more rebuild for the "Riprova" retry button, which also re-attempts
    // ensureHydrated() since a failed hydration leaves _hydratedOwnerId
    // unset.
    setState(() {});
    await _repository.loadReminders();
  }

  void _openCreate() {
    unawaited(() async {
      await PetDemoStore.instance.ensureHydrated();
      if (!mounted) return;
      await openReminderCreate(
        context,
        pets: PetDemoStore.instance.list(),
      );
      if (mounted) await _reload();
    }());
  }

  void _openDetail(ReminderEntry reminder) {
    unawaited(
      Navigator.of(context)
          .push(
        MaterialPageRoute<void>(
            builder: (_) => ReminderDetailPage(reminder: reminder, clock: widget.clock)),
      )
          .then((_) {
        if (mounted) {
          _reload();
        }
      }),
    );
  }

  /// Asks "Fatto? Registralo nello storico" and does what the owner answers.
  Future<void> _markDone(ReminderEntry reminder) async {
    await askToCompleteReminder(context, reminder, now: widget.clock);
    if (!mounted) return;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return ReminderPageShell(
          title: _viewMode == _ViewMode.calendar ? context.l10n.remindersViewCalendar : context.l10n.remindersTitle,
          subtitle: _viewMode == _ViewMode.calendar ? '' : context.l10n.remindersSubtitle,
          actions: [
            OutlineIconButton(
              key: const ValueKey('reminders-header-create'),
              tonal: true,
              tooltip: context.l10n.remindersCreateTitle,
              onPressed: _openCreate,
              icon: Icons.add_rounded,
            ),
          ],
          showNotificationsBanner: true,
          child: ValueListenableBuilder<int>(
            valueListenable: RemindersRepository.changes,
            builder: (context, _, __) => FutureBuilder<List<ReminderEntry>>(
              future: _repository.loadActiveReminders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: Center(
                      child: PetLoader(label: context.l10n.remindersLoadingTitle),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return EmptyState.icon(
                    icon: Icons.wifi_off_outlined,
                    title: context.l10n.remindersSyncErrorTitle,
                    text: context.l10n.remindersSyncErrorBody,
                    padding: EdgeInsets.zero,
                    action: FilledButton(
                      onPressed: () => unawaited(_reload()),
                      child: Text(context.l10n.commonRetry),
                    ),
                  );
                }

                final all = openReminders(snapshot.data ?? const <ReminderEntry>[]);

                if (all.isEmpty) {
                  return EmptyState.icon(
                    icon: Icons.event_note_outlined,
                    title: context.l10n.remindersEmptyLabel,
                    text: context.l10n.remindersEmptyBody,
                    padding: EdgeInsets.zero,
                    // No button here: the "+" in the header is the one way to add.
                  );
                }

                final pets = PetDemoStore.instance.list();
                PetProfile? filterPet;
                for (final pet in pets) {
                  if (pet.id == _petFilter) filterPet = pet;
                }
                final filtered = all
                    .where((r) =>
                        _kindFilter.matches(r.kind) &&
                        (filterPet == null || reminderIsOfPet(r, filterPet)))
                    .toList()
                  ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ViewModeToggle(
                      value: _viewMode,
                      onChanged: (mode) => setState(() => _viewMode = mode),
                    ),
                    SizedBox(height: _viewMode == _ViewMode.calendar ? AppSpacing.xs : AppSpacing.sm),
                    if (_viewMode == _ViewMode.calendar)
                      _CalendarFilters(
                        selectedKind: _kindFilter,
                        pets: pets,
                        selectedPet: filterPet,
                        onKind: (kind) => setState(() => _kindFilter = kind),
                        onPet: (id) => setState(() => _petFilter = id),
                      )
                    else ...[
                    _KindFilterBar(
                      selected: _kindFilter,
                      onSelect: (kind) => setState(() => _kindFilter = kind),
                    ),
                    if (pets.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _PetFilterBar(
                        pets: pets,
                        selected: filterPet?.id,
                        onSelect: (petId) => setState(() => _petFilter = petId),
                      ),
                    ],
                    ],
                    SizedBox(height: _viewMode == _ViewMode.calendar ? AppSpacing.xs : AppSpacing.sm),
                    if (_viewMode == _ViewMode.calendar) ...[
                      _MonthCalendarView(
                        reminders: filtered,
                        onOpenReminder: _openDetail,
                        onMarkDone: _markDone,
                        initialWeekly: widget.initialCalendar,
                        clock: widget.clock,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(width: double.infinity, child: FilledButton.icon(
                        key: const ValueKey('reminder-calendar-create'),
                        onPressed: _openCreate,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(context.l10n.remindersCreateTitle),
                      )),
                    ]
                    else if (filtered.isEmpty)
                      EmptyState.icon(
                        icon: Icons.filter_alt_off_outlined,
                        text: context.l10n.remindersNoMatchForFilters,
                        padding: EdgeInsets.zero,
                      )
                    else
                      ...filtered.asMap().entries.expand(
                        (entry) {
                          final index = entry.key;
                          final reminder = entry.value;
                          return <Widget>[
                            _ReminderTile(
                              reminder: reminder,
                              clock: widget.clock,
                              onTap: () => _openDetail(reminder),
                              onMarkDone: () => _markDone(reminder),
                            ),
                            if (index != filtered.length - 1)
                              const SizedBox(height: AppSpacing.sm),
                          ];
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        );
  }
}

/// Calendar filters share one compact, wrapping row. The full list keeps
/// its existing chips; both views use the same selected values and predicate.
class _CalendarFilters extends StatelessWidget {
  const _CalendarFilters({
    required this.selectedKind,
    required this.pets,
    required this.selectedPet,
    required this.onKind,
    required this.onPet,
  });

  final _KindFilterOption selectedKind;
  final List<PetProfile> pets;
  final PetProfile? selectedPet;
  final ValueChanged<_KindFilterOption> onKind;
  final ValueChanged<String?> onPet;

  String _kindLabel(BuildContext context, _KindFilterOption kind) => switch (kind) {
        _KindFilterOption.all => context.l10n.remindersFilterAll,
        _KindFilterOption.events => context.l10n.remindersFilterEvents,
        _KindFilterOption.courses => context.l10n.remindersFilterCourses,
      };

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          PopupMenuButton<_KindFilterOption>(
            key: const ValueKey('calendar-kind-filter'),
            tooltip: context.l10n.remindersFormKind,
            initialValue: selectedKind,
            onSelected: onKind,
            itemBuilder: (context) => [
              for (final kind in _KindFilterOption.values)
                PopupMenuItem(value: kind, child: Text(_kindLabel(context, kind))),
            ],
            child: _CalendarFilterLabel(
              label: '${context.l10n.remindersFormKind}: ${_kindLabel(context, selectedKind)}',
            ),
          ),
          if (pets.isNotEmpty)
            PopupMenuButton<String>(
              key: const ValueKey('calendar-pet-filter'),
              tooltip: context.l10n.remindersSummaryPet,
              initialValue: selectedPet?.id ?? '',
              onSelected: (id) => onPet(id.isEmpty ? null : id),
              itemBuilder: (context) => [
                PopupMenuItem(value: '', child: Text(context.l10n.remindersFilterAll)),
                for (final pet in pets)
                  PopupMenuItem(value: pet.id, child: Text(pet.name)),
              ],
              child: _CalendarFilterLabel(
                label: '${context.l10n.remindersSummaryPet}: ${selectedPet?.name ?? context.l10n.remindersFilterAll}',
              ),
            ),
        ],
      );
}

class _CalendarFilterLabel extends StatelessWidget {
  const _CalendarFilterLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderStrong),
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700))),
          Icon(Icons.arrow_drop_down, color: AppColors.primary),
        ]),
      );
}

class _KindFilterBar extends StatelessWidget {
  const _KindFilterBar({required this.selected, required this.onSelect});

  final _KindFilterOption selected;
  final ValueChanged<_KindFilterOption> onSelect;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        ReminderKindChip(
          label: context.l10n.remindersFilterAll,
          selected: selected == _KindFilterOption.all,
          onTap: () => onSelect(_KindFilterOption.all),
        ),
        const SizedBox(width: AppSpacing.sm),
        ReminderKindChip(
          label: context.l10n.remindersFilterEvents,
          icon: Icons.event_outlined,
          selected: selected == _KindFilterOption.events,
          onTap: () => onSelect(_KindFilterOption.events),
        ),
        const SizedBox(width: AppSpacing.sm),
        ReminderKindChip(
          label: context.l10n.remindersFilterCourses,
          icon: Icons.medication_outlined,
          selected: selected == _KindFilterOption.courses,
          onTap: () => onSelect(_KindFilterOption.courses),
        ),
      ],
    );
  }
}

class _PetFilterBar extends StatelessWidget {
  const _PetFilterBar(
      {required this.pets, required this.selected, required this.onSelect});

  final List<PetProfile> pets;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return PillRow(
      children: [
        ReminderKindChip(
            label: context.l10n.remindersFilterAll,
            selected: selected == null,
            onTap: () => onSelect(null)),
        for (final pet in pets) ...[
          const SizedBox(width: AppSpacing.sm),
          _PetChip(
              pet: pet,
              selected: selected == pet.id,
              onTap: () => onSelect(pet.id)),
        ],
      ],
    );
  }
}

class _PetChip extends StatelessWidget {
  const _PetChip(
      {required this.pet, required this.selected, required this.onTap});

  final PetProfile pet;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MinTapTarget(
      onTap: onTap,
      child: Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PetInitialMark(pet: pet),
              const SizedBox(width: 6),
              Text(
                pet.name,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({required this.value, required this.onChanged});

  final _ViewMode value;
  final ValueChanged<_ViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<_ViewMode>(
      segments: [
        ButtonSegment(
          value: _ViewMode.list,
          icon: const Icon(Icons.view_list_rounded, size: 16),
          label: Text(context.l10n.remindersViewList),
        ),
        ButtonSegment(
          value: _ViewMode.calendar,
          icon: const Icon(Icons.calendar_month_rounded, size: 16),
          label: Text(context.l10n.remindersViewCalendar),
        ),
      ],
      selected: {value},
      showSelectedIcon: false,
      onSelectionChanged: (selection) => onChanged(selection.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        textStyle: WidgetStatePropertyAll(
            AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// Classic monthly calendar, reached from "Vedi tutti": bigger and more
/// detailed than the Home week-strip, with a day's reminders listed below
/// the grid — tapping one reuses the same detail page (edit/delete/mark
/// done) as the list view.
class _MonthCalendarView extends StatefulWidget {
  const _MonthCalendarView({
    required this.reminders,
    required this.onOpenReminder,
    required this.onMarkDone,
    required this.clock,
    this.initialWeekly = false,
  });

  final DateTime Function() clock;
  final bool initialWeekly;
  final List<ReminderEntry> reminders;
  final ValueChanged<ReminderEntry> onOpenReminder;
  final ValueChanged<ReminderEntry> onMarkDone;

  @override
  State<_MonthCalendarView> createState() => _MonthCalendarViewState();
}

class _MonthCalendarViewState extends State<_MonthCalendarView> {
  late DateTime _visibleMonth =
      DateTime(widget.clock().year, widget.clock().month);
  late DateTime? _selectedDay = widget.clock();
  late bool _weekly = widget.initialWeekly;
  late DateTime _weekAnchor = widget.clock();

  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// "Gennaio" … "Dicembre" in the app language.
  static List<String> _monthNames() => appLongMonths().map(_capitalized).toList();

  /// "Lunedì" … "Domenica" in the app language (Monday first).
  static List<String> _weekdayNames() => appLongWeekdaysMondayFirst().map(_capitalized).toList();

  /// One-letter weekday headers, Monday first ("L", "M", "M", "G", "V", "S", "D").
  static List<String> _mondayFirstLabels() =>
      _weekdayNames().map((name) => name.substring(0, 1)).toList();

  static List<String> _sundayFirstLabels() {
    final labels = _mondayFirstLabels();
    return [labels.last, ...labels.sublist(0, 6)];
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  void _changeWeek(int delta) {
    setState(() {
      _weekAnchor = addCalendarDays(_weekAnchor, delta * 7);
      _selectedDay = _weekAnchor;
      _visibleMonth = DateTime(_weekAnchor.year, _weekAnchor.month);
    });
  }

  void _selectDay(DateTime day) {
    setState(() {
      _selectedDay =
          _selectedDay != null && isSameDay(_selectedDay!, day) ? null : day;
      if (_weekly) _weekAnchor = day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekStartDay = LayoutSettingsStore.instance.settings.weekStartDay;
    final pets = PetDemoStore.instance.list();
    final labels = weekStartDay == WeekStartDay.monday
        ? _mondayFirstLabels()
        : _sundayFirstLabels();

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final firstOffset = weekStartDay == WeekStartDay.monday
        ? firstOfMonth.weekday - 1
        : firstOfMonth.weekday % 7;
    final anchorOffset = weekStartDay == WeekStartDay.monday
        ? _weekAnchor.weekday - 1
        : _weekAnchor.weekday % 7;
    final gridStart = _weekly
        ? addCalendarDays(_weekAnchor, -anchorOffset)
        : addCalendarDays(firstOfMonth, -firstOffset);
    final daysInMonth =
        DateUtils.getDaysInMonth(_visibleMonth.year, _visibleMonth.month);
    final totalWeeks = _weekly ? 1 : ((firstOffset + daysInMonth) / 7).ceil();

    final today = widget.clock();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final selectedDay = _selectedDay;

    final selectedReminders = selectedDay == null
        ? const <ReminderEntry>[]
        : (widget.reminders
            .where((r) => reminderActiveOnDay(r, selectedDay))
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt)));

    final upcoming = <(DateTime, ReminderEntry)>[];
    if (_weekly && selectedDay != null) {
      final seen = <String>{};
      for (var offset = 1; offset <= 7; offset++) {
        final day = addCalendarDays(selectedDay, offset);
        final active = widget.reminders.where((r) => reminderActiveOnDay(r, day)).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
        for (final reminder in active) {
          if (seen.add(reminder.id)) upcoming.add((day, reminder));
        }
      }
    }

    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(context.l10n.remindersCalendarWeek),
                selected: _weekly,
                onSelected: (selected) {
                  if (!selected) return;
                  setState(() {
                    _weekly = true;
                    _weekAnchor = _selectedDay ?? widget.clock();
                    _selectedDay ??= _weekAnchor;
                  });
                },
              ),
              ChoiceChip(
                label: Text(context.l10n.remindersCalendarMonth),
                selected: !_weekly,
                onSelected: (selected) {
                  if (!selected) return;
                  setState(() {
                    _weekly = false;
                    _visibleMonth = DateTime(_weekAnchor.year, _weekAnchor.month);
                  });
                },
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: _weekly ? context.l10n.remindersPreviousWeek : context.l10n.remindersPreviousMonth,
                onPressed: () { if (_weekly) { _changeWeek(-1); } else { _changeMonth(-1); } },
                icon: const Icon(Icons.chevron_left_rounded),
                color: AppColors.secondaryStrong,
              ),
              Expanded(
                child: Text(
                  '${_monthNames()[(_weekly ? _weekAnchor : _visibleMonth).month - 1]} ${(_weekly ? _weekAnchor : _visibleMonth).year}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title.copyWith(fontSize: 18),
                ),
              ),
              IconButton(
                tooltip: _weekly ? context.l10n.remindersNextWeek : context.l10n.remindersNextMonth,
                onPressed: () { if (_weekly) { _changeWeek(1); } else { _changeMonth(1); } },
                icon: const Icon(Icons.chevron_right_rounded),
                color: AppColors.secondaryStrong,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(builder: (context, constraints) {
            // Seven real day targets at least 48 px wide remain reachable
            // by horizontal scroll on narrow layouts rather than shrinking.
            return SingleChildScrollView(scrollDirection: Axis.horizontal,
              child: SizedBox(width: math.max(constraints.maxWidth, 348.0),
                child: Column(children: [
Row(
            children: [
              for (final label in labels)
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.mutedText),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var week = 0; week < totalWeeks; week++) ...[
            if (week != 0) const SizedBox(height: 2),
            Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  Builder(
                    builder: (context) {
                      final day = addCalendarDays(gridStart, week * 7 + i);
                      return Expanded(
                        child: _MonthDayCell(
                          key: ValueKey('reminder-calendar-day-${day.year}-${day.month}-${day.day}'),
                          day: day,
                          inMonth: _weekly || day.month == _visibleMonth.month,
                          isToday: isSameDay(day, startOfToday),
                          isSelected: selectedDay != null &&
                              isSameDay(day, selectedDay),
                          markers: activityMarkersForDay(widget.reminders, pets, day),
                          onTap: () => _selectDay(day),
                        ),
                      );
                    },
                  ),
                  if (i != 6) const SizedBox(width: 2),
                ],
              ],
            ),
          ],
                ]),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.sm),
          if (selectedDay != null) ...[
            Text(
              _selectedDayLabel(selectedDay),
              style: _weekly ? AppTextStyles.title : AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (selectedReminders.isEmpty)
              Text(context.l10n.remindersNothingThisDay, style: AppTextStyles.bodySmall)
            else
              ...selectedReminders.asMap().entries.expand((entry) {
                final index = entry.key;
                final reminder = entry.value;
                return <Widget>[
                  _ReminderTile(
                    reminder: reminder,
                    clock: widget.clock,
                    compact: true,
                    onTap: () => widget.onOpenReminder(reminder),
                    onMarkDone: () => widget.onMarkDone(reminder),
                  ),
                  if (index != selectedReminders.length - 1)
                    const SizedBox(height: AppSpacing.xs),
                ];
              }),
          ],
          if (_weekly && upcoming.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(context.l10n.remindersUpcomingDays, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.xs),
            for (final (day, reminder) in upcoming)
              _ReminderTile(
                reminder: reminder,
                clock: widget.clock,
                compact: true,
                dateLabel: [formatAppWeekdayDayMonth(day), if (reminder.dueAt.hour != 0 || reminder.dueAt.minute != 0) formatClockTime(reminder.dueAt.hour, reminder.dueAt.minute)].join(' · '),
                onTap: () => widget.onOpenReminder(reminder),
              ),
          ],
        ],
      );
    return _weekly ? content : AppCard(child: content);
  }

  String _selectedDayLabel(DateTime day) {
    if (isSameDay(day, widget.clock()) && !_weekly) return context.l10n.remindersTodayCapitalized;
    return '${_weekdayNames()[day.weekday - 1]} ${day.day} ${_monthNames()[day.month - 1]}';
  }
}

class _MonthDayCell extends StatelessWidget {
  const _MonthDayCell({
    super.key,
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.markers,
    required this.onTap,
  });

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final List<DayMarker> markers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = isSelected
        ? AppColors.primary
        : (isToday ? AppColors.secondarySoft : Colors.transparent);
    final foreground = isSelected
        ? AppColors.onPrimary
        : (inMonth
            ? AppColors.text
            : AppColors.mutedText.withValues(alpha: 0.5));
    return Semantics(
      button: true,
      selected: isSelected,
      label: markers.isEmpty
          ? formatAppWeekdayDayMonth(day)
          : '${formatAppWeekdayDayMonth(day)}, ${context.l10n.remindersDayActivities(markers.length)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadii.medium),
              border: isToday && !isSelected
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.4))
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.day}',
                    maxLines: 1,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: DayMark.sizeOf(context),
                  child: markers.isEmpty ? null : DayMark(markers: markers),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.reminder,
    required this.onTap,
    this.compact = false,
    this.onMarkDone,
    this.dateLabel,
    this.clock = DateTime.now,
  });

  final DateTime Function() clock;
  final ReminderEntry reminder;
  final VoidCallback onTap;
  final bool compact;
  final VoidCallback? onMarkDone;
  final String? dateLabel;

  @override
  Widget build(BuildContext context) {
    final presentation = ReminderPresentation.of(reminder, now: clock());
    final palette = DashboardPrimitivePalette.colorsFor(presentation.tone);
    final iconSize = (compact ? 40.0 : 52.0) * appScaleOf(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: Container(
      padding: EdgeInsets.symmetric(vertical: compact ? AppSpacing.xs : AppSpacing.md, horizontal: 4),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          if (compact) ExcludeSemantics(child: CanvasArtwork(switch(reminder.effectiveCategory) {
            ReminderCategory.grooming => CanvasArt.brush,
            // Same decorative category artwork as the actual detail hero.
            // Do not guess a subtype from a translated/user-entered title.
            ReminderCategory.other => CanvasArt.ball,
            _ => CanvasArt.med,
          }, key: ValueKey('calendar-reminder-art-${reminder.id}'), size: iconSize)) else Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(presentation.icon,
                color: palette.foreground, size: compact ? 18 : 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  maxLines: compact ? null : 2,
                  overflow: compact ? TextOverflow.visible : TextOverflow.ellipsis,
                  style: compact ? AppTextStyles.body.copyWith(fontWeight: FontWeight.w700) : AppTextStyles.title.copyWith(fontSize: 17),
                ),
                if (!compact && (reminder.petName.isNotEmpty || presentation.listKindLabel != null)) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    [
                      if (reminder.petName.isNotEmpty) reminder.petName,
                      if (!compact && presentation.listKindLabel != null) presentation.listKindLabel!,
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                if (compact)
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: dateLabel ?? presentation.dateLabel,
                        style: TextStyle(color: dateLabel == null ? palette.foreground : AppColors.text),
                      ),
                      if (reminder.petName.isNotEmpty)
                        TextSpan(text: ' · ${reminder.petName}', style: TextStyle(color: AppColors.mutedText)),
                    ]),
                    style: AppTextStyles.bodySmall,
                  )
                else DashboardBadge(
                    label: dateLabel ?? presentation.dateLabel,
                    tone: dateLabel == null ? presentation.tone : DashboardTone.neutral,
                    compact: true),
              ],
            ),
          ),
          if (onMarkDone != null)
            IconButton(
              tooltip: context.l10n.remindersDoneTooltip,
              onPressed: onMarkDone,
              icon: const Icon(Icons.check_circle_outline, size: 22),
              style: IconButton.styleFrom(backgroundColor: AppColors.secondarySoft, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              color: AppColors.successStrong,
            ) else if (compact) Icon(Icons.chevron_right_rounded, color: AppColors.primary),
        ],
      ),
    )));
  }
}
