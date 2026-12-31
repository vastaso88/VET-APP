import '../tokens/scene_palettes.dart';

/// Which landscape the app shows on a day: a table on the phone, no network, no
/// position. A short holiday wins over a long one, a holiday over the season;
/// the four seasons cover the whole year, so no date is without a landscape.
///
/// [birthday]: on that day one of the owner's animals has its own
/// (features/pets/application/birthday_scene.dart). From midnight to midnight it
/// wins over every other holiday, and like them it goes with [holidays] off.
///
/// Only the date and hour of the phone, the country the owner chose in the app and that
/// are read. The result stays on the phone: it is not sent, counted or logged.
IslandScene islandSceneFor(
  DateTime day, {
  required String countryCode,
  bool holidays = true,
  bool birthday = false,
}) {
  if (birthday && holidays) return IslandScene.birthday;
  final southern = _southern.contains(countryCode.toUpperCase());
  _Row? best;
  for (final row in _calendar) {
    if (row.holiday && !holidays) continue;
    // The seasons of the south are the same table moved by six months.
    if (!row.includes(day, southern && !row.holiday ? 6 : 0)) continue;
    if (best == null || row.rank > best.rank) best = row;
  }
  final scene = best?.scene ?? IslandScene.base;
  return southern ? _inTheSouth(scene) : scene;
}

/// In the south a holiday sits on the season of the place.
IslandScene _inTheSouth(IslandScene scene) => switch (scene) {
      IslandScene.christmas => IslandScene.christmasInSummer,
      IslandScene.newYear => IslandScene.newYearInSummer,
      IslandScene.easter => IslandScene.easterInAutumn,
      IslandScene.halloween => IslandScene.halloweenInSpring,
      _ => scene,
    };

/// Easter Sunday of the western calendar (Gauss's rule as Meeus wrote it, good
/// for every year).
DateTime easterSunday(int year) {
  final a = year % 19, b = year ~/ 100, c = year % 100;
  final moon = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
  final weekday = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - moon - c % 4) % 7;
  final late = (a + 11 * moon + 22 * weekday) ~/ 451;
  final at = moon + weekday - 7 * late + 114;
  return DateTime(year, at ~/ 31, at % 31 + 1);
}

/// Countries whose December is summer.
const _southern = {'AR', 'AU', 'BO', 'BR', 'CL', 'NZ', 'PE', 'PY', 'UY', 'ZA'};

/// A new row goes here, with its palette in scene_palettes.dart and its drawing
/// in island_landscape.dart. The neutral island is the summer.
const _calendar = <_Row>[
  _Days(IslandScene.spring, (3, 1), (5, 31), rank: 0),
  _Days(IslandScene.base, (6, 1), (8, 31), rank: 0),
  _Days(IslandScene.autumn, (9, 1), (11, 30), rank: 0),
  _Days(IslandScene.winter, (12, 1), (2, 29), rank: 0),
  _Days(IslandScene.christmas, (12, 8), (1, 6), rank: 1, holiday: true),
  // From noon of the 31st (owner, 31 Dec).
  _Days(IslandScene.newYear, (12, 31), (1, 1), fromHour: 12, rank: 2, holiday: true),
  _Days(IslandScene.halloween, (10, 25), (10, 31), rank: 2, holiday: true),
  _AroundEaster(IslandScene.easter, before: 3, after: 1, rank: 2),
];

/// When the scene may change along a day: at midnight and, for New Year, at noon.
const sceneHours = [0, 12];

/// Month and day in one number that keeps their order.
int _dayOfYear(int month, int day) => month * 100 + day;

sealed class _Row {
  const _Row(this.scene, {required this.rank, required this.holiday});

  final IslandScene scene;

  /// The higher one wins: season 0, long holiday 1, short holiday 2.
  final int rank;

  final bool holiday;

  bool includes(DateTime day, int monthsLater);
}

/// The same days every year.
class _Days extends _Row {
  const _Days(super.scene, this.from, this.to,
      {this.fromHour = 0, required super.rank, super.holiday = false});

  /// First and last day, as (month, day); across New Year when [to] comes first.
  final (int, int) from;
  final (int, int) to;

  /// The hour it begins at on its first day: one of [sceneHours].
  final int fromHour;

  @override
  bool includes(DateTime day, int monthsLater) {
    int moved((int, int) day) => _dayOfYear((day.$1 - 1 + monthsLater) % 12 + 1, day.$2);
    final today = _dayOfYear(day.month, day.day);
    final first = moved(from);
    if (today == first && day.hour < fromHour) return false;
    // A season closes with its month, however long: moved, it closes on the 31st.
    final last = monthsLater == 0 || to.$2 < 28 ? moved(to) : moved((to.$1, 31));
    return first <= last ? today >= first && today <= last : today >= first || today <= last;
  }
}

/// From some days before Easter Sunday to some days after: Thursday to Monday.
class _AroundEaster extends _Row {
  const _AroundEaster(super.scene, {required this.before, required this.after, required super.rank})
      : super(holiday: true);

  final int before;
  final int after;

  @override
  bool includes(DateTime day, int monthsLater) {
    // Days of the calendar, never hours: the clocks change in these weeks.
    final sunday = easterSunday(day.year);
    final first = DateTime(sunday.year, sunday.month, sunday.day - before);
    final last = DateTime(sunday.year, sunday.month, sunday.day + after);
    final today = _dayOfYear(day.month, day.day);
    return today >= _dayOfYear(first.month, first.day) && today <= _dayOfYear(last.month, last.day);
  }
}
