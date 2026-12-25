import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/responsive.dart';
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
import '../../../reminders/presentation/widgets/kind_sign.dart';
import '../../../reminders/presentation/widgets/pet_filter_bar.dart';
import '../../../settings/data/layout_settings_store.dart';
import '../../application/home_today.dart';
import 'home_surface.dart';
import 'home_today_block.dart';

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

/// The coming days, whose day each activity is, and what there is today, for
/// all the animals or one. A tap on the calendar opens the reminders, on a day
/// that day, on an activity the activity.
///
/// The reminders are read once by Home ([HomeToday]) and shared with the header:
/// this section never reads them on its own.
class HomeCalendarSection extends StatefulWidget {
  const HomeCalendarSection({
    super.key,
    required this.todayOf,
    required this.failed,
    required this.now,
    required this.onRetry,
    required this.onDone,
    required this.onOpenReminders,
    this.onOpenDay,
    this.onAddOnDay,
    this.onOpenReminder,
  });

  /// What there is for an animal, or for all of them, once read; null while
  /// nothing has been read yet (the loader) or the read failed ([failed]).
  final HomeToday Function(PetProfile? pet)? todayOf;

  /// The read failed, with nothing to show.
  final bool failed;

  final DateTime now;
  final VoidCallback onRetry;

  /// "Fatto?" for an activity of today.
  final ValueChanged<ReminderEntry> onDone;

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
    final todayOf = widget.todayOf;
    if (todayOf == null && widget.failed) {
      return HomeSectionNotice(
        text: Text(context.l10n.remindersSyncErrorTitle, style: AppTextStyles.bodySmall),
        action: TextButton.icon(
          key: const ValueKey('home-calendar-retry'),
          onPressed: widget.onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(context.l10n.commonRetry),
        ),
      );
    }
    // The loader only while there is nothing to show yet: a reload keeps the
    // previous calendar on screen.
    if (todayOf == null) return const HomeSectionLoader();
    return ListenableBuilder(
      listenable: LayoutSettingsStore.instance,
      builder: (context, _) => _calendar(context, LayoutSettingsStore.instance.settings, todayOf),
    );
  }

  Widget _calendar(
      BuildContext context, LayoutSettings layout, HomeToday Function(PetProfile?) todayOf) {
    final today = DateTime(now.year, now.month, now.day);
    final allPets = PetDemoStore.instance.list();
    final pet = filteredPet(allPets, _petFilter);
    final pets = pet == null ? allPets : [pet];
    final data = todayOf(pet);

    // The whole calendar is the entry point into the full reminders view: no
    // separate "Vedi tutti" link.
    return GestureDetector(
      key: const ValueKey('home-calendar'),
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onOpenReminders(pet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WeekStrip(
            reminders: data.open,
            pets: pets,
            weeksShown: layout.weeksShown,
            weekStartDay: layout.weekStartDay,
            today: today,
            onTapDay: (day, {required empty}) {
              final open = empty && !day.isBefore(today) ? widget.onAddOnDay : widget.onOpenDay;
              open?.call(day, pet);
            },
          ),
          if (showsPetFilter(allPets)) ...[
            const SizedBox(height: 6),
            PetFilterBar(
              pets: allPets,
              selected: pet?.id,
              onSelect: (id) => setState(() => _petFilter = id),
            ),
          ],
          // Room for the face that rises over the block.
          SizedBox(height: isLowPhone(context) ? 16 : 20),
          HomeTodayBlock(
            today: data,
            pets: pets,
            now: now,
            birthdays: petsWithBirthdayOn(pets, today),
            onDone: widget.onDone,
            onOpenReminder: widget.onOpenReminder,
          ),
        ],
      ),
    );
  }
}

