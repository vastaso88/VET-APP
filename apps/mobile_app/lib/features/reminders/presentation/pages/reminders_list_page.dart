import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../../design_system/island/quokka_face.dart';
import '../../../../../design_system/responsive.dart';
import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/date_formats.dart';
import '../../../../../shared/date/calendar_days.dart';
import '../../../../../l10n/l10n.dart';
import '../../../home/presentation/widgets/home_dashboard_primitives.dart';
import '../../../notifications/presentation/notifications_off_banner.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder_calendar.dart';
import '../../domain/reminder_completion.dart';
import '../../domain/reminder_presentation.dart';
import '../widgets/reminder_completion_sheet.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../widgets/done_mark.dart';
import '../widgets/kind_sign.dart';
import '../widgets/pet_filter_bar.dart';
import '../widgets/reminder_page_parts.dart';
import 'reminder_create_edit_pages.dart';
import 'reminder_detail_page.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/pet_loader.dart';

enum _ViewMode { list, calendar }

/// The three kinds of the form, one filter each.
enum _KindFilterOption {
  all(null),
  events(EventKind.spot),
  recurring(EventKind.recurring),
  courses(EventKind.course);

  const _KindFilterOption(this.kind);

  final EventKind? kind;

  bool matches(EventKind kind) => this.kind == null || this.kind == kind;

