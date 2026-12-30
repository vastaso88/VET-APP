import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/regional_defaults.dart' show appCountryName;
import '../../../../shared/widgets/app_card.dart';
import '../../domain/event_entry.dart';
import '../../domain/official_calendars.dart';

/// «Dove trovare gli eventi»: the clubs' official calendars, each one a link
/// with the club's name in letters. Tapping opens the browser outside the app
/// ([onOpen]); the app itself never contacts these sites.
class OfficialCalendarsCard extends StatelessWidget {
  const OfficialCalendarsCard({
    super.key,
    required this.onOpen,
    required this.today,
    this.calendars = officialCalendars,
  });

  final Future<void> Function(Uri url) onOpen;

  /// A calendar whose address names a year that has passed is not shown.
  final DateTime today;
  final List<OfficialCalendar> calendars;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      key: const ValueKey('events-official-calendars'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.eventsCalendarsTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          for (final calendar in currentCalendars(calendars, today))
            _CalendarLink(calendar: calendar, onOpen: onOpen),
        ],
      ),
    );
  }
}

/// "Australia · Esposizione canina · Nazionale": where, which shows and, for a
/// club with two calendars, which one. The words are the app's own labels.
String officialCalendarDetails(OfficialCalendar calendar) {
  final l10n = appL10n;
  final code = calendar.countryCode;
  return [
    code == null ? EventLevel.international.label : (appCountryName(code) ?? code),
    eventTypeLabel(calendar.shows == OfficialCalendarShows.cats ? 'cat_show' : 'dog_show'),
    if (calendar.scope == OfficialCalendarScope.national) EventLevel.national.label,
    if (calendar.scope == OfficialCalendarScope.international) EventLevel.international.label,
    if (calendar.homeOnly) l10n.eventsCalendarsHomeOnly,
  ].join(' · ');
}

class _CalendarLink extends StatelessWidget {
  const _CalendarLink({required this.calendar, required this.onOpen});

  final OfficialCalendar calendar;
  final Future<void> Function(Uri url) onOpen;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onOpen(calendar.uri),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    calendar.name,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  Text(officialCalendarDetails(calendar), style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}
