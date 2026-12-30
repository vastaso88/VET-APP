import '../../../shared/date/calendar_days.dart';
import 'history_event.dart';

/// The part of a pet's history to send: whole days, both ends included; a null end is
/// open. [all] is everything, what has no date included.
class HistoryPeriod {
  HistoryPeriod({DateTime? from, DateTime? to})
      : from = from == null ? null : dayOnly(from),
        to = to == null ? null : dayOnly(to);

  const HistoryPeriod.all()
      : from = null,
        to = null;

  factory HistoryPeriod.lastTwelveMonths(DateTime now) =>
      HistoryPeriod(from: DateTime(now.year - 1, now.month, now.day), to: now);

  factory HistoryPeriod.thisYear(DateTime now) =>
      HistoryPeriod(from: DateTime(now.year), to: now);

  final DateTime? from;
  final DateTime? to;

  bool get isAll => from == null && to == null;

  /// An entry counts on its day. An illness counts for as long as it lasted: one that
  /// began before and was still there is part of that period, and one under way with no
  /// starting date is never left out in silence.
  bool contains(HistoryEvent event) {
    if (isAll) return true;
    final condition = event.condition;
    if (condition == null) return event.date != null && _overlaps(event.date, event.date);
    final end = condition.ongoing ? null : condition.endedOn ?? condition.startedOn;
    if (!condition.ongoing && end == null) return false;
    return _overlaps(condition.startedOn, end);
  }

  bool _overlaps(DateTime? start, DateTime? end) =>
      (to == null || start == null || !dayOnly(start).isAfter(to!)) &&
      (from == null || end == null || !dayOnly(end).isBefore(from!));
}