  String label(AppLocalizations l10n) => switch (this) {
        _KindFilterOption.all => l10n.remindersFilterAll,
        _KindFilterOption.events => l10n.remindersFilterEvents,
        _KindFilterOption.recurring => l10n.remindersFilterRecurring,
        _KindFilterOption.courses => l10n.remindersFilterCourses,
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

  /// Back to today: its month, and today chosen.
  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _visibleMonth = DateTime(now.year, now.month);
      _selectedDay = dayOnly(now);
      _revealDay = true;
    });
  }

  /// Another month: the day chosen in the one before goes, with its activities;
  /// back in this month, today.
  void _showMonth(DateTime month) {
    final today = dayOnly(DateTime.now());
    setState(() {
      _visibleMonth = month;
      _selectedDay = month.year == today.year && month.month == today.month ? today : null;
    });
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

  /// A part of the page, under the notice that the phone's notifications are off.
  Widget _block(Widget child, {double bottom = AppSpacing.xxxl}) => SliverPadding(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, bottom),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const NotificationsOffBanner(), child],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final calendar = _viewMode == _ViewMode.calendar;
    final add = OutlineIconButton(
      tooltip: context.l10n.remindersCreateTitle,
      onPressed: _openCreate,
      icon: Icons.add_rounded,
    );
    return IslandPage.sliver(
          // The month and its arrows stay in sight while the days scroll.
          pinHeader: calendar,
          header: PageHeader(
            title: context.l10n.remindersTitle,
            showBack: true,
            ground: HeaderGround.island,
            face: calendar
                ? QuokkaFace(hat: QuokkaHat.of(AppColors.scene.scene), width: 50)
                : null,
            actions: [
              if (calendar)
                OutlineIconButton(
                  key: const ValueKey('reminders-month-today'),
                  tooltip: context.l10n.remindersTodayCapitalized,
                  onPressed: _goToToday,
                  icon: Icons.today_rounded,
                ),
              add,
            ],
            below: calendar
                ? _MonthTitle(
                    month: _visibleMonth,
                    onChanged: _showMonth,
                  )
                : null,
          ),
          sliver: ValueListenableBuilder<int>(
            valueListenable: RemindersRepository.changes,
            builder: (context, tick, _) => FutureBuilder<List<ReminderEntry>>(
              future: _remindersFor(tick),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return _block(Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: Center(
                      child: PetLoader(label: context.l10n.remindersLoadingTitle),
                    ),
                  ));
                }

                if (snapshot.hasError) {
                  return _block(EmptyState.icon(
                    icon: Icons.wifi_off_outlined,
                    title: context.l10n.remindersSyncErrorTitle,
                    text: context.l10n.remindersSyncErrorBody,
                    padding: EdgeInsets.zero,
                    action: FilledButton(
                      onPressed: () => unawaited(_reload()),
                      child: Text(context.l10n.commonRetry),
                    ),
                  ));
                }

                final all = openReminders(snapshot.data ?? const <ReminderEntry>[]);

                // The calendar is useful with nothing in it too: a free day, a plus.
                if (all.isEmpty && !calendar) {
                  return _block(EmptyState.icon(
                    icon: Icons.event_note_outlined,
                    title: context.l10n.remindersEmptyLabel,
                    text: context.l10n.remindersEmptyBody,
                    padding: EdgeInsets.zero,
                    // No button here: the "+" in the header is the one way to add.
                  ));
                }

                final pets = PetDemoStore.instance.list();
                final filterPet = filteredPet(pets, _petFilter);
                final filtered = all
                    .where((r) =>
                        _kindFilter.matches(r.kind) &&
                        (filterPet == null || reminderIsOfPet(r, filterPet)))
                    .toList()
                  ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

                final choices = Column(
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
                  ],
                );
                if (calendar) {
                  return SliverMainAxisGroup(slivers: [
                    _block(choices, bottom: AppSpacing.lg),
                    _MonthCalendarView(
                        reminders: filtered,
                        pets: filterPet == null ? pets : [filterPet],
                        revealDay: _revealDay,
                        onDayRevealed: () => _revealDay = false,
                        visibleMonth: _visibleMonth,
                        selectedDay: _selectedDay,
                        onDaySelected: (day) => setState(() {
                          _selectedDay = day;
                          _revealDay = day != null;
                        }),
                        onAdd: (day) => _openCreate(day: day),
                        onOpenReminder: _openDetail,
                        onMarkDone: _markDone,
                      ),
                  ]);
                }
                return _block(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    choices,
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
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
                ));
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
      bleeds: true,
      children: [
        for (final option in _KindFilterOption.values) ...[
          if (option != _KindFilterOption.all) const SizedBox(width: AppSpacing.sm),
          ReminderKindChip(
            label: option.label(context.l10n),
            leading: option.kind == null
                ? null
                : (ink) => ReminderKindSign(option.kind!, color: ink, size: 16, spoken: false),
            selected: selected == option,
            onTap: () => onSelect(option),
          ),
        ],
      ],
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({required this.value, required this.onChanged});

  final _ViewMode value;
  final ValueChanged<_ViewMode> onChanged;

  /// Smaller rather than broken in two on a narrow phone with a large text.
  static Widget _word(String label) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1));

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<_ViewMode>(
      segments: [
        ButtonSegment(
          value: _ViewMode.list,
          icon: const Icon(Icons.view_list_rounded, size: 16),
          label: _word(context.l10n.remindersViewList),
        ),
        ButtonSegment(
          value: _ViewMode.calendar,
          icon: const Icon(Icons.calendar_month_rounded, size: 16),
          label: _word(context.l10n.remindersViewCalendar),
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

/// «‹ Dicembre 2026 ›» in the sky of the header.
class _MonthTitle extends StatelessWidget {
  const _MonthTitle({required this.month, required this.onChanged});

  final DateTime month;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = appLongMonths()[month.month - 1];
    Widget arrow(IconData icon, String tooltip, int delta) => IconButton(
          tooltip: tooltip,
          onPressed: () => onChanged(DateTime(month.year, month.month + delta)),
          icon: Icon(icon, size: 28),
          color: AppColors.onSky,
        );
    return Row(
      children: [
        arrow(Icons.chevron_left_rounded, l10n.remindersPreviousMonth, -1),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${name[0].toUpperCase()}${name.substring(1)} ${month.year}',
                  style: AppTextStyles.display.copyWith(fontSize: 26, color: AppColors.onSky),
                ),
              ),
            ),
          ),
        ),
        arrow(Icons.chevron_right_rounded, l10n.remindersNextMonth, 1),
      ],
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
  final ValueChanged<DateTime?> onDaySelected;
  final ValueChanged<ReminderEntry> onOpenReminder;
  final ValueChanged<ReminderEntry> onMarkDone;

  @override
  State<_MonthCalendarView> createState() => _MonthCalendarViewState();
}

