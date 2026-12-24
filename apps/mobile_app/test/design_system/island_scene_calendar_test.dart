import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/island/island_scene_calendar.dart';
import 'package:vet_app_mobile/design_system/tokens/scene_palettes.dart';

void main() {
  IslandScene on(int year, int month, int day, {String country = 'IT', bool holidays = true}) =>
      islandSceneFor(DateTime(year, month, day), countryCode: country, holidays: holidays);

  test('the north: base, winter, Christmas, New Year, at their first and last day', () {
    expect(on(2026, 11, 30), IslandScene.base);
    expect(on(2026, 12, 1), IslandScene.winter);
    expect(on(2026, 12, 7), IslandScene.winter);
    expect(on(2026, 12, 8), IslandScene.christmas);
    expect(on(2026, 12, 30), IslandScene.christmas);
    expect(on(2026, 12, 31), IslandScene.newYear);
    expect(on(2027, 1, 1), IslandScene.newYear);
    expect(on(2027, 1, 2), IslandScene.christmas);
    expect(on(2027, 1, 6), IslandScene.christmas);
    expect(on(2027, 1, 7), IslandScene.winter);
    expect(on(2027, 2, 28), IslandScene.winter);
    expect(on(2028, 2, 29), IslandScene.winter);
    expect(on(2027, 3, 1), IslandScene.base);
    expect(on(2027, 7, 15), IslandScene.base);
  });

  test('the hour of the day changes nothing', () {
    expect(islandSceneFor(DateTime(2026, 12, 31, 23, 59, 59), countryCode: 'IT'),
        IslandScene.newYear);
    expect(islandSceneFor(DateTime(2026, 12, 7, 23, 59, 59), countryCode: 'IT'),
        IslandScene.winter);
  });

  test('the south: seasons moved by six months, Christmas on the summer island', () {
    expect(on(2026, 12, 7, country: 'AU'), IslandScene.base);
    expect(on(2026, 12, 24, country: 'AU'), IslandScene.christmasInSummer);
    expect(on(2026, 12, 31, country: 'au'), IslandScene.newYear);
    expect(on(2027, 1, 7, country: 'AU'), IslandScene.base);
    expect(on(2027, 5, 31, country: 'AU'), IslandScene.base);
    expect(on(2027, 6, 1, country: 'AU'), IslandScene.winter);
    expect(on(2027, 7, 15, country: 'AU'), IslandScene.winter);
    expect(on(2027, 8, 31, country: 'AU'), IslandScene.winter);
    expect(on(2027, 9, 1, country: 'AU'), IslandScene.base);
  });

  test('holidays off: only the season is left', () {
    expect(on(2026, 12, 24, holidays: false), IslandScene.winter);
    expect(on(2026, 12, 31, holidays: false), IslandScene.winter);
    expect(on(2026, 12, 24, country: 'AU', holidays: false), IslandScene.base);
  });

  test('no day of any year is without a scene, in every country of the app', () {
    for (final country in ['IT', 'GB', 'US', 'AU', 'DE', 'FR', 'ES', 'CH', '']) {
      for (var day = DateTime(2027); day.year < 2029; day = DateTime(day.year, day.month, day.day + 1)) {
        final scene = islandSceneFor(day, countryCode: country);
        expect(ScenePalette.of(scene, dark: false)[SceneInk.sky], isNotNull);
      }
    }
  });
}
