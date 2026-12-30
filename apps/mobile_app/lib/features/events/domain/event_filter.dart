import '../../../shared/date/calendar_days.dart';
import 'event_entry.dart';

/// Finestra predefinita della sezione: da oggi ai prossimi 30 giorni.
const int defaultEventWindowDays = 30;

/// The periods offered at one tap, and the dates picked in the calendar.
enum EventPeriod { next30Days, today, weekend, month, custom }

/// First and last day (included) of [period] seen from [today]; null for the
/// dates picked by hand. The weekend is the one under way on Saturday and
/// Sunday, the coming one on the other days; the month goes to its last day.
({DateTime from, DateTime to})? eventPeriodDays(EventPeriod period, DateTime today) {
  final day = dayOnly(today);
  DateTime plus(int days) => DateTime(day.year, day.month, day.day + days);
  return switch (period) {
    EventPeriod.next30Days => (from: day, to: plus(defaultEventWindowDays)),
    EventPeriod.today => (from: day, to: day),
    EventPeriod.weekend => day.weekday == DateTime.sunday
        ? (from: day, to: day)
        : (from: plus(DateTime.saturday - day.weekday), to: plus(DateTime.sunday - day.weekday)),
    EventPeriod.month => (from: day, to: DateTime(day.year, day.month + 1, 0)),
    EventPeriod.custom => null,
  };
}

/// Filtri scelti dall'utente. `from`/`to` sono giorni inclusi. Regione e tipo
/// sono opzionali (null = tutti).
class EventFilter {
  const EventFilter({required this.from, required this.to, this.region, this.eventType});

  /// "Nei prossimi 30 giorni", contati da [today] (oggi incluso).
  factory EventFilter.defaultWindow(DateTime today) {
    final start = dayOnly(today);
    // Calendar arithmetic, not `start.add(Duration(days: 30))`: adding 30 x
    // 24h across a clock change (end of October) lands at 23:00 of the
    // previous day and the window would end a day early.
    return EventFilter(
      from: start,
      to: DateTime(start.year, start.month, start.day + defaultEventWindowDays),
    );
  }

  final DateTime from;
  final DateTime to;
  final String? region;
  final String? eventType;

  /// True se [from]/[to] sono ancora la finestra predefinita calcolata da
  /// [today] (serve a scegliere il testo dello stato vuoto).
  bool isDefaultWindow(DateTime today) {
    final reference = EventFilter.defaultWindow(today);
    return from == reference.from && to == reference.to;
  }

  bool get hasExtraFilters => region != null || eventType != null;

  EventFilter copyWith({
    DateTime? from,
    DateTime? to,
    String? region,
    String? eventType,
    bool clearRegion = false,
    bool clearEventType = false,
  }) {
    return EventFilter(
      from: from ?? this.from,
      to: to ?? this.to,
      region: clearRegion ? null : (region ?? this.region),
      eventType: clearEventType ? null : (eventType ?? this.eventType),
    );
  }
}

/// The events the owner of [country] (ISO alpha-2) may see: those of the
/// country and, of the others, the international ones and those the server
/// marked as just over the border. Nothing else, not even when the own country
/// has none: the list stays empty and says so.
List<EventEntry> filterEventsByCountry(List<EventEntry> events, String country) {
  final code = country.toUpperCase();
  return events
      .where((event) =>
          event.country.toUpperCase() == code ||
          event.level == EventLevel.international ||
          event.nearBorder)
      .toList();
}

/// Un evento cade nella finestra se i due intervalli di giorni si
/// sovrappongono (un evento già iniziato e ancora in corso conta).
bool eventOverlapsWindow(EventEntry event, DateTime from, DateTime to) {
  return !dayOnly(event.endsOn).isBefore(dayOnly(from)) &&
      !dayOnly(event.startsOn).isAfter(dayOnly(to));
}

/// Solo la parte di finestra (date): usata sia dal repository che dai test.
List<EventEntry> filterEventsByWindow(List<EventEntry> events, EventFilter filter) {
  return events.where((event) => eventOverlapsWindow(event, filter.from, filter.to)).toList();
}

/// Finestra + regione + tipo, ordinato per data di inizio, poi titolo.
List<EventEntry> applyEventFilter(List<EventEntry> events, EventFilter filter) {
  final filtered = filterEventsByWindow(events, filter).where((event) {
    if (filter.region != null && event.region != filter.region) return false;
    if (filter.eventType != null && event.eventType != filter.eventType) return false;
    return true;
  }).toList();

  filtered.sort((a, b) {
    final byDate = a.startsOn.compareTo(b.startsOn);
    return byDate != 0 ? byDate : a.title.compareTo(b.title);
  });
  return filtered;
}

/// Regioni presenti nell'elenco (già filtrato per date): offrire solo scelte
/// che danno risultati, ordinate alfabeticamente.
List<String> availableRegions(List<EventEntry> events) {
  final regions = {
    for (final event in events)
      if (event.region != null && event.region!.trim().isNotEmpty) event.region!,
  }.toList()
    ..sort();
  return regions;
}

/// Tipi presenti nell'elenco (codici), ordinati per etichetta italiana.
List<String> availableEventTypes(List<EventEntry> events) {
  final types = {for (final event in events) event.eventType}.toList()
    ..sort((a, b) => eventTypeLabel(a).compareTo(eventTypeLabel(b)));
  return types;
}
