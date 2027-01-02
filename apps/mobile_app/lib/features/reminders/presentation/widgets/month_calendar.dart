import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../../design_system/responsive.dart';
import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/date_formats.dart';
import '../../../../../l10n/l10n.dart';
import '../../../../../shared/date/calendar_days.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../notifications/application/arrived_notices.dart';
import '../../../notifications/presentation/notice_mark.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../data/reminder_answers_store.dart';
import '../../data/reminders_repository.dart';
import '../../domain/course_doses.dart';
import '../../domain/reminder_calendar.dart';
import '../../domain/reminder_completion.dart';
import '../../domain/reminder_presentation.dart';
import 'course_dose_parts.dart';
import 'done_mark.dart';
import 'kind_sign.dart';

/// Which month a calendar shows and which day is chosen, kept apart from what it draws:
/// changing a filter, or reading again, leaves both where they are.
class MonthCalendarController extends ChangeNotifier {
  /// [initialDay]: the day it opens on, brought into view; today otherwise.
  MonthCalendarController({DateTime? initialDay})
      : _firstMonth = _monthOf(initialDay ?? DateTime.now()),
        _selectedDay = dayOnly(initialDay ?? DateTime.now()),
        revealDay = initialDay != null;

  final DateTime _firstMonth;

  /// The page of [_firstMonth]: a hundred years each way.
  static const _firstPage = 1200;

  /// The months, one a page.
  final PageController pages = PageController(initialPage: _firstPage);

  late DateTime _visibleMonth = _firstMonth;
  DateTime get visibleMonth => _visibleMonth;

  DateTime? _selectedDay;
  DateTime? get selectedDay => _selectedDay;

  /// Set when a day was just chosen: its activities, under the sheet, are brought
  /// into view once.
  bool revealDay;

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);
  DateTime monthAt(int page) => DateTime(_firstMonth.year, _firstMonth.month + page - _firstPage);
  int _pageOf(DateTime month) =>
      _firstPage + (month.year - _firstMonth.year) * 12 + month.month - _firstMonth.month;

  void selectDay(DateTime? day) {
    _selectedDay = day;
    revealDay = day != null;
    notifyListeners();
  }

  /// Turns the sheet to [month]; what follows is in [monthTurned].
  void showMonth(DateTime month, {required bool animated}) {
    final page = _pageOf(month);
    if (!pages.hasClients) return;
    // One at a time they turn; from far away, or with the animations off, at once.
    if ((page - _pageOf(_visibleMonth)).abs() > 1 || !animated) {
      pages.jumpToPage(page);
    } else {
      unawaited(pages.animateToPage(page,
          duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic));
    }
  }

  /// Another month, by a swipe or by an arrow: the day chosen in the one before goes,
  /// with its activities; back in this month, today.
  void monthTurned(DateTime month) {
    final today = dayOnly(DateTime.now());
    _visibleMonth = month;
    _selectedDay = month == _monthOf(today) ? today : null;
    notifyListeners();
  }

  /// Back to today: its month, and today chosen.
  void goToToday({required bool animated}) {
    final today = dayOnly(DateTime.now());
    if (_visibleMonth != _monthOf(today)) {
      showMonth(_monthOf(today), animated: animated);
      return;
    }
    selectDay(today);
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }
}

/// The sheet of the month and, under it, the activities of the chosen day. Whoever
/// builds it listens to the [controller].
class MonthCalendarView extends StatefulWidget {
  /// A sliver, with the margins of a page; its head stays over the weeks.
  const MonthCalendarView.sliver({
    super.key,
    required this.controller,
    required this.reminders,
    required this.doneOn,
    required this.pets,
    required this.onAdd,
    required this.onOpenReminder,
    required this.onMarkDone,
  })  : pinnedAbove = null,
        noteOf = null;

