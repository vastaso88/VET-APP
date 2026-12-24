import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/presentation/widgets/pet_filter_bar.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/home_today.dart';
import 'home_dashboard_primitives.dart';
import 'home_surface.dart';

/// The days of the home calendar strip: [weeksShown] full weeks starting from
/// the week of [today]. Calendar arithmetic, so the clock change of 29/03 and
/// 25/10 never repeats or skips a date.
@visibleForTesting
List<DateTime> homeCalendarDays(
    DateTime today, int weeksShown, WeekStartDay weekStartDay) {
  final weekStart = _startOfWeek(today, weekStartDay);
  return List.generate(weeksShown * 7, (i) => addCalendarDays(weekStart, i));
}

/// "Dicembre" (or "Dicembre – Gennaio 2027" when the strip crosses a month), in
/// the app language through intl, first letter capitalised. The year only when
/// it is not [today]'s.
@visibleForTesting
String homeCalendarMonthLabel(List<DateTime> days, {required DateTime today}) {
  appDateFormat('d'); // Loads the locale's data when nothing did yet.
  String one(DateTime d) {
    final text = (d.year == today.year ? DateFormat.LLLL : DateFormat.yMMMM)(appIntlLocale).format(d);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  final first = one(days.first);
  final last = one(days.last);
  return first == last ? first : '$first – $last';
}

DateTime _startOfWeek(DateTime day, WeekStartDay weekStartDay) {
  final startOfDay = DateTime(day.year, day.month, day.day);
  final offset = weekStartDay == WeekStartDay.monday
      ? startOfDay.weekday - 1
      : startOfDay.weekday % 7;
  return addCalendarDays(startOfDay, -offset);
}

/// "Il tuo calendario": the coming days, whose day each activity is, and what
/// there is today, for all the animals or one. The whole card opens the
/// reminders, an activity opens itself.
///
/// The reminders are read once by Home ([HomeToday]) and shared with the header
/// and «Adesso»: this section never reads them on its own.
class HomeCalendarSection extends StatefulWidget {
  const HomeCalendarSection({
    super.key,
    required this.today,
    required this.failed,
    required this.now,
    required this.onRetry,
    required this.onOpenReminders,
    this.onOpenDay,
    this.onAddOnDay,
    this.onOpenReminder,
  });

  /// What there is, once read; null while nothing has been read yet (the
  /// loader) or the read failed ([failed]).
  final HomeToday? today;

  /// The read failed, with nothing to show.
  final bool failed;

  final DateTime now;
  final VoidCallback onRetry;

  /// The animal is the one the calendar is filtered on, null for all, here and
  /// below.
  final ValueChanged<PetProfile?> onOpenReminders;

  /// A tap on a day that has something (or is gone): Promemoria in calendar view
  /// on that day.
  final void Function(DateTime day, PetProfile? pet)? onOpenDay;

  /// A tap on an empty day, from today on: a new reminder on that day.
  final void Function(DateTime day, PetProfile? pet)? onAddOnDay;

  final ValueChanged<ReminderEntry>? onOpenReminder;

  @override
  State<HomeCalendarSection> createState() => _HomeCalendarSectionState();
}

class _HomeCalendarSectionState extends State<HomeCalendarSection> {
  /// The id of the animal shown; null for all.
  String? _petFilter;

  DateTime get now => widget.now;

  @override
  Widget build(BuildContext context) {
    final today = widget.today;
    if (today == null && widget.failed) {
      return _section(
        context,
        child: HomeSectionNotice(
          text: Text(context.l10n.remindersSyncErrorTitle, style: AppTextStyles.bodySmall),
          action: TextButton.icon(
            key: const ValueKey('home-calendar-retry'),
            onPressed: widget.onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.l10n.commonRetry),
          ),
        ),
      );
    }
    if (today == null) {
      // The loader only while there is nothing to show yet: a reload keeps the
      // previous calendar on screen.
      return _section(
        context,
        subtitle: context.l10n.homeAgendaLoadingSubtitle,
        child: const HomeSectionLoader(),
      );
    }
    return ListenableBuilder(
      listenable: LayoutSettingsStore.instance,
      builder: (context, _) => _calendar(context, LayoutSettingsStore.instance.settings, today),
    );
  }

  Widget _section(BuildContext context, {String? subtitle, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardSectionHeader(title: context.l10n.homeAgendaTitle, subtitle: subtitle),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }

  Widget _calendar(BuildContext context, LayoutSettings layout, HomeToday data) {
    final today = DateTime(now.year, now.month, now.day);
    final allPets = PetDemoStore.instance.list();
    final pet = filteredPet(allPets, _petFilter);
    final pets = pet == null ? allPets : [pet];
    List<ReminderEntry> shown(List<ReminderEntry> all) => pet == null
        ? all
        : [for (final reminder in all) if (reminderIsOfPet(reminder, pet)) reminder];
    final reminders = shown(data.open);

    return _section(
      context,
      subtitle: _summaryLine(context, reminders, pets, today, layout.weeksShown),
      child: HomeCard(
        key: const ValueKey('home-calendar'),
        padding: const EdgeInsets.all(AppSpacing.md),
        // The whole calendar is the entry point into the full reminders view:
        // no separate "Vedi tutti" link.
        onTap: () => widget.onOpenReminders(pet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showsPetFilter(allPets))
              PetFilterBar(
                pets: allPets,
                selected: pet?.id,
                onSelect: (id) => setState(() => _petFilter = id),
              ),
            _WeekStrip(
              reminders: reminders,
              pets: pets,
              weeksShown: layout.weeksShown,
              weekStartDay: layout.weekStartDay,
              today: today,
              onTapDay: (day, {required empty}) {
                final open = empty && !day.isBefore(today) ? widget.onAddOnDay : widget.onOpenDay;
                open?.call(day, pet);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _TodayPanel(
              reminders: shown(data.todayOpen),
              overdue: shown(data.overdue),
              birthdays: petsWithBirthdayOn(pets, today),
              onOpenReminder: widget.onOpenReminder,
            ),
          ],
        ),
      ),
    );
  }

  /// The activities from today over as many days as the strip shows (weeks x 7),
  /// each repeat of a repeating reminder counted on its own day. Courses are not
  /// counted: they are ongoing rather than "upcoming".
  String _summaryLine(BuildContext context, List<ReminderEntry> reminders, List<PetProfile> pets,
      DateTime today, int weeksShown) {
    final days = weeksShown * 7;
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      final day = addCalendarDays(today, offset);
      for (final reminder in reminders) {
        if (reminder.kind != EventKind.course && reminderActiveOnDay(reminder, day)) count++;
      }
    }
    return context.l10n.homeAgendaSummary(count, days);
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.reminders,
    required this.pets,
    required this.weeksShown,
    required this.weekStartDay,
    required this.today,
    required this.onTapDay,
  });

  /// `empty`: nothing falls on that day.
  final void Function(DateTime day, {required bool empty}) onTapDay;
  final List<ReminderEntry> reminders;
  final List<PetProfile> pets;
  final int weeksShown;
  final WeekStartDay weekStartDay;
  final DateTime today;

  /// One-letter weekday headers in the app language ("L M M G V S D" in
  /// Italian), Monday first.
  static List<String> _mondayFirstLabels() => appWeekdayHeaderLabels();

  static List<String> _sundayFirstLabels() {
    final monday = _mondayFirstLabels();
    return [monday.last, ...monday.sublist(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final labels = weekStartDay == WeekStartDay.monday
        ? _mondayFirstLabels()
        : _sundayFirstLabels();
    final days = homeCalendarDays(today, weeksShown, weekStartDay);

    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              homeCalendarMonthLabel(days, today: today),
              key: const ValueKey('home-calendar-month'),
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
        ),
        for (var week = 0; week < weeksShown; week++) ...[
          if (week != 0) const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  // The letters head the columns once; today is always in
                  // the first week, so its block has letter and number.
                  child: _chip(days[week * 7 + i], week == 0 ? labels[i] : ''),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _chip(DateTime day, String label) {
    final markers = activityMarkersForDay(reminders, pets, day);
    return HomeDayChip(
      day: day,
      label: label,
      isToday: isSameDay(day, today),
      isPast: day.isBefore(today),
      markers: markers,
      band: courseBandColorOnDay(reminders, pets, day),
      onTap: () => onTapDay(day, empty: markers.isEmpty),
    );
  }
}

/// One day of the home calendar strip. Public only so a test can pump it.
///
/// [markers] has one entry per activity; under the number, one dot in the
/// colour of each animal that has something that day (three at most). Today
/// is a solid accent block with paper text, in both themes.
@visibleForTesting
class HomeDayChip extends StatelessWidget {
  const HomeDayChip({
    super.key,
    required this.day,
    required this.label,
    required this.isToday,
    required this.markers,
    this.isPast = false,
    this.band,
    this.onTap,
  });

  /// The colour of a course running that day (a band under the mark).
  final Color? band;

  /// Opens that day, or a new reminder on it.
  final VoidCallback? onTap;

  final DateTime day;
  final String label;
  final bool isToday;
  final bool isPast;
  final List<DayMarker> markers;

  @override
  Widget build(BuildContext context) {
    final markSize = DayMark.sizeOf(context);
    final ink = isToday
        ? AppColors.surface
        : isPast
            ? AppColors.mutedText
            : AppColors.text;

    // Spoken as "19, 2 promemoria", not as the letter, the number and the
    // mark one by one.
    return Semantics(
      label: markers.isEmpty
          ? '${day.day}'
          : '${day.day}, ${context.l10n.remindersDayActivities(markers.length)}',
      excludeSemantics: true,
      button: onTap != null,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label.isNotEmpty)
              Text(
                label,
                maxLines: 1,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
            // The 1st says its month ("1 gen"), so a new month starts visibly.
            // Today: only the number sits on the accent, a low pill, so every
            // column keeps the same height.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: isToday
                  ? BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    )
                  : null,
              child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                day.day == 1 ? '1 ${DateFormat.MMM(appIntlLocale).format(day)}' : '${day.day}',
                maxLines: 1,
                style: AppTextStyles.bodySmall.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ),
            ),
            const SizedBox(height: 3),
            // The animal's initial in a ring of its colour (or how many, on a
            // busy day): told apart by the letter too, never by colour alone.
            SizedBox(
              height: markSize,
              child: markers.isEmpty ? null : DayMark(markers: markers),
            ),
            const SizedBox(height: 2),
            DayBand(color: band),
          ],
        ),
      ),
      ),
    );
  }
}

