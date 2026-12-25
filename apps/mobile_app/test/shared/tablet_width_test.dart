import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/features/account/presentation/pages/change_password_page.dart';
import 'package:vet_app_mobile/features/billing/presentation/pages/paywall_page.dart';
import 'package:vet_app_mobile/features/events/presentation/pages/submit_event_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/create_listing_page.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/medical_record_upload_page.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pages/pet_condition_form_page.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_edit_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pets_list_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_collapsing_header.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/page_header.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 10: on a tablet fields and buttons were as wide as the
/// screen. One rule for every page (ContentWidth): 600 at most, in the middle. The header
/// keeps the whole width, and nothing changes on a phone.
void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
  });

  final pages = <String, Widget Function()>{
    'nuovo promemoria': () => const ReminderCreatePage(petName: 'Moka'),
    'nuovo animale': () => const PetCreatePage(),
    'modifica animale': () => PetEditPage(pet: samplePets.first),
    'scheda, referti': () => PetDetailPage(pet: samplePets.first, initialTab: 2),
    'animali': () => const PetsListPage(),
    'impostazioni': () => const SettingsPage(),
    'password': () => const ChangePasswordPage(),
    'paywall': () => const PaywallPage(),
    'nuovo annuncio': () => const CreateListingPage(),
    'suggerisci un evento': () => const SubmitEventPage(),
    'nuovo referto': () => const MedicalRecordUploadPage(petName: 'Moka'),
    'patologia': () => PetConditionFormPage(pet: samplePets.first),
  };
  Finder controls() => find.byWidgetPredicate((widget) =>
      widget is FilledButton ||
      widget is OutlinedButton ||
      widget is InputDecorator ||
      widget is SegmentedButton);

  for (final page in pages.entries) {
    testWidgets('${page.key}: at 768 px fields and buttons are 600 at most, in the middle',
        (tester) async {
      setPhone(tester, const Size(768, 1024));
      await tester.pumpWidget(phoneApp(page.value()));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (final element in controls().evaluate()) {
        final rect = tester.getRect(find.byElementPredicate((other) => other == element));
        expect(rect.width, lessThanOrEqualTo(600), reason: '${element.widget}');
        expect(rect.left, greaterThanOrEqualTo(84), reason: '${element.widget}');
        expect(rect.right, lessThanOrEqualTo(684), reason: '${element.widget}');
      }
      final folding = find.byType(PetCollapsingHeader).evaluate().isNotEmpty;
      final across = folding ? find.byType(IslandWave) : find.byType(PageHeader);
      expect(tester.getSize(across.first).width, 768);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
