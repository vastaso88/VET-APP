import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/auth/presentation/widgets/phone_number_field.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/create_listing_page.dart';
import 'package:vet_app_mobile/features/medical_records/domain/history_event.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pet_history_section.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_edit_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pets_list_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/medical_record_consent_card.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../support/large_text.dart';

/// Round 54, col-est-accessibile 5: activated as a screen reader does it, «Gatto» chose
/// nothing, so who cannot see could not create an animal. A Semantics that replaces what
/// it wraps (excludeSemantics) takes its tap away too: it must say the tap itself.
void main() {
  setUpAll(() => initializeDateFormatting('it'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
  });

  Future<void> show(WidgetTester tester, Widget page) async {
    setPhone(tester, const Size(400, 3000));
    await tester.pumpWidget(phoneApp(page));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Widget body(Widget child) => Scaffold(body: SingleChildScrollView(child: child));

  test('in the code: a button that replaces what it wraps carries its own tap', () {
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final match in RegExp(r'\bSemantics\(').allMatches(source)) {
        // What is said of the control: up to the child, at the first level.
        var depth = 1;
        var end = match.end;
        while (end < source.length && depth > 0) {
          if ('([{'.contains(source[end])) depth++;
          if (')]}'.contains(source[end])) depth--;
          if (depth == 1 && source.startsWith('child:', end)) break;
          end++;
        }
        final said = source.substring(match.end, end);
        if (said.contains('button: true') &&
            said.contains('excludeSemantics: true') &&
            !said.contains('onTap:')) {
          final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
          missing.add('${file.path}:$line');
        }
      }
    }
    expect(missing, isEmpty);
  });

  testWidgets('the species of a new animal is chosen by the screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, const PetCreatePage());
    tester.semantics.tap(find.semantics.byLabel('Gatto'));
    await tester.pump();
    expect(tester.getSemantics(find.bySemanticsLabel('Gatto')),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true));
    // The fish has two cards of its own.
    tester.semantics.tap(find.semantics.byLabel('Pesce'));
    await tester.pump(const Duration(milliseconds: 300));
    final aquarium = find.semantics.byLabel(RegExp('^${appL10n.petsHabitatAquarium}\\.'));
    tester.semantics.tap(aquarium);
    await tester.pump(const Duration(milliseconds: 300));
    expect(aquarium.evaluate().single, isSemantics(isSelected: true));
    handle.dispose();
  });

  testWidgets('the text of the clinical consent is opened by the screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, body(MedicalRecordConsentCard(pet: samplePets.first)));
    final name = samplePets.first.name;
    tester.semantics.tap(find.semantics.byLabel(appL10n.petsConsentSemanticsCollapsed(name)));
    await tester.pump();
    expect(find.text(appL10n.petsConsentFullText), findsOneWidget);
    handle.dispose();
  });

  final pages = <String, Widget Function()>{
    'Home': () => const Scaffold(body: HomeDashboardPage()),
    'Animali': () => const PetsListPage(),
    'nuovo animale': () => const PetCreatePage(),
    'modifica animale': () => PetEditPage(pet: samplePets.first),
    'dati animale': () => PetDataPage(petId: samplePets.first.id, initialPet: samplePets.first),
    for (final tab in [0, 1, 2, 3])
      'scheda, $tab': () => PetDetailPage(pet: samplePets.first, initialTab: tab),
    'promemoria': () => const RemindersCalendarPage(),
    'nuovo promemoria': () => const ReminderCreatePage(petName: 'Moka'),
    'nuovo annuncio': () => const CreateListingPage(),
    'impostazioni': () => const SettingsPage(),
    'telefono': () =>
        body(PhoneNumberField(controller: PhoneInputController(), label: 'Telefono')),
    'storico': () => body(PetHistorySection(
          events: const <HistoryEvent>[],
          onOpenEvent: (_) {},
          onExport: () {},
        )),
    'risposta': () => body(ChatMessageBubble(
          message: const ChatMessage(
            id: 'm',
            author: ChatMessageAuthor.assistant,
            text: 'Una risposta',
            timeLabel: '10:00',
            aiGenerated: true,
            serverId: 's',
            healthAnswer: true,
          ),
          onNotHelpful: () async => true,
        )),
  };
  for (final page in pages.entries) {
    testWidgets('${page.key}: every button said to the screen reader can be pressed',
        (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, page.value());
      expect(deadButtons(tester), isEmpty);
      handle.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
