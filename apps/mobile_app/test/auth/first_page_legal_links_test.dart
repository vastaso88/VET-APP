import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/auth_placeholder_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

void main() {
  setUpAll(loadBundledAppFonts);
  tearDown(() => AppLocaleHolder.current = const Locale('it'));

  for (final lang in ['it', 'en', 'de', 'fr', 'es']) {
    for (final size in const [Size(360, 640), Size(360, 740), Size(390, 844)]) {
      testWidgets('privacy and terms are in sight: $lang, $size', (tester) async {
        SharedPreferences.setMockInitialValues({});
        AppLocaleHolder.current = Locale(lang);
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1
          ..padding = const FakeViewPadding(top: 40, bottom: 24);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AuthPlaceholderPage(),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        final l10n = appL10n;
        for (final label in [l10n.authPrivacyPolicyLabel, l10n.authTermsOfServiceLabel]) {
          expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
