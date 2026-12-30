import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/min_tap_target.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 2: at 320 and 360 px the name of a setting was cut by the
/// two choices beside it, and with large text it was not there at all.
void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeAllDates();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  testWidgets('Layout and Località: the name of a setting is whole, its choices on the screen',
      (tester) async {
    await onEveryPhone(tester, (width, where, locale) async {
      final l10n = lookupAppLocalizations(locale);
      for (final (section, title) in [
        (l10n.settingsSectionLayout, l10n.settingsLayoutWeekStartTitle),
        (l10n.settingsSectionLocation, l10n.settingsLocationReferenceTitle),
      ]) {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(phoneApp(const SettingsPage(), locale: locale));
        await tester.pump(const Duration(milliseconds: 300));
        if (find.text(title).evaluate().isEmpty) {
          final header = find.text(section).evaluate().isEmpty
              ? find.text(section.toUpperCase())
              : find.text(section);
          await tester.tap(header.first);
          await settle(tester);
        }
        expect(find.text(title), findsOneWidget, reason: where);
        expect(wordsNotWhole(tester, find.text(title)), isEmpty, reason: where);
        expect(tester.getSize(find.text(title)).width, greaterThan(40), reason: where);
        final choices = find.byType(MinTapTarget);
        for (var i = 0; i < choices.evaluate().length; i++) {
          expect(tester.getRect(choices.at(i)).right, lessThanOrEqualTo(width), reason: where);
          expect(wordsNotWhole(tester, choices.at(i)), isEmpty, reason: where);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