class _MonthCalendarViewState extends State<_MonthCalendarView> {
  DateTime get _visibleMonth => widget.visibleMonth;
  DateTime? get _selectedDay => widget.selectedDay;

  /// One-letter weekday headers, Monday first ("L", "M", "M", "G", "V", "S", "D").
  static List<String> _mondayFirstLabels() => appWeekdayHeaderLabels();

  static List<String> _sundayFirstLabels() {
    final labels = _mondayFirstLabels();
    return [labels.last, ...labels.sublist(0, 6)];
  }

  final _dayKey = GlobalKey();
  final _lettersKey = GlobalKey();
  final _weekKey = GlobalKey();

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
      final position = Scrollable.of(section).position;
      final page = position.context.notificationContext!.findRenderObject()! as RenderBox;
      final letters = _lettersKey.currentContext!.size!.height;
      final box = section.findRenderObject()! as RenderBox;
      final top = box.localToGlobal(Offset.zero, ancestor: page).dy;
      final week = _weekKey.currentContext?.findRenderObject() as RenderBox?;
      // Under the letters of the days the chosen week stays too, however long
      // the list of the day is.
      final first = week?.localToGlobal(Offset.zero, ancestor: page).dy ?? top;
      final past = top + box.size.height - page.size.height;
      final move = math.min(math.max(past, 0.0), first - letters);
      if (move == 0) return;
      unawaited(position.animateTo(
        (position.pixels + move).clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: const Duration(milliseconds: 250),
        curve: Curves.ease,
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

    final days = [
      for (var week = 0; week < totalWeeks; week++)
        ...calendarWeek(widget.reminders, pets,
            [for (var i = 0; i < 7; i++) addCalendarDays(gridStart, week * 7 + i)]),
    ];

    return SliverMainAxisGroup(slivers: [
      // The letters stay over their columns while the weeks scroll.
      PinnedHeaderSliver(
        child: ColoredBox(
          key: _lettersKey,
          color: AppColors.background,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.xs),
            child: Row(
              key: const ValueKey('reminders-weekdays'),
              children: [
                for (final label in labels)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      SliverPadding(
        padding:
            const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xxxl),
        sliver: SliverToBoxAdapter(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var week = 0; week < totalWeeks; week++) ...[
            if (week != 0) Divider(height: 5, thickness: 1, color: AppColors.border),
            CalendarWeekRow(
              key: selectedDay != null &&
                      calendarDaysBetween(gridStart, selectedDay) ~/ 7 == week &&
                      !selectedDay.isBefore(gridStart)
                  ? _weekKey
                  : null,
              week: days.sublist(week * 7, week * 7 + 7),
              bottom: _MonthDayCell._air,
              cells: [
                for (var i = week * 7; i < week * 7 + 7; i++)
                  _monthCell(addCalendarDays(gridStart, i), days[i], startOfToday),
              ],
            ),
          ],
          if (ReminderKindLegend.isUseful(days))
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: Center(child: ReminderKindLegend()),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (selectedDay != null)
            Column(
              key: _dayKey,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedDayLabel(selectedDay).toUpperCase(),
                  key: const ValueKey('reminders-day'),
                  semanticsLabel: _selectedDayLabel(selectedDay),
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final pet in petsWithBirthdayOn(pets, selectedDay)) ...[
                  _BirthdayTile(pet: pet),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (selectedReminders.isEmpty && petsWithBirthdayOn(pets, selectedDay).isEmpty)
                  Text(
                    context.l10n.remindersNothingThisDay,
                    style: AppTextStyles.display.copyWith(fontSize: 20),
                  )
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
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('reminders-day-add'),
                      onPressed: () => widget.onAdd(selectedDay),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: Text(
                        context.l10n.remindersAddOnDay(
                            '${selectedDay.day}', formatAppDayMonth(selectedDay)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
          ),
        ),
      ),
    ]);
  }

  Widget _monthCell(DateTime day, CalendarDay shown, DateTime today) => _MonthDayCell(
        day: day,
        inMonth: day.month == _visibleMonth.month,
        isToday: isSameDay(day, today),
        isSelected: _selectedDay != null && isSameDay(day, _selectedDay!),
        shown: shown,
        onTap: () => _tapDay(day),
      );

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
    required this.shown,
    required this.onTap,
  });

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final CalendarDay shown;
  final VoidCallback onTap;

  /// Above the number and under the signs.
  static const _air = 2.0;

  @override
  Widget build(BuildContext context) {
    // Today is always the sun's yellow; the chosen day the petrol disc.
    final disc = isSelected ? AppColors.primary : (isToday ? AppColors.sun : null);
    final foreground = isSelected
        ? AppColors.onPrimary
        : isToday
            ? AppColors.ink
            : (inMonth ? AppColors.text : AppColors.mutedText);
    return Semantics(
      button: true,
      selected: isSelected,
      label: calendarDaySpoken(context.l10n, day, shown.markers),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: _air),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: disc,
                    shape: BoxShape.circle,
                    // Today stays told apart when it is the chosen day too.
                    border: isToday && isSelected
                        ? Border.all(color: AppColors.sun, width: 3)
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${day.day}',
                      maxLines: 1,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: foreground,
                        fontWeight: disc == null ? FontWeight.w600 : FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                CalendarDaySigns(day: shown),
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
    final pet = petOfReminder(PetDemoStore.instance.list(), reminder);
    final size = compact ? 44.0 : 52.0;
    // Each row names its animal, in the day list too; under the title, so that
    // neither is cut or made smaller.
    final details = [
      if (reminder.petName.isNotEmpty) reminder.petName,
      if (!compact && presentation.listKindLabel != null) presentation.listKindLabel!,
      if (compact) presentation.dateLabel,
    ].join(' · ');

    // With a large text the title has the whole width under the face, and grows a
    // little less: beside it, long words were broken in two.
    final large = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final face = pet != null
        ? PetRingAvatar(pet: pet, size: size)
        : SizedBox(
            width: size * appScaleOf(context),
            child: Icon(presentation.icon, color: AppColors.text, size: 26),
          );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reminder.title,
          maxLines: large ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6),
          style: AppTextStyles.title.copyWith(fontSize: 18, height: 1.2),
        ),
        const SizedBox(height: 2),
        KindSignedLine(
          sign: ReminderKindSign.of(
            reminder,
            petColor: pet?.identityColor ?? AppColors.secondary,
          ),
          style: AppTextStyles.bodySmall,
          child: Text(
            details,
            maxLines: large ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall,
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: AppSpacing.sm),
          DashboardBadge(label: presentation.dateLabel, tone: presentation.tone, compact: true),
        ],
      ],
    );
    final done = onMarkDone == null
        ? null
        : IconButton(
            tooltip: context.l10n.remindersDoneTooltip,
            onPressed: onMarkDone,
            icon: const ReminderDoneMark(done: false),
          );
    final row = large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [face, const Spacer(), if (done != null) done]),
              const SizedBox(height: AppSpacing.xs),
              words,
            ],
          )
        : Row(
            children: [
              face,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: words),
              if (done != null) done,
            ],
          );
    if (!compact) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        width: double.infinity,
        onTap: onTap,
        child: row,
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.large),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: row,
        ),
      ),
    );
  }
}
