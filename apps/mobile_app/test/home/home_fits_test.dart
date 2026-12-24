import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

PetProfile _pet(String name) => PetProfile(
  id: name,
  name: name,
  species: 'Gatto',
  breed: '',
  birthDateLabel: '',
  sex: '',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: name[0],
  accentColor: PetDemoStore.optionForSpecies('Gatto').accentColor,
  identityColor: AppIdentityColors.coral,
);

final _luna = _pet('Luna');

class _Reminders extends RemindersRepository {
  @override
  Future<List<ReminderEntry>> loadActiveReminders() async => [
        for (final (index, title) in ['Antiparassitario', 'Spazzolata', 'Pesata'].indexed)
          ReminderEntry(
            id: '$index',
            petName: _luna.name,
            petId: _luna.id,
            title: title,
            kind: EventKind.spot,
            dueAt: DateTime(2026, 12, 24, 17 + index, 30),
          ),
      ];
}

class _NoNews implements PetNewsRepository {
  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => const [];
}

/// The week, the animals, three activities and «Chiedi a Quokka» are all there on a
/// common phone (411x890) without scrolling, as in the drawing.
void main() {
  setUpAll(() async {
    await loadBundledAppFonts();
    await initializeDateFormatting('it');
  });

  testWidgets('Home fits on a 411x890 phone', (tester) async {
    // Less what the shell keeps: the status bar (46) and the bar below (80).
    const height = 890.0 - 46 - 80;
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(411, height);
    addTearDown(tester.view.reset);
    final pets = PetDemoStore.instance..reset();
    pets
      ..debugOwnerId = (() => 'owner')
      ..debugFetchRows = ((_) async => [
            for (final pet in [_luna, _pet('Dante')]) pets.petToRow(pet, 'owner'),
          ]);
    addTearDown(() => pets
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset());
    await pets.ensureHydrated();

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const AppTextScaler(
              system: TextScaler.noScaling, appFactor: 411 / referenceScreenWidth),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: HomeDashboardPage(
          petNewsRepository: _NoNews(),
          remindersRepository: _Reminders(),
          clock: () => DateTime(2026, 12, 24, 15, 40),
        ),
      ),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Dante'), findsWidgets, reason: 'the filter of the animals is there');
    expect(find.byKey(const ValueKey('home-today-2')), findsOneWidget);
    final ask = tester.getRect(find.byKey(const ValueKey('home-ask-quokka')));
    expect(ask.bottom, lessThanOrEqualTo(height - 8), reason: 'whole, clear of the bar');
    expect(ask.height, greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byKey(const ValueKey('home-now-done'))).height,
        greaterThanOrEqualTo(48));
  });
}