  /// Inside the scroll of a page that has its own margins and, at its top,
  /// [pinnedAbove] points always covered.
  const MonthCalendarView.box({
    super.key,
    required this.controller,
    required this.reminders,
    required this.doneOn,
    required this.pets,
    required this.onAdd,
    required this.onOpenReminder,
    required this.onMarkDone,
    required double this.pinnedAbove,
    this.noteOf,
  });

  final MonthCalendarController controller;

  /// Those to do and those done.
  final List<ReminderEntry> reminders;
  final DoneOnDay doneOn;

  /// The animals shown: all of them, or the one the page is about.
  final List<PetProfile> pets;

  /// A new reminder on that day.
  final ValueChanged<DateTime> onAdd;

  /// A tap on an activity under that day.
  final void Function(ReminderEntry reminder, DateTime day) onOpenReminder;
  final ValueChanged<ReminderEntry> onMarkDone;

  final double? pinnedAbove;

  /// The note of an activity done on that day, empty when there is none; without this,
  /// notes are not spoken of.
  final String Function(ReminderEntry reminder, DateTime day)? noteOf;

  @override
  State<MonthCalendarView> createState() => _MonthCalendarViewState();
}

/// The weeks of a month as they are drawn.
typedef _MonthWeeks = ({DateTime gridStart, List<List<CalendarDay>> weeks});

