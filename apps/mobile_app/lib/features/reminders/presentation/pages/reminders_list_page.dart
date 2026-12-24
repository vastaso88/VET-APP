import 'dart:async';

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
import '../../../../shared/widgets/pill_row.dart';
import '../widgets/pet_filter_bar.dart';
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
  /// [initialDay]: opens the monthly calendar on that day (a tap on a day of
  /// Home's calendar), instead of the list. [initialPetId]: filtered on that
  /// animal, as Home's calendar was.
  const RemindersListPage({super.key, this.initialDay, this.initialPetId});

  final DateTime? initialDay;
  final String? initialPetId;

  @override
  State<RemindersListPage> createState() => _RemindersListPageState();
}

class _RemindersListPageState extends State<RemindersListPage> {
  final RemindersRepository _repository = RemindersRepository();

  _KindFilterOption _kindFilter = _KindFilterOption.all;
  /// The id of the pet the list is filtered on (two pets may share a name).
  late String? _petFilter = widget.initialPetId;
  late _ViewMode _viewMode = widget.initialDay == null ? _ViewMode.list : _ViewMode.calendar;

  /// What the monthly calendar shows, kept here so that changing a filter (which
  /// rebuilds the calendar) leaves the month and the chosen day where they are.
  late DateTime _visibleMonth = DateTime(
      (widget.initialDay ?? DateTime.now()).year, (widget.initialDay ?? DateTime.now()).month);
  late DateTime? _selectedDay = dayOnly(widget.initialDay ?? DateTime.now());

  /// Set when a day was just chosen (here or on Home): its activities, under the
  /// grid, are brought into view once.
  late bool _revealDay = widget.initialDay != null;

  int? _remindersTick;
  Future<List<ReminderEntry>>? _remindersFuture;

  /// One read per change of the reminders: choosing a day or a filter does not
  /// read again (the page went back to its loader, and to the top, each time).
  Future<List<ReminderEntry>> _remindersFor(int tick) {
    final current = _remindersFuture;
    if (current != null && _remindersTick == tick) return current;
    _remindersTick = tick;
    return _remindersFuture = _repository.loadActiveReminders();
  }

  Future<void> _reload() async {
    // The list already rebuilds on its own via RemindersRepository.changes
    // (see the ValueListenableBuilder in build()) — this just forces one
    // more read for the "Riprova" retry button, which also re-attempts
    // ensureHydrated() since a failed hydration leaves _hydratedOwnerId
    // unset.
    setState(() {
      _remindersFuture = null;
    });
    await _repository.loadReminders();
  }

  void _openCreate({DateTime? day}) {
    unawaited(() async {
      await PetDemoStore.instance.ensureHydrated();
      if (!mounted) return;
      final pets = PetDemoStore.instance.list();
      final pet = filteredPet(pets, _petFilter);
      await openReminderCreate(
        context,
        // Filtered on an animal: the new reminder is for that one.
        pets: pet == null ? pets : [pet],
        // In the calendar with a day chosen, the new reminder is for that day.
        initialDay: day ?? (_viewMode == _ViewMode.calendar ? _selectedDay : null),
      );
      if (mounted) await _reload();
    }());
  }

