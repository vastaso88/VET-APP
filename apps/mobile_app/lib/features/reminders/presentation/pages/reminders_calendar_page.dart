import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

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
import '../../../notifications/presentation/notifications_off_banner.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/calendar_activities.dart';
import '../../data/reminder_answers_store.dart';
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
import '../../../../shared/widgets/content_width.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../notifications/application/arrived_notices.dart';
import '../../../notifications/presentation/notice_mark.dart';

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

/// The calendar: the month on its sheet, swiped sideways, the chosen day under it, the
/// filters at the bottom. A tap on a reminder opens its page.
class RemindersCalendarPage extends StatefulWidget {
  /// [initialDay]: the day it opens on; today otherwise.
  const RemindersCalendarPage({super.key, this.initialDay});

  final DateTime? initialDay;

  @override
  State<RemindersCalendarPage> createState() => _RemindersCalendarPageState();
}

class _RemindersCalendarPageState extends State<RemindersCalendarPage> {
  final RemindersRepository _repository = RemindersRepository();

  _KindFilterOption _kindFilter = _KindFilterOption.all;

  /// The id of the pet the calendar is filtered on (two pets may share a name).
  String? _petFilter;

  late final DateTime _firstMonth = _monthOf(widget.initialDay ?? DateTime.now());

  /// The page of [_firstMonth]: a hundred years each way.
  static const _firstPage = 1200;
  final PageController _pages = PageController(initialPage: _firstPage);

  /// What the calendar shows, kept here so that changing a filter leaves the month
  /// and the chosen day where they are.
  late DateTime _visibleMonth = _firstMonth;
  late DateTime? _selectedDay = dayOnly(widget.initialDay ?? DateTime.now());

  /// Set when a day was just chosen: its activities, under the sheet, are brought
  /// into view once.
  late bool _revealDay = widget.initialDay != null;

  /// The ids of the entries of the animals' histories: they say which days a clinical
  /// reminder was done, also from another phone.
  List<String> _recordIds = const [];

