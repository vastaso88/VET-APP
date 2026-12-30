import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it'));

  Future<void> pump(WidgetTester tester, {String? chip}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: PetDetailPage(
        pet: PetProfile(
          id: 'dog', name: 'Thor', species: 'Cane', breed: 'Meticcio / incrocio',
          birthDateLabel: '14 mag 2020', sex: 'Maschio', weightLabel: '23 kg', medicalNote: '',
          healthBadge: '', nextVisitLabel: '', avatarEmoji: 'T', accentColor: Colors.white,
          identityColor: Colors.green, microchipNumber: chip,
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the page says in words what the animal opens', (tester) async {
    await pump(tester, chip: '380260000000000');
    expect(find.textContaining('Dati animale'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pet-header-hint')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PetDataPage), findsOneWidget);
  });

  testWidgets('a dog without a microchip is flagged on its page', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    final missing = appL10n.petsDataMicrochipMissing;
    expect(find.textContaining(missing), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Dati animale, $missing')), findsOneWidget);
    semantics.dispose();
  });
}
