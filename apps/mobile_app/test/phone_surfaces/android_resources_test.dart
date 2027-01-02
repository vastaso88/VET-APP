import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/features/phone_surfaces/data/phone_surfaces_sync.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/island_pictures.dart';

const _app = 'android/app/src';
const _res = '$_app/main/res';
const _parts = ['head', 'today_back', 'today_front', 'strip'];
const _inks = ['accent', 'quiet', 'on_sky', 'sun', 'halo', 'crater'];

String _read(String path) => File(path).readAsStringSync();

/// The colours of a values folder, by name.
Map<String, int> _colors(String folder) => {
      for (final file in ['colors.xml', 'isola_scenes.xml'])
        for (final match in RegExp('<color name="([a-z_]+)">#([0-9A-F]{6})<')
            .allMatches(_read('$_res/$folder/$file')))
          match[1]!: int.parse(match[2]!, radix: 16),
    };

double _luminance(int color) {
  double channel(int shift) {
    final value = (color >> shift & 0xFF) / 255;
    return value <= 0.04045 ? value / 12.92 : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
}

double _contrast(int a, int b) {
  final [low, high] = [_luminance(a), _luminance(b)]..sort();
  return (high + 0.05) / (low + 0.05);
}

void main() {
  test('each scene in the list has all its pictures and colours, day and night', () {
    for (final scene in pictureScenes) {
      for (final folder in ['drawable-nodpi', 'drawable-night-nodpi']) {
        for (final part in _parts) {
          final file = File('$_res/$folder/isola_${part}_$scene.png');
          expect(file.existsSync(), isTrue, reason: file.path);
        }
      }
      for (final folder in ['values', 'values-night']) {
        for (final ink in _inks) {
          expect(_colors(folder), contains('isola_${ink}_$scene'), reason: folder);
        }
        expect(_read('$_res/$folder/isola_scenes.xml'), contains('"isola_night_$scene"'));
      }
      for (final what in ['accent', 'quiet']) {
        expect(File('$_res/drawable/isola_button_${what}_$scene.xml').existsSync(), isTrue);
      }
    }
  });

  test('«Oggi» among the widgets of the phone has the whole landscape', () {
    expect(_read('$_res/layout/today_widget.xml'), contains('@drawable/isola_today_preview"'));
    expect(_read('$_res/layout/today_widget_side.xml'), contains('@drawable/isola_today_preview"'));
    final preview = _read('$_res/drawable/isola_today_preview.xml');
    expect(preview, contains('@drawable/isola_today_back_base"'));
    expect(preview, contains('@drawable/isola_today_front_base"'));
  });

  test('every animal has its drawn figure', () {
    for (final figure in AnimalFigure.values) {
      for (final folder in ['drawable-nodpi', 'drawable-night-nodpi']) {
        expect(File('$_res/$folder/${facePictureOf(figure)}.png').existsSync(), isTrue,
            reason: '$folder $figure');
      }
    }
  });

  test('what is written and drawn on the widgets can be read, day and night', () {
    final day = _colors('values');
    for (final colors in [day, {...day, ..._colors('values-night')}]) {
      final ground = colors['isola_ground']!;
      expect(_contrast(colors['isola_text']!, ground), greaterThan(4.5));
      expect(_contrast(colors['isola_text_soft']!, ground), greaterThan(4.5));
      expect(_contrast(colors['isola_late']!, ground), greaterThan(4.5));
      for (final scene in pictureScenes) {
        expect(_contrast(colors['isola_petrol']!, colors['isola_accent_$scene']!), greaterThan(3),
            reason: 'accent of $scene');
        expect(_contrast(colors['isola_text']!, colors['isola_quiet_$scene']!), greaterThan(3),
            reason: 'quiet of $scene');
      }
    }
  });

  test('the names Dart and Android share are the same on both sides', () {
    const kotlin = '$_app/main/kotlin/com/vetapp/vetapp';
    expect(_read('$kotlin/IslandScenes.kt'), contains('"$sceneTableKey"'));
    expect(_read('$kotlin/TodayWidgetPlan.kt'), contains('"$todayPlanKey"'));
    final manifest = _read('$_app/main/AndroidManifest.xml');
    for (final provider in phoneWidgetProviders) {
      final name = provider.split('.').last;
      expect(manifest, contains('android:name=".$name"'));
      expect(File('$kotlin/$name.kt').existsSync(), isTrue);
    }
    // Looked up by name: a release build must not throw them away.
    final keep = _read('$_res/raw/keep.xml');
    for (final kept in ['@drawable/*', '@mipmap/*', '@color/isola_*', '@bool/isola_*']) {
      expect(keep, contains(kept));
    }
  });

  test('the texts of the widgets are in the five languages', () {
    Set<String> names(String folder) => {
          for (final match
              in RegExp('<string name="([a-z_]+)">[^<]+<').allMatches(_read('$_res/$folder/strings.xml')))
            match[1]!,
        };
    final italian = names('values');
    expect(italian, contains('today_widget_nothing'));
    for (final language in ['it', 'en', 'es', 'de', 'fr']) {
      expect(names('values-$language'), italian, reason: language);
    }
  });

  group('the icon of the holidays', () {
    final seasonal = _read('$_app/seasonal/AndroidManifest.xml');
    final aliases = [
      for (final match in RegExp('<activity-alias.*?</activity-alias>', dotAll: true)
          .allMatches(seasonal))
        match[0]!,
    ];
    String attribute(String alias, String name) =>
        RegExp('android:$name="([^"]*)"').firstMatch(alias)![1]!;

    test('a new install has one icon, the usual one', () {
      final on = [for (final alias in aliases) if (attribute(alias, 'enabled') == 'true') alias];
      expect(attribute(on.single, 'name'), 'com.vetapp.vetapp.IconEveryDay');
      expect(attribute(on.single, 'icon'), '@mipmap/ic_launcher');
    });

    test('each opens the app as MainActivity does', () {
      final kotlin = _read('$_app/main/kotlin/com/vetapp/vetapp/SeasonalIcon.kt');
      expect(aliases, hasLength(5));
      for (final alias in aliases) {
        expect(kotlin, contains('"${attribute(alias, 'name').split('.').last}"'));
        expect(attribute(alias, 'targetActivity'), 'com.vetapp.vetapp.MainActivity');
        expect(attribute(alias, 'exported'), 'true');
        expect(alias, contains('android.intent.category.LAUNCHER'));
        expect(alias, contains('io.flutter.embedding.android.NormalTheme'));
        expect(
          alias,
          matches(RegExp(r'"flutter_deeplinking_enabled"\s+android:value="false"')),
        );
        final icon = attribute(alias, 'icon').split('/').last;
        for (final folder in ['mipmap-anydpi-v26', 'mipmap-anydpi']) {
          expect(
            ['main', 'seasonal']
                .any((source) => File('$_app/$source/res/$folder/$icon.xml').existsSync()),
            isTrue,
            reason: '$folder/$icon',
          );
        }
      }
    });

    test('each flavor has its drawings; only the francesco one has the badge', () {
      for (final icon in ['christmas', 'easter', 'halloween', 'party']) {
        String art(String flavor) =>
            _read('$_app/$flavor/res/drawable/ic_launcher_foreground_$icon.xml');
        expect(art('francesco'), contains('#2F7DD1'));
        expect(art('prod'), isNot(contains('#2F7DD1')));
        expect(art('prod'), contains('@drawable/ic_launcher_art'));
      }
    });

    test('in prod and francesco, where the activity has no launcher entry', () {
      final gradle = _read('$_app/../build.gradle.kts');
      final main = _read('$_app/main/AndroidManifest.xml');
      expect(main, contains(r'<category android:name="${mainActivityCategory}"/>'));
      expect(main, isNot(contains('<activity-alias')));
      expect(main, isNot(contains('category.LAUNCHER')));
      expect(File('$_app/roberto/AndroidManifest.xml').existsSync(), isFalse);
      expect(File('$_app/prod/AndroidManifest.xml').existsSync(), isFalse);
      String flavor(String name) => gradle.substring(gradle.indexOf('create("$name")')).split('}').first;
      expect(flavor('francesco'), contains('android.intent.category.INFO'));
      expect(flavor('prod'), contains('android.intent.category.INFO'));
      expect(gradle, contains('listOf("prod", "francesco")'));
      expect(flavor('roberto'), isNot(contains('mainActivityCategory')));
      expect(
        RegExp(r'defaultConfig \{.*?\n    \}', dotAll: true).firstMatch(gradle)![0],
        contains('["mainActivityCategory"] = "android.intent.category.LAUNCHER"'),
      );
    });
  });
}
