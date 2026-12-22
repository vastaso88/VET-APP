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

/// "Dicembre 2026" (or "Dicembre 2026 – Gennaio 2027" when the strip crosses
/// a month), in the app language through intl, first letter capitalised.
@visibleForTesting
String homeCalendarMonthLabel(List<DateTime> days) {
  appDateFormat('d'); // Loads the locale's data when nothing did yet.
  String one(DateTime d) {
    final text = DateFormat.yMMMM(appIntlLocale).format(d);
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
/// there is today. The whole card opens the reminders.
///
/// The reminders are read once by Home ([HomeToday]) and shared with the header
/// and «Adesso»: this section never reads them on its own.
class HomeCalendarSection extends StatelessWidget {
  const HomeCalendarSection({
    super.key,
    required this.today,
    required this.failed,
    required this.now,
    required this.onRetry,
    required this.onOpenReminders,
    this.onOpenDay,
  });

  /// What there is, once read; null while nothing has been read yet (the
  /// loader) or the read failed ([failed]).
  final HomeToday? today;

  /// The read failed, with nothing to show.
  final bool failed;

  final DateTime now;
  final VoidCallback onRetry;
  final VoidCallback onOpenReminders;

  /// A tap on a day of the strip: Promemoria in calendar view on that day.
  final ValueChanged<DateTime>? onOpenDay;

  @override
  Widget build(BuildContext context) {
    final today = this.today;
    if (today == null && failed) {
      return _section(
        context,
        child: HomeSectionNotice(
          text: Text(context.l10n.remindersSyncErrorTitle, style: AppTextStyles.bodySmall),
          action: TextButton.icon(
            key: const ValueKey('home-calendar-retry'),
            onPressed: onRetry,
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
    final pets = PetDemoStore.instance.list();
    final reminders = data.open;

    return _section(
      context,
      subtitle: _summaryLine(context, reminders, pets, today, layout.weeksShown),
      child: HomeCard(
        key: const ValueKey('home-calendar'),
        padding: const EdgeInsets.all(AppSpacing.md),
        // The whole calendar is the entry point into the full reminders view:
        // no separate "Vedi tutti" link.
        onTap: onOpenReminders,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WeekStrip(
              reminders: reminders,
              pets: pets,
              weeksShown: layout.weeksShown,
              weekStartDay: layout.weekStartDay,
              today: today,
              onOpenDay: onOpenDay,
            ),
            const SizedBox(height: AppSpacing.sm),
            _TodayPanel(
              reminders: data.todayOpen,
              overdue: data.overdue,
              birthdays: petsWithBirthdayOn(pets, today),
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
    this.onOpenDay,
  });

  final ValueChanged<DateTime>? onOpenDay;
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
              homeCalendarMonthLabel(days),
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
                  child: HomeDayChip(
                    day: days[week * 7 + i],
                    // The letters head the columns once; today is always in
                    // the first week, so its block has letter and number.
                    label: week == 0 ? labels[i] : '',
                    isToday: isSameDay(days[week * 7 + i], today),
                    isPast: days[week * 7 + i].isBefore(today),
                    markers: activityMarkersForDay(reminders, pets, days[week * 7 + i]),
                    band: courseBandColorOnDay(reminders, pets, days[week * 7 + i]),
                    onTap: onOpenDay == null ? null : () => onOpenDay!(days[week * 7 + i]),
                  ),
                ),
            ],
          ),
        ],
      ],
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

  /// Opens that day in the reminders calendar.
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
  const _TodayPanel({required this.reminders, required this.overdue, this.birthdays = const []});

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
      for (final pet in birthdays) (reminder: _birthdayAsReminder(context, pet), late: false),
      for (final reminder in overdue) (reminder: reminder, late: true),
      for (final reminder in ordered) (reminder: reminder, late: false),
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
            _TodayRow(reminder: row.reminder, late: row.late),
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
  const _TodayRow({required this.reminder, this.late = false});

  final ReminderEntry reminder;

  /// From an earlier day and not done: marked «In ritardo».
  final bool late;

  @override
  Widget build(BuildContext context) {
    final time = late ? context.l10n.homeOverdueLabel : homeTimeLabel(reminder);
    final style = AppTextStyles.bodySmall.copyWith(fontSize: 13, color: AppColors.text);
    final timeStyle =
        late ? style.copyWith(color: AppColors.dangerStrong, fontWeight: FontWeight.w700) : style;
    return LayoutBuilder(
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
  }
}

