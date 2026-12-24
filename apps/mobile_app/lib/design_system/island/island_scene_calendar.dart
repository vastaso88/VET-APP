import '../tokens/scene_palettes.dart';

/// Which landscape the app shows on a day: a table on the phone, no network, no
/// position. A short holiday wins over a long one, a holiday over the season;
/// a day that is in no row gets the neutral island, so no date is without one.
///
/// Only the date of the phone and the country the owner chose in the app are
/// read. The result stays on the phone: it is not sent, counted or logged.
IslandScene islandSceneFor(DateTime day, {required String countryCode, bool holidays = true}) {
  final southern = _southern.contains(countryCode.toUpperCase());
  final today = _dayOfYear(day.month, day.day);
  _Row? best;
  for (final row in _calendar) {
    if (row.holiday && !holidays) continue;
    // The seasons of the south are the same table moved by six months.
    final shift = southern && !row.holiday ? 6 : 0;
    if (!row.includes(today, shift)) continue;
    if (best == null || row.rank > best.rank) best = row;
  }
  return switch (best?.scene) {
    null => IslandScene.base,
    // In the south the holiday sits on the season of the place.
    IslandScene.christmas when southern => IslandScene.christmasInSummer,
    final scene => scene,
  };
}

/// Countries whose December is summer.
const _southern = {'AR', 'AU', 'BO', 'BR', 'CL', 'NZ', 'PE', 'PY', 'UY', 'ZA'};

/// The rows to come (spring, autumn, Easter, Halloween) go here, with their
/// palette in scene_palettes.dart and their drawing in island_landscape.dart.
const _calendar = [
  _Row(IslandScene.winter, (12, 1), (2, 29), rank: 0),
  _Row(IslandScene.christmas, (12, 8), (1, 6), rank: 1, holiday: true),
  _Row(IslandScene.newYear, (12, 31), (1, 1), rank: 2, holiday: true),
];

/// Month and day in one number that keeps their order.
int _dayOfYear(int month, int day) => month * 100 + day;

class _Row {
  const _Row(this.scene, this.from, this.to, {required this.rank, this.holiday = false});

  final IslandScene scene;

  /// First and last day, as (month, day); across New Year when [to] comes first.
  final (int, int) from;
  final (int, int) to;

  /// The higher one wins: season 0, long holiday 1, short holiday 2.
  final int rank;

  final bool holiday;

  bool includes(int today, int monthsLater) {
    int moved((int, int) day) => _dayOfYear((day.$1 - 1 + monthsLater) % 12 + 1, day.$2);
    final first = moved(from);
    // February closes on the 29th: moved to August it closes on the 31st.
    final last = monthsLater == 0 || to.$2 < 28 ? moved(to) : moved((to.$1, 31));
    return first <= last ? today >= first && today <= last : today >= first || today <= last;
  }
}
