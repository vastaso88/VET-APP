import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's own Figtree and Fraunces, the files the app bundles
/// (pubspec `fonts:`), so a test measures text with the phone's proportions and
/// not with the test font's squares. flutter_test does not load them by itself.
Future<void> loadBundledAppFonts() async {
  for (final (family, folder) in [('Figtree', 'figtree'), ('Fraunces', 'fraunces')]) {
    final faces = [
      for (final entity in Directory('assets/fonts/$folder').listSync())
        if (entity is File && entity.path.endsWith('.ttf')) entity,
    ];
    if (faces.isEmpty) fail('No bundled $family faces in assets/fonts/$folder.');
    final loader = FontLoader(family);
    for (final file in faces) {
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await loader.load();
  }
}
