import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The app's fonts travel inside the app (pubspec `fonts:`): nothing is
/// fetched from Google or anyone else while it runs. Both fonts and the local
/// Noto Color Emoji flag artwork use SIL Open Font License 1.1; their licence
/// texts are shown on the licences page.
///
/// Origin: github.com/google/fonts, `ofl/figtree/Figtree[wght].ttf` and
/// `ofl/fraunces/Fraunces[SOFT,WONK,opsz,wght].ttf` (26 Nov 2026). The static
/// faces in assets/fonts were cut from those variable files with fontTools'
/// instancer: Figtree at wght 400/500/600/700/800, Fraunces at wght 600,
/// opsz 14, SOFT 0, WONK 0. Neither licence declares a Reserved Font Name, so
/// the instances keep the names "Figtree" and "Fraunces".
const fontLicenseAssets = <String, String>{
  'Figtree': 'assets/fonts/figtree/OFL.txt',
  'Fraunces': 'assets/fonts/fraunces/OFL.txt',
  'Noto Color Emoji': 'assets/licences/noto_emoji/OFL.txt',
};

/// Adds the fonts' licences to [LicenseRegistry] (read lazily, only when the
/// licences page is opened).
void registerFontLicenses({AssetBundle? bundle}) {
  LicenseRegistry.addLicense(() async* {
    final assets = bundle ?? rootBundle;
    for (final entry in fontLicenseAssets.entries) {
      final text = await assets.loadString(entry.value);
      yield LicenseEntryWithLineBreaks([entry.key], text);
    }
  });
}
