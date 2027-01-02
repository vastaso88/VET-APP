import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/date_formats.dart';
import '../../reminders/data/reminder_answers_store.dart';
import '../../reminders/domain/clock_time.dart';
import '../../reminders/domain/course_doses.dart';
import '../domain/history_event.dart';
import 'record_category_labels.dart';

/// What the Storico and its PDF say about one event, and its symbol: the same
/// icons as the category tiles.
extension HistoryEventLabels on HistoryEvent {
  IconData get icon => category?.icon ?? conditionIcon;

  /// "Vaccino", "Patologia"...
  String categoryLabel(AppLocalizations l10n) =>
      category?.singularLabel(l10n) ?? l10n.medCatConditionOne;

  /// The finer type of a visit, exam or therapy ("Analisi del sangue").
  String? subtypeLabel(AppLocalizations l10n) {
    final key = subtype;
    return key == null ? null : recordSubtypeLabel(l10n, key);
  }

  /// Of a day of a course, its doses: «08:00 fatta alle 08:05 · 20:00 non fatta».
  String dosesText(AppLocalizations l10n) {
    String clock(String time) {
      final at = parseClockTime(time);
      return at == null ? time : formatDisplayTime(at.hour, at.minute);
    }

    return [
      for (final (:time, :answer, :givenAt) in parseDosesMeta(record?.meta ?? ''))
        [
          if (time.isNotEmpty) clock(time),
          switch (answer) {
            DoseAnswer.given => l10n.dosesGivenAt(clock(givenAt)),
            DoseAnswer.notGiven => l10n.dosesNotGiven,
            _ => l10n.dosesUnknown,
          },
        ].join(': '),
    ].join(' · ');
  }

  /// The notes column: the owner's notes, and for an illness also whether it is
  /// still going on and the therapy.
  String notesText(AppLocalizations l10n) {
    final illness = condition;
    final parts = <String>[];
    if (illness != null) {
      final ended = illness.endedOn;
      parts.add(
        illness.ongoing
            ? l10n.medPdfConditionOngoing
            : ended == null
                ? l10n.medPdfConditionResolved
                : l10n
                    .medPdfConditionResolvedOn(formatAppDate(ended, 'd MMM y')),
      );
      final therapy = illness.therapy.trim();
      if (therapy.isNotEmpty) parts.add(l10n.medPdfConditionTherapy(therapy));
    }
    final doses = dosesText(l10n);
    if (doses.isNotEmpty) parts.add(doses);
    final own = notes.trim();
    if (own.isNotEmpty) parts.add(own);
    return parts.join(' · ');
  }
}

/// The symbol key of an event in the maps of rendered symbols.
String historySymbolKey(HistoryEvent event) =>
    event.category?.key ?? 'condition';
