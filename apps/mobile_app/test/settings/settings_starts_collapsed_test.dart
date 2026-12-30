import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/features/language/presentation/widgets/language_settings_section.dart';
import 'package:vet_app_mobile/features/settings/presentation/widgets/collapsible_section.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  // An old build remembered the open section and reopened it (Lingua).
  setUp(() => SharedPreferences.setMockInitialValues({
        'vet_app.draft.settings.open_section': LanguageSettingsSection.sectionId,
      }));

  testWidgets('every section starts closed, Lingua included', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const SettingsPage(),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    final sections = tester.widgetList<CollapsibleSection>(find.byType(CollapsibleSection));
    expect(sections, isNotEmpty);
    expect(sections.where((s) => s.expanded), isEmpty);
  });
}
