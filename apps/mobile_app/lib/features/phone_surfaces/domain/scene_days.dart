import '../../../design_system/island/island_scene_calendar.dart';
import '../../../design_system/tokens/scene_palettes.dart';
import 'island_pictures.dart';

/// How far ahead the table goes: more than a year, for a phone whose app is not
/// opened. After its last day the widgets keep to the neutral island.
const sceneTableDays = 400;

/// The scene of each day from [from], for the parts of the phone that work while
/// the app is closed (widgets, icon): only the moments at which it changes, as
/// `2026-12-24:christmas,2026-12-31T12:new_year,...` (a day alone is from its
/// midnight), and at the end `-` on the first day it says nothing about.
///
/// The rules stay in [islandSceneFor] alone: Android reads this and has no
/// calendar of its own, so the two can never disagree. It holds dates and
/// scenes; [isBirthday] adds the days of the owner's animals, so it must say no
/// once the account has signed out.
String sceneTable(
  DateTime from, {
  required String countryCode,
  required bool holidays,
  bool Function(DateTime day)? isBirthday,
}) {
  final rows = <String>[];
  IslandScene? last;
  for (var index = 0; index < sceneTableDays; index++) {
    final day = DateTime(from.year, from.month, from.day + index);
    final birthday = isBirthday?.call(day) ?? false;
    for (final hour in sceneHours) {
      final scene = islandSceneFor(
        DateTime(day.year, day.month, day.day, hour),
        countryCode: countryCode,
        holidays: holidays,
        birthday: birthday,
      );
      if (scene == last) continue;
      last = scene;
      rows.add('${isoDay(day)}${hour == 0 ? '' : 'T$hour'}:${resourceName(scene)}');
    }
  }
  rows.add('${isoDay(DateTime(from.year, from.month, from.day + sceneTableDays))}:-');
  return rows.join(',');
}

/// `2026-12-24`: sorts as text in the order of the days.
String isoDay(DateTime day) => '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
