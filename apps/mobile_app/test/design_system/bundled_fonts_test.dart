import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/font_licenses.dart';
import 'package:vet_app_mobile/design_system/tokens/app_text_styles.dart';

/// The app's fonts travel inside the app. A font fetched while the app runs
/// sends the phone's address to the font host (build 47 start-up test: the
/// google_fonts package called Google for Figtree and Fraunces).

/// `family -> {weight: asset}` from the `fonts:` block of pubspec.yaml.
Map<String, Map<int, String>> _declaredFonts(String pubspec) {
  final fonts = <String, Map<int, String>>{};
  String? family;
  String? asset;
  var weight = 400;
  void commit() {
    final (f, a) = (family, asset);
    if (f != null && a != null) fonts[f]![weight] = a;
    asset = null;
    weight = 400;
  }

  for (final line in pubspec.split('\n')) {
    final familyMatch = RegExp(r'^\s*-\s*family:\s*(\S+)\s*$').firstMatch(line);
    final assetMatch = RegExp(r'^\s*-\s*asset:\s*(\S+)\s*$').firstMatch(line);
    final weightMatch = RegExp(r'^\s*weight:\s*(\d+)\s*$').firstMatch(line);
    if (familyMatch != null) {
      commit();
      family = familyMatch.group(1);
      fonts[family!] = {};
    } else if (assetMatch != null && family != null) {
      commit();
      asset = assetMatch.group(1);
    } else if (weightMatch != null && asset != null) {
      weight = int.parse(weightMatch.group(1)!);
    }
  }
  commit();
  return fonts;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('no package that downloads fonts while the app runs', () {
    final lock = File('pubspec.lock').readAsStringSync();
    for (final package in ['google_fonts']) {
      expect(pubspec.contains(package), isFalse, reason: '$package in pubspec.yaml');
      expect(lock.contains(package), isFalse, reason: '$package in pubspec.lock');
    }
  });

  test('no code path in lib/ fetches fonts', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      for (final pattern in [
        'package:google_fonts',
        'GoogleFonts',
        'PdfGoogleFonts',
        'fonts.gstatic.com',
        'fonts.googleapis.com',
      ]) {
        if (source.contains(pattern)) offenders.add('${entity.path}: $pattern');
      }
    }
    expect(offenders, isEmpty);
  });

  test('every family the text styles use is bundled, with real files', () {
    final declared = _declaredFonts(pubspec);
    final styles = [
      AppTextStyles.display,
      AppTextStyles.heading,
      AppTextStyles.title,
      AppTextStyles.body,
      AppTextStyles.bodySmall,
      AppTextStyles.caption,
      AppTextStyles.button,
    ];
    for (final style in styles) {
      final family = style.fontFamily;
      expect(declared.keys, contains(family));
      final weight = style.fontWeight!.value;
      expect(declared[family]!.keys, contains(weight), reason: '$family $weight');
      for (final fallback in style.fontFamilyFallback ?? const <String>[]) {
        expect(declared.keys, contains(fallback));
        expect(declared[fallback]!.keys, contains(weight), reason: '$fallback $weight');
      }
    }
    for (final faces in declared.values) {
      for (final asset in faces.values) {
        final file = File(asset);
        expect(file.existsSync(), isTrue, reason: asset);
        // A TrueType file, not an HTML error page saved under a .ttf name.
        expect(file.readAsBytesSync().take(4), [0, 1, 0, 0], reason: asset);
      }
    }
    // The weights the screens ask for (copyWith(fontWeight: ...)) have their own face.
    expect(declared['Figtree']!.keys, containsAll([400, 500, 600, 700, 800]));
  });

  test('serif headings have a bundled symbol fallback for route arrows', () {
    for (final style in [AppTextStyles.display, AppTextStyles.heading, AppTextStyles.title]) {
      expect(style.fontFamily, AppTextStyles.serif);
      expect(style.fontFamilyFallback, [AppTextStyles.sans]);
    }
  });

  test('the fonts licences are on the licences page', () async {
    registerFontLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    for (final family in fontLicenseAssets.keys) {
      final entry = entries.where((e) => e.packages.contains(family)).toList();
      expect(entry, isNotEmpty, reason: family);
      final text = entry.first.paragraphs.map((p) => p.text).join('\n');
      expect(text, contains('SIL Open Font License, Version 1.1'));
    }
    for (final asset in fontLicenseAssets.values) {
      expect(pubspec, contains('- $asset'));
    }
  });
}
