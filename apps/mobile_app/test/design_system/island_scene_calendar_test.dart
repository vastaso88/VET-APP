import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/island/island_scene_calendar.dart';
import 'package:vet_app_mobile/design_system/tokens/scene_palettes.dart';

/// Easter Sundays as printed on the calendars, not worked out here.
const _easters = {
  2027: (3, 28), 2028: (4, 16), 2029: (4, 1), 2030: (4, 21), 2031: (4, 13),
  2032: (3, 28), 2033: (4, 17), 2034: (4, 9), 2035: (3, 25),
};

/// The whole year written by hand: the first day of every stretch, up to the
/// day before the next one. Easter goes from its Thursday to the Tuesday after.
typedef _Table = List<((int, int), IslandScene)>;

_Table _north((int, int) thursday, (int, int) tuesday) => [
      ((1, 1), IslandScene.newYear),
      ((1, 2), IslandScene.christmas),
      ((1, 7), IslandScene.winter),
      ((3, 1), IslandScene.spring),
      (thursday, IslandScene.easter),
      (tuesday, IslandScene.spring),
      ((6, 1), IslandScene.base),
      ((9, 1), IslandScene.autumn),
      ((10, 25), IslandScene.halloween),
      ((11, 1), IslandScene.autumn),
      ((12, 1), IslandScene.winter),
      ((12, 8), IslandScene.christmas),
      ((12, 31), IslandScene.newYear),
    ];

_Table _south((int, int) thursday, (int, int) tuesday) => [
      ((1, 1), IslandScene.newYearInSummer),
      ((1, 2), IslandScene.christmasInSummer),
      ((1, 7), IslandScene.base),
      ((3, 1), IslandScene.autumn),
      (thursday, IslandScene.easterInAutumn),
      (tuesday, IslandScene.autumn),
      ((6, 1), IslandScene.winter),
      ((9, 1), IslandScene.spring),
      ((10, 25), IslandScene.halloweenInSpring),
      ((11, 1), IslandScene.spring),
      ((12, 1), IslandScene.base),
      ((12, 8), IslandScene.christmasInSummer),
      ((12, 31), IslandScene.newYearInSummer),
    ];