  int? _remindersTick;
  Future<List<ReminderEntry>>? _remindersFuture;

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);
  DateTime _monthAt(int page) => DateTime(_firstMonth.year, _firstMonth.month + page - _firstPage);
  int _pageOf(DateTime month) =>
      _firstPage + (month.year - _firstMonth.year) * 12 + month.month - _firstMonth.month;

  @override
  void initState() {
    super.initState();
    unawaited(LayoutSettingsStore.instance.ensureLoaded());
    unawaited(ReminderAnswersStore.instance.ensureLoaded());
    MedicalRecordsRepository.changes.addListener(_loadRecordIds);
    unawaited(_loadRecordIds());
  }

  /// The calendar does not wait for them; unread, only their ticks are missing.
  Future<void> _loadRecordIds() async {
    try {
      final records = await MedicalRecordsRepository().loadRecords();
      if (mounted) setState(() => _recordIds = [for (final record in records) record.id]);
    } catch (_) {}
  }

  @override
  void dispose() {
    MedicalRecordsRepository.changes.removeListener(_loadRecordIds);
    _pages.dispose();
    super.dispose();
  }

  /// One read per change of the reminders: choosing a day or a filter does not
  /// read again (the page went back to its loader, and to the top, each time).
  Future<List<ReminderEntry>> _remindersFor(int tick) {
    final current = _remindersFuture;
    if (current != null && _remindersTick == tick) return current;
    _remindersTick = tick;
    return _remindersFuture = _repository.loadActiveReminders();
  }

  Future<void> _reload() async {
    // The page already rebuilds on its own via RemindersRepository.changes
    // (see the ValueListenableBuilder in build()) — this just forces one
    // more read for the "Riprova" retry button, which also re-attempts
    // ensureHydrated() since a failed hydration leaves _hydratedOwnerId
    // unset.
    setState(() {
      _remindersFuture = null;
    });
    await _repository.loadReminders();
  }

  void _openCreate(DateTime? day) {
    unawaited(() async {
      await PetDemoStore.instance.ensureHydrated();
      if (!mounted) return;
      final pets = PetDemoStore.instance.list();
      final pet = filteredPet(pets, _petFilter);
      await openReminderCreate(
        context,
        // Filtered on an animal: the new reminder is for that one.
        pets: pet == null ? pets : [pet],
        initialDay: day,
      );
      if (mounted) await _reload();
    }());
  }

  /// Turns the sheet to [month]; what follows is in [_monthTurned].
  void _showMonth(DateTime month) {
    final page = _pageOf(month);
    if (!_pages.hasClients) return;
    // One at a time they turn; from far away, or with the animations off, at once.
    if ((page - _pageOf(_visibleMonth)).abs() > 1 || MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      unawaited(_pages.animateToPage(page,
          duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic));
    }
  }

  /// Another month: the day chosen in the one before goes, with its activities;
  /// back in this month, today.
  void _monthTurned(DateTime month) {
    final today = dayOnly(DateTime.now());
    setState(() {
      _visibleMonth = month;
      _selectedDay = month == _monthOf(today) ? today : null;
    });
  }

  /// Back to today: its month, and today chosen.
  void _goToToday() {
    final today = dayOnly(DateTime.now());
    if (_visibleMonth != _monthOf(today)) {
      _showMonth(_monthOf(today));
      return;
    }
    setState(() {
      _selectedDay = today;
      _revealDay = true;
    });
  }

  /// [shown] may be the copy of a day already done: its page is of the reminder itself.
  void _openDetail(ReminderEntry shown, List<ReminderEntry> loaded) {
    final reminder = loaded.firstWhere((one) => one.id == shown.id, orElse: () => shown);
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

  Widget _block(Widget child) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
        sliver: SliverToBoxAdapter(child: ContentWidth(child: child)),
      );

  /// The filters stay at the foot of the screen; where there is little room they are at
  /// the end of the page.
  static bool _isCramped(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 660 || MediaQuery.textScalerOf(context).scale(1) >= 1.5;

  Widget _filters(BuildContext context) {
    final pets = PetDemoStore.instance.list();
    return Column(
      key: const ValueKey('reminders-filters'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _KindFilterBar(
          selected: _kindFilter,
          onSelect: (kind) => setState(() => _kindFilter = kind),
        ),
        if (showsPetFilter(pets)) ...[
          const SizedBox(height: AppSpacing.xs),
          PetFilterBar(
            pets: pets,
            selected: filteredPet(pets, _petFilter)?.id,
            onSelect: (petId) => setState(() => _petFilter = petId),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([
          PetDemoStore.changes,
          LayoutSettingsStore.instance,
          ReminderAnswersStore.instance,
        ]),
        builder: (context, _) => _page(context),
      );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final cramped = _isCramped(context);
    return IslandPage.sliver(
      header: PageHeader(
        title: l10n.calendarTitle,
        showBack: true,
        ground: HeaderGround.island,
        face: QuokkaFace(hat: QuokkaHat.of(AppColors.scene.scene), width: 50),
        actions: [
          OutlineIconButton(
            key: const ValueKey('reminders-month-today'),
            tooltip: l10n.remindersTodayCapitalized,
            onPressed: _goToToday,
            icon: Icons.today_rounded,
          ),
          OutlineIconButton(
            tooltip: l10n.remindersCreateTitle,
            onPressed: () => _openCreate(_selectedDay),
            icon: Icons.add_rounded,
          ),
        ],
      ),
      bottomBar: cramped
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page, vertical: AppSpacing.xs),
                  child: _filters(context),
                ),
              ),
            ),
      sliver: ValueListenableBuilder<int>(
        valueListenable: RemindersRepository.changes,
        builder: (context, tick, _) => FutureBuilder<List<ReminderEntry>>(
          future: _remindersFor(tick),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return _block(Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                child: Center(child: PetLoader(label: l10n.remindersLoadingTitle)),
              ));
            }

            if (snapshot.hasError) {
              return _block(EmptyState.icon(
                icon: Icons.wifi_off_outlined,
                title: l10n.remindersSyncErrorTitle,
                text: l10n.remindersSyncErrorBody,
                padding: EdgeInsets.zero,
                action: FilledButton(
                  onPressed: () => unawaited(_reload()),
                  child: Text(l10n.commonRetry),
                ),
              ));
            }

            final pets = PetDemoStore.instance.list();
            final filterPet = filteredPet(pets, _petFilter);
            final loaded = snapshot.data ?? const <ReminderEntry>[];
            final activities = CalendarActivities.of(
              loaded,
              now: DateTime.now(),
              answers: ReminderAnswersStore.instance.answers,
              recordIds: _recordIds,
            );
            final filtered = [
              for (final reminder in activities.entries)
                if (_kindFilter.matches(reminder.kind) &&
                    (filterPet == null || reminderIsOfPet(reminder, filterPet)))
                  reminder,
            ];

            return SliverMainAxisGroup(slivers: [
              _block(const NotificationsOffBanner()),
              _MonthCalendarView(
                reminders: filtered,
                doneOn: activities.doneOn,
                pets: filterPet == null ? pets : [filterPet],
                pages: _pages,
                monthAt: _monthAt,
                onMonthTurned: _monthTurned,
                onShowMonth: _showMonth,
                revealDay: _revealDay,
                onDayRevealed: () => _revealDay = false,
                visibleMonth: _visibleMonth,
                selectedDay: _selectedDay,
                onDaySelected: (day) => setState(() {
                  _selectedDay = day;
                  _revealDay = day != null;
                }),
                onAdd: _openCreate,
                onOpenReminder: (reminder) => _openDetail(reminder, loaded),
                onMarkDone: _markDone,
              ),
              if (cramped) _block(_filters(context)),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            ]);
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

/// The sheet of the month and, under it, the activities of the chosen day: tapping one
/// opens its page (edit, delete, mark done).
class _MonthCalendarView extends StatefulWidget {
  const _MonthCalendarView({
    required this.reminders,
    required this.doneOn,
    required this.pets,
    required this.pages,
    required this.monthAt,
    required this.onMonthTurned,
    required this.onShowMonth,
    required this.revealDay,
    required this.onDayRevealed,
    required this.onAdd,
    required this.visibleMonth,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onOpenReminder,
    required this.onMarkDone,
  });

  /// Those to do and those done.
  final List<ReminderEntry> reminders;
  final DoneOnDay doneOn;

  /// The animals shown: all of them, or the one the page is filtered on.
  final List<PetProfile> pets;

  /// The months, one a page.
  final PageController pages;
  final DateTime Function(int page) monthAt;

  /// The sheet has turned to that month, by a swipe or by an arrow.
  final ValueChanged<DateTime> onMonthTurned;

  /// The arrows ask for that month.
  final ValueChanged<DateTime> onShowMonth;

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

/// The weeks of a month as they are drawn.
typedef _MonthWeeks = ({DateTime gridStart, List<List<CalendarDay>> weeks});

class _MonthCalendarViewState extends State<_MonthCalendarView> {
  DateTime get _visibleMonth => widget.visibleMonth;
  DateTime? get _selectedDay => widget.selectedDay;

  static const _edge = 1.5;

  final _dayKey = GlobalKey();
  final _headKey = GlobalKey();
  final _weekKey = GlobalKey();

  /// The months on screen, worked out once for each change of what they show.
  final Map<DateTime, _MonthWeeks> _months = {};

  @override
  void initState() {
    super.initState();
    _revealSelectedDay();
  }

  @override
  void didUpdateWidget(_MonthCalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _months.clear();
    _revealSelectedDay();
  }

  _MonthWeeks _weeksOf(DateTime month) => _months.putIfAbsent(month, () {
        final offset = LayoutSettingsStore.instance.settings.weekStartDay == WeekStartDay.monday
            ? month.weekday - 1
            : month.weekday % 7;
        final gridStart = addCalendarDays(month, -offset);
        final count = ((offset + DateUtils.getDaysInMonth(month.year, month.month)) / 7).ceil();
        return (
          gridStart: gridStart,
          weeks: [
            for (var week = 0; week < count; week++)
              calendarWeek(
                widget.reminders,
                widget.pets,
                [for (var i = 0; i < 7; i++) addCalendarDays(gridStart, week * 7 + i)],
                doneOn: widget.doneOn,
              ),
          ],
        );
      });

  double _heightOf(BuildContext context, DateTime month) => _weeksOf(month).weeks.fold(
      // A line between a week and the next.
      _weeksOf(month).weeks.length - 1.0,
      (sum, week) => sum + MonthDayCell.heightOf(context, week.first.courses.length));

  /// Scrolls just enough for the chosen day's activities to be seen.
  void _revealSelectedDay() {
    if (!widget.revealDay) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final section = _dayKey.currentContext;
      if (!mounted || section == null) return;
      widget.onDayRevealed();
      final position = Scrollable.of(section).position;
      final page = position.context.notificationContext!.findRenderObject()! as RenderBox;
      final head = _headKey.currentContext!.size!.height;
      final box = section.findRenderObject()! as RenderBox;
      final top = box.localToGlobal(Offset.zero, ancestor: page).dy;
      final week = _weekKey.currentContext?.findRenderObject() as RenderBox?;
      // Under the head of the sheet the chosen week stays too, however long the list
      // of the day is.
      final first = week?.localToGlobal(Offset.zero, ancestor: page).dy ?? top;
      final past = top + box.size.height - page.size.height;
      final move = math.min(math.max(past, 0.0), first - head);
      if (move <= 0) return;
      unawaited(position.animateTo(
        (position.pixels + move).clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: const Duration(milliseconds: 250),
        curve: Curves.ease,
      ));
    });
  }

  bool _isEmpty(DateTime day) =>
      !widget.reminders.any((reminder) => reminderActiveOnDay(reminder, day)) &&
      petsWithBirthdayOn(widget.pets, day).isEmpty &&
      _lateOn(day).isEmpty;

  /// Under today, what was to be done on an earlier day and was not: as on Home.
  List<ReminderEntry> _lateOn(DateTime day) {
    final now = DateTime.now();
    if (!isSameDay(day, now)) return const [];
    return [
      for (final reminder in widget.reminders)
        if (occurrenceDay(reminder).isBefore(dayOnly(now)) && isAwaitingConfirmation(reminder, now))
          reminder,
    ];
  }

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

  Widget _sheet({required Widget child, required bool top}) {
    final line = BorderSide(color: AppColors.borderStrong, width: _edge);
    const round = Radius.circular(AppRadii.large);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: top ? AppColors.secondarySoft : AppColors.surfaceElevated,
        border: Border(
          left: line,
          right: line,
          top: top ? line : BorderSide.none,
          bottom: top ? BorderSide.none : line,
        ),
        borderRadius: top
            ? const BorderRadius.vertical(top: round)
            : const BorderRadius.vertical(bottom: round),
      ),
      child: child,
    );
  }

  static const _margins = EdgeInsets.symmetric(horizontal: AppSpacing.page);

  @override
  Widget build(BuildContext context) {
    final selectedDay = _selectedDay;
    return SliverMainAxisGroup(slivers: [
      // The month and the letters stay over the weeks while they scroll.
      PinnedHeaderSliver(
        child: ColoredBox(
          key: _headKey,
          color: AppColors.background,
          child: Padding(
            padding: _margins.copyWith(top: AppSpacing.sm),
            child: ContentWidth(child: _sheet(top: true, child: _head())),
          ),
        ),
      ),
      SliverPadding(
        padding: _margins,
        sliver: SliverToBoxAdapter(
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sheet(top: false, child: _pager(context)),
                const SizedBox(height: AppSpacing.lg),
                if (selectedDay != null) _dayList(context, selectedDay),
              ],
            ),
          ),
        ),
      ),
    ]);
  }

  /// «‹ Dicembre 2026 ›» and, right over their columns, the letters of the days.
  Widget _head() {
    final l10n = context.l10n;
    final name = appLongMonths()[_visibleMonth.month - 1];
    final monday = appWeekdayHeaderLabels();
    final letters = LayoutSettingsStore.instance.settings.weekStartDay == WeekStartDay.monday
        ? monday
        : [monday.last, ...monday.sublist(0, 6)];
    Widget arrow(IconData icon, String tooltip, int delta) => IconButton(
          tooltip: tooltip,
          onPressed: () =>
              widget.onShowMonth(DateTime(_visibleMonth.year, _visibleMonth.month + delta)),
          icon: Icon(icon, size: 28),
          color: AppColors.text,
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        children: [
          Row(
            children: [
              arrow(Icons.chevron_left_rounded, l10n.remindersPreviousMonth, -1),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${name[0].toUpperCase()}${name.substring(1)} ${_visibleMonth.year}',
                      style: AppTextStyles.display.copyWith(fontSize: 22, height: 1.2),
                    ),
                  ),
                ),
              ),
              arrow(Icons.chevron_right_rounded, l10n.remindersNextMonth, 1),
            ],
          ),
          // Each day says its own number: the letters are not read one by one.
          ExcludeSemantics(
            child: Row(
              key: const ValueKey('reminders-weekdays'),
              children: [
                for (final letter in letters)
                  Expanded(
                    child: Text(
                      letter,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                          height: 1.25, fontWeight: FontWeight.w600, color: AppColors.secondaryText),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The months side by side: as high as the one shown and, while it turns, between the
  /// height of one (4, 5 or 6 weeks) and of the next.
  Widget _pager(BuildContext context) => AnimatedBuilder(
        animation: widget.pages,
        builder: (context, pager) {
          final pages = widget.pages;
          final ready = pages.hasClients && pages.position.hasContentDimensions;
          final page = ready ? pages.page! : null;
          return SizedBox(
            height: page == null
                ? _heightOf(context, _visibleMonth)
                : lerpDouble(
                    _heightOf(context, widget.monthAt(page.floor())),
                    _heightOf(context, widget.monthAt(page.ceil())),
                    page - page.floor(),
                  ),
            child: pager,
          );
        },
        child: PageView.builder(
          key: const ValueKey('reminders-months'),
          controller: widget.pages,
          onPageChanged: (page) => widget.onMonthTurned(widget.monthAt(page)),
          itemBuilder: (context, page) => OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: _month(widget.monthAt(page)),
          ),
        ),
      );

  Widget _month(DateTime month) {
    final (:gridStart, :weeks) = _weeksOf(month);
    final selected = _selectedDay;
    final today = dayOnly(DateTime.now());
    final chosenWeek = month != _visibleMonth || selected == null || selected.isBefore(gridStart)
        ? null
        : calendarDaysBetween(gridStart, selected) ~/ 7;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, week) in weeks.indexed) ...[
          if (index != 0) Divider(height: 1, thickness: 1, color: AppColors.border),
          CalendarWeekRow(
            key: index == chosenWeek ? _weekKey : null,
            week: week,
            bottom: MonthDayCell._air,
            cells: [
              for (final (i, shown) in week.indexed)
                _monthCell(addCalendarDays(gridStart, index * 7 + i), shown, month, today),
            ],
          ),
        ],
      ],
    );
  }

  Widget _monthCell(DateTime day, CalendarDay shown, DateTime month, DateTime today) =>
      ListenableBuilder(
        listenable: ArrivedNotices.instance,
        builder: (context, _) => MonthDayCell(
          day: day,
          inMonth: day.month == month.month,
          isToday: isSameDay(day, today),
          isSelected: _selectedDay != null && isSameDay(day, _selectedDay!),
          shown: shown,
          waiting: ArrivedNotices.instance.onDay(day),
          onTap: () => _tapDay(day),
        ),
      );

  Widget _dayList(BuildContext context, DateTime day) {
    final birthdays = petsWithBirthdayOn(widget.pets, day);
    final late = _lateOn(day);
    final reminders = [
      for (final reminder in widget.reminders)
        if (reminderActiveOnDay(reminder, day)) reminder,
    ];
    Widget tile(ReminderEntry reminder, {required bool late}) => _ReminderTile(
          reminder: reminder,
          day: late ? null : day,
          done: !late && widget.doneOn(reminder, day),
          onTap: () => widget.onOpenReminder(reminder),
          onMarkDone: () => widget.onMarkDone(reminder),
        );
    final rows = [
      for (final pet in birthdays) _BirthdayTile(pet: pet),
      for (final reminder in late) tile(reminder, late: true),
      for (final reminder in reminders) tile(reminder, late: false),
    ];
    final label = isSameDay(day, DateTime.now())
        ? context.l10n.remindersTodayCapitalized
        : formatAppWeekdayDayMonth(day);
    return Column(
      key: _dayKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          key: const ValueKey('reminders-day'),
          semanticsLabel: label,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (rows.isEmpty)
          Text(
            context.l10n.remindersNothingThisDay,
            style: AppTextStyles.display.copyWith(fontSize: 20),
          ),
        for (final (index, row) in rows.indexed) ...[
          if (index != 0) const SizedBox(height: AppSpacing.sm),
          row,
        ],
        if (_canAddOn(day)) ...[
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('reminders-day-add'),
              onPressed: () => widget.onAdd(day),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                context.l10n.remindersAddOnDay('${day.day}', formatAppDayMonth(day)),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A day of the month: its number and the signs of what there is on it.
class MonthDayCell extends StatelessWidget {
  const MonthDayCell({
    super.key,
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.shown,
    required this.onTap,
    this.waiting = 0,
  });

  /// How many of its activities have arrived and wait: a red mark on the number.
  final int waiting;

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final CalendarDay shown;
  final VoidCallback onTap;

  /// Above the number and under the signs.
  static const _air = 4.0;
  static const _disc = 34.0;
  static const _gap = 1.0;

  /// How high a week is, with room for the bars of [courses]: all the cells of a week
  /// are as high.
  static double heightOf(BuildContext context, int courses) =>
      2 * _air + _disc + _gap + CalendarDaySigns.heightOf(context, courses);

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
      label: [
        calendarDaySpoken(context.l10n, day, shown.markers),
        if (waiting > 0) context.l10n.noticesWaiting(waiting),
      ].join('. '),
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
                NoticeMarked(
                  count: (_) => waiting,
                  offset: const Offset(11, -4),
                  child: Container(
                    width: _disc,
                    height: _disc,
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
                ),
                const SizedBox(height: _gap),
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
    required this.onMarkDone,
    this.day,
    this.done = false,
  });

  /// The day of the calendar the tile is shown under (see ReminderPresentation); null
  /// for one of an earlier day, not done: it says so, with its own date.
  final DateTime? day;

  /// Done on [day].
  final bool done;

  final ReminderEntry reminder;
  final VoidCallback onTap;
  final VoidCallback onMarkDone;

  @override
  Widget build(BuildContext context) {
    final presentation = ReminderPresentation.of(reminder, forDay: day);
    final pet = petOfReminder(PetDemoStore.instance.list(), reminder);
    const size = 44.0;
    // Each row names its animal; under the title, so that neither is cut or made
    // smaller.
    final details = [
      if (reminder.petName.isNotEmpty) reminder.petName,
      if (day == null) context.l10n.homeOverdueLabel,
      presentation.dateLabel,
    ].join(' · ');

    // With a large text the title has the whole width under the face, and grows a
    // little less: beside it, long words were broken in two.
    final large = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final face = NoticeMarked(
      count: (notices) => done ? 0 : notices.about(reminder.id),
      dot: true,
      offset: const Offset(2, -1),
      child: pet != null
          ? PetRingAvatar(pet: pet, size: size)
          : SizedBox(
              width: size * appScaleOf(context),
              child: Icon(presentation.icon, color: AppColors.text, size: 26),
            ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reminder.title,
          maxLines: large ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6),
          style: AppTextStyles.title.copyWith(
              fontSize: 18, height: 1.2, color: done ? AppColors.secondaryText : null),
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
      ],
    );
    final mark = done
        ? const SizedBox.square(
            dimension: kMinInteractiveDimension,
            child: Center(child: ReminderDoneMark(done: true)),
          )
        : IconButton(
            tooltip: context.l10n.remindersDoneTooltip,
            onPressed: onMarkDone,
            icon: const ReminderDoneMark(done: false),
          );
    final row = large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [face, const Spacer(), mark]),
              const SizedBox(height: AppSpacing.xs),
              words,
            ],
          )
        : Row(
            children: [
              face,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: words),
              mark,
            ],
          );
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