/// "Oggi" and its activities, the ones with a time in order of time.
class _TodayPanel extends StatelessWidget {
  const _TodayPanel({
    required this.reminders,
    required this.overdue,
    this.birthdays = const [],
    this.onOpenReminder,
  });

  final ValueChanged<ReminderEntry>? onOpenReminder;

  /// Animals whose birthday is today (no «Fatto»).
  final List<PetProfile> birthdays;

  final List<ReminderEntry> reminders;

  /// Earlier days still open, listed first.
  final List<ReminderEntry> overdue;

  /// More than these open with the calendar.
  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final ordered = List<ReminderEntry>.of(reminders)
      ..sort((a, b) => homeMinuteOfDay(a).compareTo(homeMinuteOfDay(b)));
    final rows = [
      for (final pet in birthdays)
        (reminder: _birthdayAsReminder(context, pet), late: false, birthday: true),
      for (final reminder in overdue) (reminder: reminder, late: true, birthday: false),
      for (final reminder in ordered) (reminder: reminder, late: false, birthday: false),
    ];
    final extra = math.max(0, rows.length - _shown);

    return Container(
      key: const ValueKey('home-today'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.remindersTodayCapitalized,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          if (rows.isEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.remindersNothingThisDay,
              style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
            ),
          ],
          for (final row in rows.take(_shown)) ...[
            const SizedBox(height: AppSpacing.xs),
            _TodayRow(
              reminder: row.reminder,
              late: row.late,
              onTap: row.birthday || onOpenReminder == null
                  ? null
                  : () => onOpenReminder!(row.reminder),
            ),
          ],
          if (extra > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '+$extra',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryStrong,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A birthday as a row of the «Oggi» list (title and animal, no time).
ReminderEntry _birthdayAsReminder(BuildContext context, PetProfile pet) => ReminderEntry(
      id: 'birthday-${pet.id}',
      petName: '',
      title: context.l10n.notificationsBirthdayTitle(pet.name),
      kind: EventKind.spot,
      dueAt: DateTime(2000),
    );

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.reminder, this.late = false, this.onTap});

  /// Opens the activity; null for a birthday, which has no page.
  final VoidCallback? onTap;

  final ReminderEntry reminder;

  /// From an earlier day and not done: marked «In ritardo».
  final bool late;

  @override
  Widget build(BuildContext context) {
    final time = late ? context.l10n.homeOverdueLabel : homeTimeLabel(reminder);
    final style = AppTextStyles.bodySmall.copyWith(fontSize: 13, color: AppColors.text);
    final timeStyle =
        late ? style.copyWith(color: AppColors.dangerStrong, fontWeight: FontWeight.w700) : style;
    final row = LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              [
                reminder.title,
                if (reminder.petName.trim().isNotEmpty) reminder.petName.trim(),
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (time.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            // A course with many doses: its times go on a second line instead
            // of squeezing the title out.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.4),
              child: Text(time, textAlign: TextAlign.end, style: timeStyle),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('home-today-${reminder.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Align(alignment: AlignmentDirectional.centerStart, heightFactor: 1, child: row),
          ),
        ),
      ),
    );
  }
}