/// The days in their own frame: the letters of the week on a tinted head, a line
/// between a week and the next, the key of the signs at the foot. The edge is what
/// tells it from the page however many weeks it holds.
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

  static const _edge = 1.5;

  @override
  Widget build(BuildContext context) {
    final days = homeCalendarDays(today, weeksShown, weekStartDay);
    final shown = [
      for (var i = 0; i < days.length; i += 7)
        ...calendarWeek(reminders, pets, days.sublist(i, i + 7)),
    ];
    return Material(
      key: const ValueKey('home-calendar-frame'),
      color: AppColors.surfaceElevated,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.large),
        side: BorderSide(color: AppColors.borderStrong, width: _edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(days),
          for (var week = 0; week < weeksShown; week++) ...[
            if (week != 0) Divider(height: 1, thickness: 1, color: AppColors.border),
            CalendarWeekRow(
              week: shown.sublist(week * 7, week * 7 + 7),
              cells: [for (var i = week * 7; i < week * 7 + 7; i++) _chip(days[i], shown[i])],
              bottom: HomeDayChip._bottom,
            ),
          ],
          if (ReminderKindLegend.isUseful(shown)) ...[
            // One week keeps the key close: Home has to stay whole on a low phone.
            if (weeksShown > 1) Divider(height: 1, thickness: 1, color: AppColors.border),
            Padding(
              padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg, weeksShown > 1 ? 6 : 0, AppSpacing.lg, weeksShown > 1 ? 8 : 5),
              child: const ReminderKindLegend(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _head(List<DateTime> days) {
    final labels =
        weekStartDay == WeekStartDay.monday ? _mondayFirstLabels() : _sundayFirstLabels();
    // The month is already in the sky: here when the days run into another one, or
    // are so many that the sky is far.
    final sameMonth = days.every((day) => day.month == today.month);
    return ColoredBox(
      color: AppColors.secondarySoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          children: [
            if (weeksShown > 1 || !sameMonth)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 5, AppSpacing.lg, 2),
                child: Text(
                  homeCalendarMonthLabel(days, today: today),
                  key: const ValueKey('home-calendar-month'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.display.copyWith(fontSize: 18, height: 1.2),
                ),
              ),
            // Each day says its own number: the letters are not read one by one.
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final (i, label) in labels.indexed)
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight:
                              isSameDay(days[i], today) ? FontWeight.w800 : FontWeight.w600,
                          color: isSameDay(days[i], today)
                              ? AppColors.text
                              : AppColors.secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(DateTime day, CalendarDay shown) => HomeDayChip(
        day: day,
        isToday: isSameDay(day, today),
        isPast: day.isBefore(today),
        shown: shown,
        onTap: () => onTapDay(day, empty: shown.markers.isEmpty),
      );
}

/// One day of the home calendar. Public only so a test can pump it.
///
/// Under the number, the signs of its activities ([CalendarDaySigns]). Today is
/// the sun: a yellow disc with petrol numbers.
@visibleForTesting
class HomeDayChip extends StatelessWidget {
  const HomeDayChip({
    super.key,
    required this.day,
    required this.isToday,
    required this.shown,
    this.isPast = false,
    this.onTap,
  });

  /// Opens that day, or a new reminder on it.
  final VoidCallback? onTap;

  final DateTime day;
  final bool isToday;
  final bool isPast;

  /// Its activities.
  final CalendarDay shown;

  /// Air under the signs.
  static const _bottom = 4.0;

  @override
  Widget build(BuildContext context) {
    final disc = math.min(MediaQuery.textScalerOf(context).scale(33), 48.0);
    final ink = isToday
        ? AppColors.ink
        : isPast
            ? AppColors.mutedText
            : AppColors.text;

    // Spoken as "19, 2 promemoria: Evento Luna, Ciclo Dante", not as the number
    // and the signs one by one.
    return Semantics(
      label: calendarDaySpoken(context.l10n, day, shown.markers),
      excludeSemantics: true,
      button: onTap != null,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 2, bottom: _bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The 1st says its month ("1 gen"), so a new month starts visibly.
              Container(
                height: disc,
                constraints: BoxConstraints(maxWidth: isToday ? disc : double.infinity),
                // A large number stays clear of the next one and of the frame.
                padding: EdgeInsets.symmetric(horizontal: isToday ? 3 : 5),
                alignment: Alignment.center,
                decoration:
                    isToday ? BoxDecoration(color: AppColors.sun, shape: BoxShape.circle) : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    day.day == 1 ? '1 ${DateFormat.MMM(appIntlLocale).format(day)}' : '${day.day}',
                    // As large as fits every day of a narrow phone: all of one size.
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.45),
                    maxLines: 1,
                    style: AppTextStyles.body.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      fontSize: day.day == 1 && !isToday ? 15 : 17,
                      height: 1.2,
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
    );
  }
}