class _MonthCalendarViewState extends State<MonthCalendarView> {
  DateTime get _visibleMonth => widget.controller.visibleMonth;
  DateTime? get _selectedDay => widget.controller.selectedDay;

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
  void didUpdateWidget(MonthCalendarView oldWidget) {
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
    if (!widget.controller.revealDay) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final section = _dayKey.currentContext;
      if (!mounted || section == null) return;
      widget.controller.revealDay = false;
      final position = Scrollable.of(section).position;
      final page = position.context.notificationContext!.findRenderObject()! as RenderBox;
      final head = widget.pinnedAbove ?? _headKey.currentContext!.size!.height;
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
        if (reminder.kind == EventKind.course
            ? _dosesOf(reminder).pastOpen.isNotEmpty
            : occurrenceDay(reminder).isBefore(dayOnly(now)) &&
                isAwaitingConfirmation(reminder, now))
          reminder,
    ];
  }

  CourseDoses _dosesOf(ReminderEntry course) => CourseDoses(
        course,
        now: DateTime.now(),
        answers: ReminderAnswersStore.instance.answers,
        askedFrom: ReminderAnswersStore.instance.askedFrom,
      );

  /// A row for each dose of [course] on [day]; the note of the day under the last one.
  List<Widget> _doseTiles(ReminderEntry course, DateTime day) {
    final doses = _dosesOf(course).on(day);
    final note = widget.noteOf?.call(course, day) ?? '';
    return [
      for (final dose in doses)
        _ReminderTile(
          reminder: course,
          day: day,
          dose: dose,
          done: dose.isAnswered,
          note: dose == doses.last && note.isNotEmpty ? note : null,
          onTap: () => unawaited(showDoseSheet(context, dose)),
          onMarkDone: () => unawaited(tapDose(context, dose)),
        ),
    ];
  }

  /// A new reminder cannot start on a day already gone.
  static bool _canAddOn(DateTime day) => !day.isBefore(dayOnly(DateTime.now()));

  /// A day with activities shows them (a second tap closes them); an empty one
  /// opens the new reminder on that day.
  void _tapDay(DateTime day) {
    final selected = _selectedDay != null && isSameDay(_selectedDay!, day);
    if (_isEmpty(day) && _canAddOn(day)) {
      if (!selected) widget.controller.selectDay(day);
      widget.onAdd(day);
      return;
    }
    widget.controller.selectDay(selected ? null : day);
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
    final month = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sheet(top: false, child: _pager(context)),
        const SizedBox(height: AppSpacing.lg),
        if (selectedDay != null) _dayList(context, selectedDay),
      ],
    );
    if (widget.pinnedAbove != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_sheet(top: true, child: _head()), month],
      );
    }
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
          child: ContentWidth(child: month),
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
              widget.controller.showMonth(
                DateTime(_visibleMonth.year, _visibleMonth.month + delta),
                animated: !MediaQuery.disableAnimationsOf(context),
              ),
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
        animation: widget.controller.pages,
        builder: (context, pager) {
          final pages = widget.controller.pages;
          final ready = pages.hasClients && pages.position.hasContentDimensions;
          final page = ready ? pages.page! : null;
          return SizedBox(
            height: page == null
                ? _heightOf(context, _visibleMonth)
                : lerpDouble(
                    _heightOf(context, widget.controller.monthAt(page.floor())),
                    _heightOf(context, widget.controller.monthAt(page.ceil())),
                    page - page.floor(),
                  ),
            child: pager,
          );
        },
        child: PageView.builder(
          key: const ValueKey('reminders-months'),
          controller: widget.controller.pages,
          onPageChanged: (page) => widget.controller.monthTurned(widget.controller.monthAt(page)),
          itemBuilder: (context, page) => OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: _month(widget.controller.monthAt(page)),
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
          note: late || !widget.doneOn(reminder, day)
              ? null
              : widget.noteOf?.call(reminder, day),
          onTap: () => widget.onOpenReminder(reminder, day),
          onMarkDone: () => widget.onMarkDone(reminder),
        );
    final rows = [
      for (final pet in birthdays) _BirthdayTile(pet: pet),
      for (final reminder in late)
        if (reminder.kind == EventKind.course)
          _ReminderTile(
            reminder: reminder,
            pastDoses: _dosesOf(reminder).pastOpen,
            onTap: () => openCoursePage(context, reminder),
            onMarkDone: () => openCoursePage(context, reminder),
          )
        else
          tile(reminder, late: true),
      for (final reminder in reminders)
        if (reminder.kind == EventKind.course)
          ..._doseTiles(reminder, day)
        else
          tile(reminder, late: false),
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
                  offset: const Offset(13, -6),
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
    this.note,
    this.dose,
    this.pastDoses,
  });

  /// The one dose of a course it is about.
  final CourseDose? dose;

  /// Those of the days before, still to be answered about.
  final List<CourseDose>? pastDoses;

  /// Its note, empty when there is none yet; null where notes are not spoken of.
  final String? note;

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
    final one = dose, past = pastDoses;
    final now = DateTime.now();
    final details = [
      if (reminder.petName.isNotEmpty) reminder.petName,
      if (one != null)
        doseLine(context.l10n, one, now)
      else if (past != null)
        context.l10n.dosesPast(past.length)
      else ...[
        if (day == null) context.l10n.homeOverdueLabel,
        presentation.dateLabel,
      ],
    ].join(' · ');

    // With a large text the title has the whole width under the face, and grows a
    // little less: beside it, long words were broken in two.
    final large = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final face = NoticeMarked(
      count: (notices) => one != null
          ? notices.aboutDose(one.key)
          : past != null
              ? notices.aboutPastDoses(reminder.id)
              : done
                  ? 0
                  : notices.about(reminder.id),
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
        if (note case final note?) ...[
          const SizedBox(height: AppSpacing.xs),
          _NoteLine(note: note),
        ],
      ],
    );
    final mark = one != null
        ? DoseMarkButton(dose: one, now: now, onTap: onMarkDone)
        : past != null
            ? SizedBox.square(
                dimension: kMinInteractiveDimension,
                child: Icon(Icons.chevron_right_rounded, color: AppColors.text),
              )
            : done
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

/// The note of an activity done, or the offer to write one.
class _NoteLine extends StatelessWidget {
  const _NoteLine({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final color = note.isEmpty ? AppColors.primary : AppColors.text;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(note.isEmpty ? Icons.add_rounded : Icons.notes_rounded,
              size: 16, color: color),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            note.isEmpty ? context.l10n.remindersNoteAdd : note,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
                color: color, fontWeight: note.isEmpty ? FontWeight.w600 : null),
          ),
        ),
      ],
    );
  }
}
