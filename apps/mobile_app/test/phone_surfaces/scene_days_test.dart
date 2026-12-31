import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/island/island_scene_calendar.dart';
import 'package:vet_app_mobile/design_system/tokens/scene_palettes.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/island_pictures.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/scene_days.dart';

/// Reads the table as IslandScenes.sceneOn does in Kotlin.
String _sceneOn(String table, DateTime moment) {
  final now = '${isoDay(moment)}T${'${moment.hour}'.padLeft(2, '0')}';
  var scene = 'base';
  for (final row in table.split(',')) {
    final [from, name] = row.split(':');
    if (from.compareTo(now) > 0) break;
    scene = name;
  }
  return scene;
}

void main() {
  final from = DateTime(2026, 12, 24, 21, 30);

  test('every hour of the table is the scene the app shows on that day', () {
    for (final country in ['IT', 'GB', 'US', 'AU', 'AR']) {
      for (final holidays in [true, false]) {
        final table = sceneTable(from, countryCode: country, holidays: holidays);
        for (var index = 0; index < sceneTableDays; index++) {
          for (final hour in [0, 11, 12, 23]) {
            final day = DateTime(from.year, from.month, from.day + index, hour);
            final scene = islandSceneFor(day, countryCode: country, holidays: holidays);
            expect(_sceneOn(table, day), resourceName(scene), reason: '$country $holidays $day');
          }
        }
      }
    }
  });

  test('it only says dates and scenes, and where it ends', () {
    final table = sceneTable(from, countryCode: 'IT', holidays: true);
    expect(table, startsWith('2026-12-24:christmas,2026-12-31T12:new_year,2027-01-02:christmas,'));
    expect(table, matches(RegExp(r'^(\d{4}-\d{2}-\d{2}(T12)?:[a-z_]+,)+\d{4}-\d{2}-\d{2}:-$')));
  });

  test('without the holiday backgrounds there is no holiday, on the icon either', () {
    final table = sceneTable(from, countryCode: 'IT', holidays: false);
    expect(table, isNot(anyOf(contains('christmas'), contains('new_year'))));
  });

  test('a birthday is one day long, from midnight to midnight, and only with holidays on', () {
    bool isBirthday(DateTime day) => day.month == 1 && (day.day == 1 || day.day == 20);
    final table =
        sceneTable(from, countryCode: 'IT', holidays: true, isBirthday: isBirthday);
    expect(_sceneOn(table, DateTime(2026, 12, 31, 12)), 'new_year');
    expect(_sceneOn(table, DateTime(2027, 1, 1)), 'birthday');
    expect(_sceneOn(table, DateTime(2027, 1, 2)), 'christmas');
    expect(_sceneOn(table, DateTime(2027, 1, 19)), 'winter');
    expect(_sceneOn(table, DateTime(2027, 1, 20)), 'birthday');
    expect(_sceneOn(table, DateTime(2027, 1, 21)), 'winter');
    expect(sceneTable(from, countryCode: 'IT', holidays: false, isBirthday: isBirthday),
        isNot(contains('birthday')));
  });

  test('the hat of the icon: from 8 December to 6 January', () {
    // SeasonalIcon.iconFor (Kotlin) knows a holiday by the first word of its scene.
    bool hat(DateTime day) {
      final table = sceneTable(DateTime(2026, 11), countryCode: 'IT', holidays: true);
      return RegExp('^(christmas|new_year)').hasMatch(_sceneOn(table, day));
    }

    expect(hat(DateTime(2026, 12, 7)), isFalse);
    for (var index = 0; index < 30; index++) {
      expect(hat(DateTime(2026, 12, 8 + index)), isTrue, reason: '8 December + $index');
    }
    expect(hat(DateTime(2027, 1, 7)), isFalse);
  });

  test('a scene without pictures shows the neutral island', () {
    for (final scene in IslandScene.values) {
      final name = pictureSceneOf(scene);
      expect(pictureScenes, contains(name));
      expect(name, pictureScenes.contains(resourceName(scene)) ? resourceName(scene) : 'base');
    }
    expect(resourceName(IslandScene.christmasInSummer), 'christmas_in_summer');
  });
}