  void _openDetail(ReminderEntry reminder) {
    unawaited(
      Navigator.of(context)
          .push(
        MaterialPageRoute<void>(
            builder: (_) => ReminderDetailPage(reminder: reminder)),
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
    await askToCompleteReminder(context, reminder);
    if (!mounted) return;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return ReminderPageShell(
          title: context.l10n.remindersTitle,
          subtitle: context.l10n.remindersSubtitle,
          actions: [
            IconButton(
              tooltip: context.l10n.remindersCreateTitle,
              onPressed: _openCreate,
              icon: const Icon(Icons.add_rounded),
              color: AppColors.onPrimary,
              style: IconButton.styleFrom(backgroundColor: AppColors.primary),
            ),
          ],
          showNotificationsBanner: true,
          child: ValueListenableBuilder<int>(
            valueListenable: RemindersRepository.changes,
            builder: (context, tick, _) => FutureBuilder<List<ReminderEntry>>(
              future: _remindersFor(tick),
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
                final filterPet = filteredPet(pets, _petFilter);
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
                    const SizedBox(height: AppSpacing.lg),
                    _KindFilterBar(
                      selected: _kindFilter,
                      onSelect: (kind) => setState(() => _kindFilter = kind),
                    ),
                    if (showsPetFilter(pets)) ...[
                      const SizedBox(height: AppSpacing.sm),
                      PetFilterBar(
                        pets: pets,
                        selected: filterPet?.id,
                        onSelect: (petId) => setState(() => _petFilter = petId),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    if (_viewMode == _ViewMode.calendar)
                      _MonthCalendarView(
                        reminders: filtered,
                        pets: filterPet == null ? pets : [filterPet],
                        revealDay: _revealDay,
                        onDayRevealed: () => _revealDay = false,
                        visibleMonth: _visibleMonth,
                        selectedDay: _selectedDay,
                        onMonthChanged: (month) => setState(() => _visibleMonth = month),
                        onDaySelected: (day) => setState(() {
                          _selectedDay = day;
                          _revealDay = day != null;
                        }),
                        onAdd: (day) => _openCreate(day: day),
                        onOpenReminder: _openDetail,
                        onMarkDone: _markDone,
                      )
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
    required this.pets,
    required this.revealDay,
    required this.onDayRevealed,
    required this.onAdd,
    required this.visibleMonth,
    required this.selectedDay,
    required this.onMonthChanged,
    required this.onDaySelected,
    required this.onOpenReminder,
    required this.onMarkDone,
  });

  final List<ReminderEntry> reminders;

  /// The animals shown: all of them, or the one the page is filtered on.
  final List<PetProfile> pets;

  /// The chosen day's activities are to be brought into view (then
  /// [onDayRevealed]).
  final bool revealDay;
  final VoidCallback onDayRevealed;

  /// A new reminder on that day.
  final ValueChanged<DateTime> onAdd;
  final DateTime visibleMonth;
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime?> onDaySelected;
  final ValueChanged<ReminderEntry> onOpenReminder;
  final ValueChanged<ReminderEntry> onMarkDone;

  @override
  State<_MonthCalendarView> createState() => _MonthCalendarViewState();
}

class _MonthCalendarViewState extends State<_MonthCalendarView> {
  DateTime get _visibleMonth => widget.visibleMonth;
  DateTime? get _selectedDay => widget.selectedDay;

  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// "Gennaio" … "Dicembre" in the app language.
  static List<String> _monthNames() => appLongMonths().map(_capitalized).toList();

  /// One-letter weekday headers, Monday first ("L", "M", "M", "G", "V", "S", "D").
  static List<String> _mondayFirstLabels() => appWeekdayHeaderLabels();

  static List<String> _sundayFirstLabels() {
    final labels = _mondayFirstLabels();
    return [labels.last, ...labels.sublist(0, 6)];
  }

  void _changeMonth(int delta) {
    widget.onMonthChanged(DateTime(_visibleMonth.year, _visibleMonth.month + delta));
  }

  /// Back to today: its month, and today chosen.
  void _goToToday() {
    final now = DateTime.now();
    widget.onMonthChanged(DateTime(now.year, now.month));
    widget.onDaySelected(DateTime(now.year, now.month, now.day));
  }

  final _dayKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelectedDay();
  }

  @override
  void didUpdateWidget(_MonthCalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _revealSelectedDay();
  }

  /// Scrolls just enough for the chosen day's activities to be seen.
  void _revealSelectedDay() {
    if (!widget.revealDay) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final section = _dayKey.currentContext;
      if (!mounted || section == null) return;
      widget.onDayRevealed();
      // A day with more than the screen holds is shown from its first line.
      final tall = section.size!.height > MediaQuery.sizeOf(context).height / 2;
      unawaited(Scrollable.ensureVisible(
        section,
        duration: const Duration(milliseconds: 250),
        alignmentPolicy: tall
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ));
    });
  }

  bool _isEmpty(DateTime day) =>
      !widget.reminders.any((reminder) => reminderActiveOnDay(reminder, day)) &&
      petsWithBirthdayOn(widget.pets, day).isEmpty;

  /// A new reminder cannot start on a day already gone.
  static bool _canAddOn(DateTime day) => !day.isBefore(dayOnly(DateTime.now()));

  /// A day with activities shows them (a second tap closes them); an empty one
  /// opens the new reminder on that day.
  void _tapDay(DateTime day) {
    final selected = _selectedDay != null && isSameDay(_selectedDay!, day);
    if (_isEmpty(day) && _canAddOn(day)) {
      if (!selected) widget.onDaySelected(day);
      widget.onAdd(day);
      return;
    }
    widget.onDaySelected(selected ? null : day);
  }

  @override
  Widget build(BuildContext context) {
    final weekStartDay = LayoutSettingsStore.instance.settings.weekStartDay;
    final pets = widget.pets;
    final labels = weekStartDay == WeekStartDay.monday
        ? _mondayFirstLabels()
        : _sundayFirstLabels();

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final firstOffset = weekStartDay == WeekStartDay.monday
        ? firstOfMonth.weekday - 1
        : firstOfMonth.weekday % 7;
    final gridStart = addCalendarDays(firstOfMonth, -firstOffset);
    final daysInMonth =
        DateUtils.getDaysInMonth(_visibleMonth.year, _visibleMonth.month);
    final totalWeeks = ((firstOffset + daysInMonth) / 7).ceil();

    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final selectedDay = _selectedDay;

    final selectedReminders = selectedDay == null
        ? const <ReminderEntry>[]
        : (widget.reminders
            .where((r) => reminderActiveOnDay(r, selectedDay))
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt)));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.l10n.remindersPreviousMonth,
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                color: AppColors.secondaryStrong,
              ),
              Expanded(
                child: Text(
                  '${_monthNames()[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title.copyWith(fontSize: 18),
                ),
              ),
              TextButton(
                key: const ValueKey('reminders-month-today'),
                onPressed: _goToToday,
                child: Text(context.l10n.remindersTodayCapitalized),
              ),
              IconButton(
                tooltip: context.l10n.remindersNextMonth,
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
                color: AppColors.secondaryStrong,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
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
                          day: day,
                          inMonth: day.month == _visibleMonth.month,
                          isToday: isSameDay(day, startOfToday),
                          isSelected: selectedDay != null &&
                              isSameDay(day, selectedDay),
                          markers: activityMarkersForDay(widget.reminders, pets, day),
                          band: courseBandColorOnDay(widget.reminders, pets, day),
                          onTap: () => _tapDay(day),
                        ),
                      );
                    },
                  ),
                  if (i != 6) const SizedBox(width: 2),
                ],
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (selectedDay != null)
            Column(
              key: _dayKey,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedDayLabel(selectedDay),
                  key: const ValueKey('reminders-day'),
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final pet in petsWithBirthdayOn(pets, selectedDay)) ...[
                  _BirthdayTile(pet: pet),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (selectedReminders.isEmpty && petsWithBirthdayOn(pets, selectedDay).isEmpty)
                  Text(context.l10n.remindersNothingThisDay, style: AppTextStyles.bodySmall)
                else
                  ...selectedReminders.asMap().entries.expand((entry) {
                    final index = entry.key;
                    final reminder = entry.value;
                    return <Widget>[
                      _ReminderTile(
                        reminder: reminder,
                        compact: true,
                        day: selectedDay,
                        onTap: () => widget.onOpenReminder(reminder),
                        onMarkDone: () => widget.onMarkDone(reminder),
                      ),
                      if (index != selectedReminders.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ];
                  }),
                if (_canAddOn(selectedDay)) ...[
                  const SizedBox(height: AppSpacing.xs),
                  TextButton.icon(
                    key: const ValueKey('reminders-day-add'),
                    onPressed: () => widget.onAdd(selectedDay),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(context.l10n.commonAdd),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  String _selectedDayLabel(DateTime day) {
    if (isSameDay(day, DateTime.now())) return context.l10n.remindersTodayCapitalized;
    return formatAppWeekdayDayMonth(day);
  }
}

class _MonthDayCell extends StatelessWidget {
  const _MonthDayCell({
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.markers,
    required this.band,
    required this.onTap,
  });

  final Color? band;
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
          ? '${day.day}'
          : '${day.day}, ${context.l10n.remindersDayActivities(markers.length)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Container(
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
                const SizedBox(height: 2),
                DayBand(color: band),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An animal's birthday in the day list: nothing to confirm, so no «Fatto».
class _BirthdayTile extends StatelessWidget {
  const _BirthdayTile({required this.pet});

  final PetProfile pet;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      width: double.infinity,
      child: Row(
        children: [
          Icon(Icons.cake_outlined, color: AppColors.secondaryStrong, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              context.l10n.notificationsBirthdayTitle(pet.name),
              style: AppTextStyles.title.copyWith(fontSize: 15),
            ),
          ),
        ],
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
    this.day,
  });

  /// The day of the calendar the tile is shown under (see ReminderPresentation).
  final DateTime? day;

  final ReminderEntry reminder;
  final VoidCallback onTap;
  final bool compact;
  final VoidCallback? onMarkDone;

  @override
  Widget build(BuildContext context) {
    final presentation = ReminderPresentation.of(reminder, forDay: day);
    final palette = DashboardPrimitivePalette.colorsFor(presentation.tone);
    final iconSize = (compact ? 40.0 : 52.0) * appScaleOf(context);

    return AppCard(
      padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
      width: double.infinity,
      onTap: onTap,
      child: Row(
        children: [
          Container(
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title
                      .copyWith(fontSize: compact ? 15 : 17),
                ),
                // Each row names its animal, in the day list too.
                if (reminder.petName.isNotEmpty ||
                    (!compact && presentation.listKindLabel != null)) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    [
                      if (reminder.petName.isNotEmpty) reminder.petName,
                      if (!compact && presentation.listKindLabel != null)
                        presentation.listKindLabel!,
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                // Under the title, so that neither is cut or made smaller.
                DashboardBadge(
                    label: presentation.dateLabel,
                    tone: presentation.tone,
                    compact: true),
              ],
            ),
          ),
          if (onMarkDone != null)
            IconButton(
              tooltip: context.l10n.remindersDoneTooltip,
              onPressed: onMarkDone,
              icon: const Icon(Icons.check_circle_outline, size: 22),
              color: AppColors.successStrong,
            ),
        ],
      ),
    );
  }
}
