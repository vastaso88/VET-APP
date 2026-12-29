import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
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
    this.showSchedule = true,
  });

  /// What there is, once read; null while nothing has been read yet (the
  /// loader) or the read failed ([failed]).
  final HomeToday? today;

  /// The read failed, with nothing to show.
  final bool failed;

  final DateTime now;
  final VoidCallback onRetry;
  final VoidCallback onOpenReminders;
  final bool showSchedule;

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
        if (today == null || LayoutSettingsStore.instance.settings.weeksShown > 1) ...[
          DashboardSectionHeader(title: context.l10n.homeAgendaTitle, subtitle: subtitle),
          const SizedBox(height: AppSpacing.md),
        ] else
          Semantics(label: [context.l10n.homeAgendaTitle, if(subtitle!=null) subtitle].join(', '), child: const SizedBox.shrink()),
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
      subtitle: _summaryLine(context, reminders, today),
      child: Material(
        key: const ValueKey('home-calendar'),
        color: AppColors.surface,
        child: InkWell(onTap:onOpenReminders,child:Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WeekStrip(
              reminders: reminders,
              pets: pets,
              weeksShown: layout.weeksShown,
              weekStartDay: layout.weekStartDay,
              today: today,
            ),
            if (showSchedule) ...[
              const SizedBox(height: AppSpacing.sm),
              _TodayPanel(reminders: data.todayOpen),
            ],
          ],
        )),
      ),
    );
  }

  /// Fixed 10-day window, deliberately independent of the "weeks shown"
  /// layout setting, which only governs the calendar strip above. Courses
  /// aren't counted here: they're ongoing rather than "upcoming".
  String _summaryLine(BuildContext context, List<ReminderEntry> reminders, DateTime today) {
    final endOfWindow = addCalendarDays(today, 10);

    final count = reminders.where((r) {
      if (r.kind == EventKind.course) return false;
      final d = DateTime(r.dueAt.year, r.dueAt.month, r.dueAt.day);
      return !d.isBefore(today) && !d.isAfter(endOfWindow);
    }).length;

    return context.l10n.homeAgendaSummary(count);
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.reminders,
    required this.pets,
    required this.weeksShown,
    required this.weekStartDay,
    required this.today,
  });

  final List<ReminderEntry> reminders;
  final List<PetProfile> pets;
  final int weeksShown;
  final WeekStartDay weekStartDay;
  final DateTime today;

  /// One-letter weekday headers in the app language ("L M M G V S D" in
  /// Italian), Monday first.
  static List<String> _mondayFirstLabels() => [
        for (final name in appShortWeekdaysMondayFirst()) _initial(name),
      ];

  static List<String> _sundayFirstLabels() {
    final monday = _mondayFirstLabels();
    return [monday.last, ...monday.sublist(0, 6)];
  }

  static String _initial(String name) =>
      name.isEmpty ? '' : String.fromCharCode(name.runes.first).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final labels = weekStartDay == WeekStartDay.monday
        ? _mondayFirstLabels()
        : _sundayFirstLabels();
    final days = homeCalendarDays(today, weeksShown, weekStartDay);

    return Column(
      children: [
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
  });

  final DateTime day;
  final String label;
  final bool isToday;
  final bool isPast;
  final List<DayMarker> markers;

  @override
  Widget build(BuildContext context) {
    final markSize = DayMark.sizeOf(context);
    final ink = isToday
        ? (AppColors.isDark ? AppColors.onPrimary : AppColors.surface)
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
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: isToday
            ? BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
              )
            : null,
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
                  color: isToday ? (AppColors.isDark ? AppColors.onPrimary : AppColors.surface) : null,
                ),
              ),
            Text(
              '${day.day}',
              maxLines: 1,
              style: AppTextStyles.bodySmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 3),
            // The animal's initial in a ring of its colour (or how many, on a
            // busy day): told apart by the letter too, never by colour alone.
            SizedBox(
              height: markSize,
              child: markers.isEmpty ? null : DayMark(markers: markers),
            ),
          ],
        ),
      ),
    );
  }
}