void main() {
  IslandScene on(int year, int month, int day, {String country = 'IT', bool holidays = true}) =>
      islandSceneFor(DateTime(year, month, day), countryCode: country, holidays: holidays);

  (int, int) from((int, int) sunday, int year, int days) {
    final day = DateTime(year, sunday.$1, sunday.$2 + days);
    return (day.month, day.day);
  }

  void everyDay(String country, _Table Function((int, int), (int, int)) table) {
    var days = 0;
    _easters.forEach((year, sunday) {
      final rows = table(from(sunday, year, -3), from(sunday, year, 2));
      for (var day = DateTime(year); day.year == year; day = DateTime(year, day.month, day.day + 1)) {
        final expected = rows
            .lastWhere((row) =>
                row.$1.$1 < day.month || (row.$1.$1 == day.month && row.$1.$2 <= day.day))
            .$2;
        // At noon: New Year begins then.
        final noon = DateTime(day.year, day.month, day.day, 12);
        expect(islandSceneFor(noon, countryCode: country), expected, reason: '$country $day');
        days++;
      }
    });
    // Nine years, two of them (2028 and 2032) with a 29 February.
    expect(days, 9 * 365 + 2);
  }

  test('every day from 2027 to 2035 in Italy', () => everyDay('IT', _north));

  test('every day from 2027 to 2035 in Australia', () => everyDay('AU', _south));

  test('Easter Sunday, 2027 to 2035', () {
    _easters.forEach((year, sunday) {
      expect(easterSunday(year), DateTime(year, sunday.$1, sunday.$2));
      expect(easterSunday(year).weekday, DateTime.sunday);
    });
    // The earliest and the latest there can be.
    expect(easterSunday(2285), DateTime(2285, 3, 22));
    expect(easterSunday(2038), DateTime(2038, 4, 25));
  });

  test('Easter goes from Thursday to Monday, also across two months', () {
    // 2027: 25 to 29 March. The clocks change on that Sunday.
    expect(on(2027, 3, 24), IslandScene.spring);
    expect(on(2027, 3, 25), IslandScene.easter);
    expect(on(2027, 3, 29), IslandScene.easter);
    expect(on(2027, 3, 30), IslandScene.spring);
    // 2029: 29 March to 2 April.
    expect(on(2029, 3, 28), IslandScene.spring);
    expect(on(2029, 3, 29), IslandScene.easter);
    expect(on(2029, 4, 2), IslandScene.easter);
    expect(on(2029, 4, 3), IslandScene.spring);
    expect(on(2029, 4, 1, country: 'AU'), IslandScene.easterInAutumn);
  });

  test('the last days of the months where a season ends', () {
    expect(on(2028, 2, 29), IslandScene.winter);
    expect(on(2028, 2, 29, country: 'AU'), IslandScene.base);
    expect(on(2027, 5, 31), IslandScene.spring);
    expect(on(2027, 5, 31, country: 'AU'), IslandScene.autumn);
    expect(on(2027, 8, 31), IslandScene.base);
    expect(on(2027, 8, 31, country: 'AU'), IslandScene.winter);
    expect(on(2027, 11, 30), IslandScene.autumn);
    expect(on(2027, 11, 30, country: 'AU'), IslandScene.spring);
  });

  test('a short holiday over a long one, a holiday over the season', () {
    expect(on(2026, 12, 30), IslandScene.christmas);
    expect(islandSceneFor(DateTime(2026, 12, 31, 12), countryCode: 'IT'), IslandScene.newYear);
    expect(on(2027, 1, 2), IslandScene.christmas);
    expect(on(2027, 10, 24), IslandScene.autumn);
    expect(on(2027, 10, 31), IslandScene.halloween);
  });

  test('New Year is from noon of the 31st to the end of the 1st (owner, 31 Dec)', () {
    IslandScene at(DateTime moment) => islandSceneFor(moment, countryCode: 'IT');
    expect(at(DateTime(2026, 12, 31, 11, 59, 59)), IslandScene.christmas);
    expect(at(DateTime(2026, 12, 31, 12)), IslandScene.newYear);
    expect(at(DateTime(2027, 1, 1)), IslandScene.newYear);
    expect(at(DateTime(2027, 1, 1, 23, 59, 59)), IslandScene.newYear);
    expect(at(DateTime(2027, 1, 2)), IslandScene.christmas);
  });

  test('on the other days the hour changes nothing', () {
    expect(islandSceneFor(DateTime(2026, 12, 31, 23, 59, 59), countryCode: 'IT'),
        IslandScene.newYear);
    expect(islandSceneFor(DateTime(2026, 12, 7, 23, 59, 59), countryCode: 'IT'),
        IslandScene.winter);
    expect(islandSceneFor(DateTime(2027, 3, 29, 23, 59, 59), countryCode: 'IT'),
        IslandScene.easter);
  });

  test('the country may be written small', () {
    expect(on(2027, 1, 1, country: 'au'), IslandScene.newYearInSummer);
  });

  test('holidays off: only the four seasons are left, all the year', () {
    for (final country in ['IT', 'AU']) {
      final seen = <IslandScene>{};
      for (var day = DateTime(2028); day.year == 2028; day = DateTime(2028, day.month, day.day + 1)) {
        seen.add(islandSceneFor(day, countryCode: country, holidays: false));
      }
      expect(seen, {IslandScene.base, IslandScene.spring, IslandScene.autumn, IslandScene.winter});
    }
    expect(on(2026, 12, 24, holidays: false), IslandScene.winter);
    expect(on(2026, 12, 24, country: 'AU', holidays: false), IslandScene.base);
    expect(on(2027, 3, 28, holidays: false), IslandScene.spring);
    expect(on(2027, 10, 31, holidays: false), IslandScene.autumn);
  });

  test('the countries of the app other than Australia follow the north', () {
    for (final country in ['GB', 'US', 'DE', 'AT', 'FR', 'BE', 'ES', 'CH', '']) {
      for (var day = DateTime(2027); day.year == 2027; day = DateTime(2027, day.month, day.day + 1)) {
        expect(islandSceneFor(day, countryCode: country), islandSceneFor(day, countryCode: 'IT'));
      }
    }
  });

  test('every scene is reached by some day', () {
    final seen = <IslandScene>{};
    for (var day = DateTime(2027); day.year == 2027; day = DateTime(2027, day.month, day.day + 1)) {
      for (final country in ['IT', 'AU']) {
        seen.add(islandSceneFor(day, countryCode: country));
      }
    }
    // The birthday is not a day of the calendar: it is the animals'.
    expect(seen, IslandScene.values.toSet()..remove(IslandScene.birthday));
  });

  test('on an animal\'s birthday the party, over every other holiday', () {
    for (final day in [DateTime(2027, 5, 9), DateTime(2026, 12, 25), DateTime(2027, 1, 1)]) {
      for (final country in ['IT', 'AU']) {
        expect(islandSceneFor(day, countryCode: country, birthday: true), IslandScene.birthday);
      }
    }
  });

  test('without the holiday backgrounds there is no birthday one either', () {
    expect(
      islandSceneFor(DateTime(2026, 12, 25), countryCode: 'IT', holidays: false, birthday: true),
      IslandScene.winter,
    );
  });
}
