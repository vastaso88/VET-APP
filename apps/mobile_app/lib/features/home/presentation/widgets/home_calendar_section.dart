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
            PetFilterBar(
              pets: allPets,
              selected: pet?.id,
              onSelect: (id) => setState(() => _petFilter = id),
            ),
          ],
          // Room for the face that rises over the block.
          SizedBox(height: isLowPhone(context) ? 17 : 20),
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

    final sameMonth = days.every((day) => day.month == today.month);
    return Column(
      children: [
        // The month is already in the sky; here only when the days shown run
        // into another one.
        if (!sameMonth)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm, bottom: AppSpacing.xs),
              child: Text(
                homeCalendarMonthLabel(days, today: today),
                key: const ValueKey('home-calendar-month'),
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 14,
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
/// [markers] has one entry per activity; under the number, the mark of the
/// day ([DayMark]). Today is the sun: a yellow disc with petrol numbers.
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
    final disc = math.min(MediaQuery.textScalerOf(context).scale(35), 48.0);
    final ink = isToday
        ? AppColors.ink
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label.isNotEmpty)
                Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    color: isToday ? AppColors.text : AppColors.mutedText,
                  ),
                ),
              // The 1st says its month ("1 gen"), so a new month starts visibly.
              Container(
                height: disc,
                constraints: BoxConstraints(maxWidth: disc),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration:
                    isToday ? BoxDecoration(color: AppColors.sun, shape: BoxShape.circle) : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    day.day == 1 ? '1 ${DateFormat.MMM(appIntlLocale).format(day)}' : '${day.day}',
                    maxLines: 1,
                    style: AppTextStyles.body.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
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