/// The atlas agenda is separate from the calendar strip on the daily page.
class HomeAgendaRows extends StatelessWidget {
  const HomeAgendaRows({super.key, required this.today, required this.onOpenReminder, required this.onOpenAll, this.excludeReminderId, this.dense = false});
  final HomeToday today;
  final ValueChanged<ReminderEntry> onOpenReminder;
  final VoidCallback onOpenAll;
  final String? excludeReminderId;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final showCompleted = today.todayOpen.isEmpty && today.completedToday.isNotEmpty;
    return _TodayPanel(
      reminders: showCompleted
          ? today.completedToday
          : today.todayOpen.where((r) => r.id != excludeReminderId).toList(),
      onOpenReminder: onOpenReminder,
      onOpenAll: onOpenAll,
      completed: showCompleted,
      dense: dense,
    );
  }
}

/// "Oggi" and its activities, the ones with a time in order of time.
class _TodayPanel extends StatelessWidget {
  const _TodayPanel({required this.reminders, this.onOpenReminder, this.onOpenAll, this.completed = false, this.dense = false});

  final bool completed;
  final bool dense;

  final List<ReminderEntry> reminders;
  final ValueChanged<ReminderEntry>? onOpenReminder;
  final VoidCallback? onOpenAll;

  /// More than these open with the calendar.
  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final ordered = List<ReminderEntry>.of(reminders)
      ..sort((a, b) => homeMinuteOfDay(a).compareTo(homeMinuteOfDay(b)));
    final extra = math.max(0, ordered.length - _shown);

    return Container(
      key: ValueKey(completed ? 'home-completed-list' : 'home-today'),
      padding: EdgeInsets.symmetric(vertical: dense ? 0 : 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (completed)
            Semantics(header: true, child: Text(context.l10n.homeTodayAllDone, style: AppTextStyles.heading))
          else if (onOpenReminder == null || ordered.isEmpty) Text(
            context.l10n.remindersTodayCapitalized,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          if (ordered.isEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.remindersNothingThisDay,
              style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
            ),
          ],
          for (final reminder in ordered.take(_shown)) ...[
            const SizedBox(height: AppSpacing.xs),
            if (onOpenReminder == null)
              _TodayRow(reminder: reminder)
            else
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onOpenReminder!(reminder),
                  child: Container(
                    constraints: BoxConstraints(minHeight: dense ? 48 : 60),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: _TodayRow(reminder: reminder, detailed: true, completed: completed),
                  ),
                ),
              ),
          ],
          if (extra > 0 && onOpenAll != null)
            TextButton(onPressed: onOpenAll, child: Text('+$extra'))
          else if (extra > 0) ...[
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

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.reminder, this.detailed = false, this.completed = false});

  final bool completed;

  final ReminderEntry reminder;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final time = homeTimeLabel(reminder);
    if(detailed) return Row(children:[if (completed) Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.check_rounded, color: AppColors.primary)) else CanvasArtwork(switch(reminder.effectiveCategory.key){'grooming'=>CanvasArt.brush,'other'=>CanvasArt.ball,_=>CanvasArt.med},size:42),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(reminder.title,style:AppTextStyles.body.copyWith(fontWeight:FontWeight.w700,color:AppColors.text)),Text([if(time.isNotEmpty)time,if(reminder.petName.trim().isNotEmpty)reminder.petName.trim()].join(' · '),style:AppTextStyles.bodySmall)])),Icon(Icons.chevron_right_rounded,size:18,color:AppColors.primary)]);
    final style = AppTextStyles.bodySmall.copyWith(fontSize: 13, color: AppColors.text);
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
              child: Text(time, textAlign: TextAlign.end, style: style),
            ),
          ],
        ],
      ),
    );
  }
}

