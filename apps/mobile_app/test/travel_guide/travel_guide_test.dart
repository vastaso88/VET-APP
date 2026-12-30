import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/island/island_band.dart';
import 'package:vet_app_mobile/features/activities/presentation/pages/activities_page.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_cards_repository.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_briefing.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_card.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_countries.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_country_names.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_guide_data.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_resolver.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/pages/travel_guide_page.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/widgets/travel_point_row.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

import '../design_system/real_fonts.dart';
import '../support/fields.dart';

TravelCard _card(
  String country,
  TravelSpecies species, {
  TravelCardVisibility visibility = TravelCardVisibility.fresh,
  List<TravelBlock>? blocks,
}) =>
    TravelCard(
      id: 'via-${country.toLowerCase()}-${species.wire}',
      country: country,
      species: species,
      title: 'Titolo',
      checkedOn: DateTime(2026, 11, 16),
      officialUrl: 'https://example.com/official',
      visibility: visibility,
      blocks: visibility == TravelCardVisibility.hidden
          ? const []
          : blocks ??
              const [
                TravelBlock(kind: 'documenti', sentences: [
                  TravelSentence(text: 'Frase per tutti.'),
                  TravelSentence(text: 'Solo da UE.', origins: [TravelOrigin.eu]),
                  TravelSentence(text: 'Solo da fuori UE.', origins: [TravelOrigin.nonEu]),
                ]),
                TravelBlock(kind: 'quando_andare_dal_veterinario', sentences: [
                  TravelSentence(text: 'Parlane col veterinario.', own: true),
                ]),
              ],
    );

class _FakeRepository implements TravelCardsRepository {
  _FakeRepository(this.cards, {this.fail = false});

  final List<TravelCard> cards;
  final bool fail;

  @override
  Future<List<TravelCard>> fetchAll() async {
    if (fail) throw const TravelCardsUnavailable();
    return cards;
  }
}

Widget _app(Widget home, [String language = 'it']) => MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('countries', () {
    test('a member state is an EU origin and every other country is not', () {
      expect(originFor('DE'), TravelOrigin.eu);
      expect(originFor('it'), TravelOrigin.eu);
      expect(originFor('GB'), TravelOrigin.nonEu);
      expect(originFor('CH'), TravelOrigin.nonEu);
    });

    test('the EU has exactly 27 members and all are in the list', () {
      expect(euMemberStates.length, 27);
      for (final code in euMemberStates) {
        expect(travelCountryByCode(code), isNotNull, reason: code);
      }
    });

    test('codes are unique', () {
      final codes = travelCountries.map((c) => c.code).toList();
      expect(codes.toSet().length, codes.length);
    });

    test('search ignores accents and capitals and knows the usual aliases', () {
      expect(searchTravelCountries('PERU').map((c) => c.code), contains('PE'));
      expect(searchTravelCountries('citta del').map((c) => c.code), contains('VA'));
      expect(searchTravelCountries('uk').first.code, 'GB');
      expect(searchTravelCountries('Dubai').map((c) => c.code), ['AE']);
      expect(searchTravelCountries('zzzz'), isEmpty);
      expect(searchTravelCountries('').length, travelCountries.length);
    });

    test('a slip of the keyboard still finds the country', () {
      for (final (typed, code) in [
        ('frnacia', 'FR'),
        ('marroco', 'MA'),
        ('Inghiltera', 'GB'),
        ('grmania', 'DE'),
        ('svizera', 'CH'),
      ]) {
        expect(searchTravelCountries(typed).first.code, code, reason: typed);
      }
      expect(searchTravelCountries('xyzxyz'), isEmpty);
    });

    test('the usual names of the five languages find their country', () {
      const usual = {
        'GB': [
          'England',
          'Scotland',
          'Wales',
          'Northern Ireland',
          'Inglaterra',
          'Angleterre',
          'Schottland',
          'Großbritannien',
          'Irlanda del Norte'
        ],
        'NL': ['Holland', 'Hollande'],
        'CZ': ['Czech Republic', 'República Checa'],
        'TR': ['Turkey'],
        'CI': ['Ivory Coast', 'Costa de Marfil'],
      };
      for (final MapEntry(key: code, value: names) in usual.entries) {
        for (final name in names) {
          expect(searchTravelCountries(name).first.code, code, reason: name);
        }
      }
    });

    test('the normalisation maps every accented letter to its plain one', () {
      expect(normalizeCountryText('Perù  Città-ñ'), 'peru citta n');
    });

    test('a flag is built from the code', () {
      expect(travelCountryByCode('IT')!.flag, '\u{1F1EE}\u{1F1F9}');
    });
  });

  group('resolver', () {
    final cards = [
      _card('EU', TravelSpecies.dog),
      _card('GB', TravelSpecies.dog),
      _card('EU', TravelSpecies.cat),
    ];

    test('any member state is answered by the card common to the Union', () {
      final answer = resolveTravel(
        cards: cards,
        fromCode: 'IT',
        toCode: 'DE',
        species: TravelSpecies.dog,
      );

      expect(answer!.card.country, 'EU');
      expect(answer.origin, TravelOrigin.eu);
    });

    test('Great Britain has its own card and a third country is not an EU origin', () {
      final answer = resolveTravel(
        cards: cards,
        fromCode: 'IT',
        toCode: 'GB',
        species: TravelSpecies.dog,
      )!;
      final back = resolveTravel(
        cards: cards,
        fromCode: 'GB',
        toCode: 'IT',
        species: TravelSpecies.dog,
      )!;

      expect(answer.card.country, 'GB');
      expect(back.card.country, 'EU');
      expect(back.origin, TravelOrigin.nonEu);
    });

    test('no card means no card: never another country\'s', () {
      expect(
        resolveTravel(cards: cards, fromCode: 'IT', toCode: 'JP', species: TravelSpecies.dog),
        isNull,
      );
      expect(
        resolveTravel(cards: cards, fromCode: 'IT', toCode: 'GB', species: TravelSpecies.cat),
        isNull,
      );
    });

    test('a species without cards has none', () {
      expect(
        resolveTravel(cards: cards, fromCode: 'IT', toCode: 'DE', species: null),
        isNull,
      );
    });

    test('the blocks keep only the sentences of the origin, in the fixed order', () {
      final fromEu = resolveTravel(
        cards: cards,
        fromCode: 'IT',
        toCode: 'DE',
        species: TravelSpecies.dog,
      )!;
      final fromOutside = resolveTravel(
        cards: cards,
        fromCode: 'GB',
        toCode: 'DE',
        species: TravelSpecies.dog,
      )!;

      expect(
        fromEu.blocks.first.sentences.map((s) => s.text),
        ['Frase per tutti.', 'Solo da UE.'],
      );
      expect(
        fromOutside.blocks.first.sentences.map((s) => s.text),
        ['Frase per tutti.', 'Solo da fuori UE.'],
      );
      expect(fromEu.blocks.map((b) => b.kind), ['documenti', 'quando_andare_dal_veterinario']);
    });
  });

  group('repository', () {
    const body = {
      'cards': [
        {
          'id': 'via-eu-can',
          'country': 'EU',
          'species': 'dog',
          'title': 'UE',
          'checked_on': '2026-11-16',
          'official_url': 'https://example.com',
          'visibility': 'old',
          'blocks': [
            {
              'kind': 'documenti',
              'title': 'Documenti',
              'sentences': [
                {
                  'text': 'Frase.',
                  'origins': ['EU'],
                  'own': false,
                  'source_ids': ['s']
                },
              ],
            },
          ],
          'sources': [
            {'id': 's', 'citation': 'Fonte: x', 'url': 'https://example.com/s'},
          ],
        },
        {'id': 'x', 'country': 'XX', 'species': 'parrot'},
      ],
    };

    setUp(BackendTravelCardsRepository.resetCache);

    BackendTravelCardsRepository repo(http.Client client, {String? token = 'tok'}) =>
        BackendTravelCardsRepository(
          client: client,
          configLoader: const _Config(),
          tokenProvider: () => token,
        );

    test('it reads the cards with no query at all, and skips the unknown species', () async {
      late Uri seen;
      final client = MockClient((request) async {
        seen = request.url;
        expect(request.headers['Authorization'], 'Bearer tok');
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      });

      final cards = await repo(client).fetchAll();

      expect(seen.toString(), 'https://api.example.com/travel/cards');
      expect(seen.hasQuery, isFalse);
      expect(cards, hasLength(1));
      expect(cards.single.visibility, TravelCardVisibility.old);
      expect(cards.single.blocks.single.sentences.single.origins, [TravelOrigin.eu]);
    });

    test('a failure is reported, and without a session nothing is asked', () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        return http.Response('no', 500);
      });

      await expectLater(repo(client).fetchAll(), throwsA(isA<TravelCardsUnavailable>()));
      BackendTravelCardsRepository.resetCache();
      await expectLater(
          repo(client, token: null).fetchAll(), throwsA(isA<TravelCardsUnavailable>()));
      expect(calls, 1);
    });

    test('the answer is kept: the second reading costs no request', () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      });
      final repository = repo(client);

      await repository.fetchAll();
      await repository.fetchAll();

      expect(calls, 1);
    });
  });

  group('names in the five languages', () {
    test('every country has them and no two countries share one', () {
      for (final language in ['it', 'en', 'de', 'es', 'fr']) {
        final names = travelCountries.map((c) => c.nameIn(language)).toList();
        expect(names.where((name) => name.trim().isEmpty), isEmpty);
        expect(names.toSet().length, names.length, reason: language);
      }
      for (final country in travelCountries) {
        expect(travelCountryNames.keys, contains(country.code));
      }
    });

    test('a country is found in the language of the app and in the others', () {
      expect(searchTravelCountries('allem', languageCode: 'fr').first.code, 'DE');
      expect(searchTravelCountries('oster', languageCode: 'de').first.code, 'AT');
      expect(searchTravelCountries('japan', languageCode: 'it').first.code, 'JP');
      // What is read on the screen comes first.
      expect(searchTravelCountries('austri', languageCode: 'it').first.code, 'AT');
    });

    test('the list is in the order of the names shown', () {
      final german = searchTravelCountries('', languageCode: 'de').map((c) => c.code).toList();
      expect(german.indexOf('AT'), greaterThan(german.indexOf('NO')));
      expect(german.length, travelCountries.length);
    });
  });

  group('main points', () {
    late TravelGuideData data;
    setUpAll(() => data = TravelGuideData.fromJson(
        jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>));

    TravelBriefing trip(String from, String to, [Set<TravelSpecies?>? species]) => travelBriefing(
        data: data, fromCode: from, toCode: to, species: species ?? {TravelSpecies.dog});

    test('between member states: the passport, and the way back is the way there', () {
      final plan = trip('IT', 'FR');
      expect(plan.there, [
        TravelPoint.chip,
        TravelPoint.rabies,
        TravelPoint.passport,
        TravelPoint.puppies,
        TravelPoint.manyAnimals,
      ]);
      expect(plan.back, [TravelPoint.returnSame]);
      // The country of arrival, the Union, then home.
      expect(plan.links.map((l) => l.country), ['FR', null, 'IT']);
      expect(plan.links[1].page, data.withinEu);
    });

    test('the tapeworm: dogs only, to the member states free of it, not between them', () {
      expect(trip('IT', 'FI').there, contains(TravelPoint.tapeworm));
      expect(trip('MA', 'MT').there, contains(TravelPoint.tapeworm));
      expect(trip('IT', 'FI', {TravelSpecies.cat}).there, isNot(contains(TravelPoint.tapeworm)));
      expect(trip('IE', 'FI').there, isNot(contains(TravelPoint.tapeworm)));
      expect(trip('IT', 'DE').there, isNot(contains(TravelPoint.tapeworm)));
      // Home is one of them: it counts on the way back.
      expect(trip('IE', 'US').back, contains(TravelPoint.tapeworm));
      expect(trip('IE', 'FR').back, [TravelPoint.returnSame, TravelPoint.tapeworm]);
      expect(trip('IE', 'FR', {TravelSpecies.cat}).back, [TravelPoint.returnSame]);
      expect(trip('IE', 'FI').back, [TravelPoint.returnSame]);
    });

    test('the antibody test on the way home is said before leaving, by the official list', () {
      expect(trip('IT', 'MA').back, [
        TravelPoint.returnAntibodyNeeded,
        TravelPoint.returnPassport,
        TravelPoint.entryPoint,
      ]);
      expect(trip('IT', 'TR').back, contains(TravelPoint.returnAntibodyNeeded));
      expect(trip('IT', 'CH').back, contains(TravelPoint.antibodyListed));
      expect(trip('IT', 'US').back, contains(TravelPoint.antibodyListed));
      // Norway is in no list: we do not say.
      expect(trip('IT', 'NO').back, contains(TravelPoint.antibodyUnclear));
    });

    test('into the Union from outside: certificate, entry point, and the test when asked', () {
      final plan = trip('MA', 'IT');
      expect(
        plan.there,
        containsAll([
          TravelPoint.certificate,
          TravelPoint.antibodyNeeded,
          TravelPoint.entryPoint,
        ]),
      );
      expect(plan.there, isNot(contains(TravelPoint.passport)));
      expect(plan.back, [TravelPoint.returnCountryDecides]);
      expect(trip('US', 'IT').there, contains(TravelPoint.antibodyListed));
      expect(trip('US', 'IT').there, contains(TravelPoint.entryPoint));
      // The neighbours of annex I enter anywhere, in both directions of the trip.
      expect(trip('CH', 'IT').there, isNot(contains(TravelPoint.entryPoint)));
      expect(trip('IT', 'CH').back, isNot(contains(TravelPoint.entryPoint)));
    });

    test('Great Britain has its own points and pages', () {
      final plan = trip('IT', 'GB');
      expect(
        plan.there,
        containsAll([
          TravelPoint.gbDocument,
          TravelPoint.gbRoute,
          TravelPoint.tapeworm,
          TravelPoint.gbBannedDogs,
        ]),
      );
      expect(
          plan.links.map((l) => l.page.about),
          // England, Scotland and Wales; Northern Ireland; back to the Union; home.
          [
            TravelPageAbout.arriving,
            TravelPageAbout.northernIreland,
            TravelPageAbout.arriving,
            TravelPageAbout.arriving,
          ]);
      expect(plan.there.first, TravelPoint.gbScope);
      expect(plan.there, isNot(contains(TravelPoint.countryDecides)));
      expect(trip('MA', 'GB').there, contains(TravelPoint.countryDecides));
      expect(trip('IE', 'GB').there, isNot(contains(TravelPoint.tapeworm)));
      expect(trip('IE', 'GB').there, isNot(contains(TravelPoint.gbRoute)));
      expect(
          trip('IT', 'GB', {TravelSpecies.cat}).there, isNot(contains(TravelPoint.gbBannedDogs)));
      expect(trip('GB', 'IT').links.map((l) => l.page.about), contains(TravelPageAbout.leaving));
      // Leaving from Northern Ireland is leaving from GB in the list: it is said, with its site.
      expect(trip('GB', 'IE').there.first, TravelPoint.gbScope);
      expect(trip('GB', 'IE').links.map((l) => l.page.about),
          contains(TravelPageAbout.northernIreland));
    });

    test('elsewhere the country decides, and neighbours with their own rules are told apart', () {
      expect(trip('IT', 'CU').there, [TravelPoint.countryDecides]);
      expect(trip('IT', 'SM').there, [TravelPoint.nationalRules]);
      expect(trip('SM', 'IT').there, [TravelPoint.nationalRules]);
      expect(trip('IT', 'SM').back, isEmpty);
      expect(trip('DE', 'SM').there, [TravelPoint.countryDecides]);
    });

    test('outside the Union the certificate of a member state says what to ask about', () {
      const about = [
        TravelPoint.countryDecides,
        TravelPoint.chip,
        TravelPoint.rabies,
        TravelPoint.formCertificate,
        TravelPoint.formAntibody,
      ];
      final dog = trip('IT', 'AL');
      expect(dog.there, unorderedEquals([...about, TravelPoint.formParasites]));
      expect(dog.there.first, TravelPoint.countryDecides, reason: 'asking comes first');
      expect(dog.links.first.country, 'AL');
      expect(dog.links.first.page.about, TravelPageAbout.entryForm);
      // The part on parasites is about dogs.
      expect(trip('IT', 'AL', {TravelSpecies.cat}).there, unorderedEquals(about));
      // Together the cat is not told about them.
      final both = trip('IT', 'AL', {TravelSpecies.dog, TravelSpecies.cat});
      expect(both.isAbout(TravelPoint.formParasites, TravelSpecies.dog), isTrue);
      expect(both.isAbout(TravelPoint.formParasites, TravelSpecies.cat), isFalse);
      expect(both.isAbout(TravelPoint.formCertificate, TravelSpecies.cat), isTrue);
      // It is written for whoever leaves from the Union, and for those species.
      expect(trip('CH', 'AL').there, [TravelPoint.countryDecides]);
      expect(trip('CH', 'AL').links.map((l) => l.page.about),
          isNot(contains(TravelPageAbout.entryForm)));
      expect(
          trip('IT', 'AL', {null}).there, [TravelPoint.otherSpecies, TravelPoint.protectedSpecies]);
      expect(trip('IT', 'AL', {null}).links.map((l) => l.page.about),
          isNot(contains(TravelPageAbout.entryForm)));
    });

    test('with a certificate for each species everyone sees their own', () {
      Iterable<TravelOfficialPage> forms(Set<TravelSpecies?> who) => trip('IT', 'IN', who)
          .links
          .map((l) => l.page)
          .where((p) => p.about == TravelPageAbout.entryForm);
      expect(forms({TravelSpecies.dog}).single.url, isNot(forms({TravelSpecies.cat}).single.url));
      expect(forms({TravelSpecies.dog, TravelSpecies.cat}), hasLength(2));
      expect(forms({TravelSpecies.ferret}), isEmpty);
      expect(trip('IT', 'IN', {TravelSpecies.ferret}).there, [TravelPoint.countryDecides]);
    });

    test('the certificates name only subjects and species the app knows', () {
      final raw =
          jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>;
      final forms = raw['entry_forms'] as Map<String, dynamic>;
      expect(forms, isNotEmpty);
      for (final MapEntry(key: code, :value) in forms.entries) {
        expect(travelCountries.map((c) => c.code), contains(code));
        // Where we have rules of our own they are not used.
        expect(isEuMemberState(code) || code == 'GB', isFalse, reason: code);
        for (final (i, form) in (value as List<dynamic>).indexed) {
          final asks = (form as Map<String, dynamic>)['asks'] as Map<String, dynamic>;
          final read = data.entryForms[code]![i].asks;
          expect(read, hasLength(asks.length), reason: code);
          for (final MapEntry(key: species, value: points) in read.entries) {
            expect(points, hasLength((asks[species.wire] as List<dynamic>).length), reason: code);
          }
        }
      }
    });

    test('other animals get no rule of dogs and cats, together they get both', () {
      expect(
          trip('IT', 'FR', {null}).there, [TravelPoint.otherSpecies, TravelPoint.protectedSpecies]);
      expect(trip('IT', 'MA', {null}).back, isEmpty);
      // The Commission's pages are about dogs, cats and ferrets only.
      expect(trip('IT', 'FR', {null}).links.map((l) => l.country), ['FR', 'IT']);
      expect(trip('IT', 'FR', {null, TravelSpecies.cat}).there,
          containsAll([TravelPoint.passport, TravelPoint.otherSpecies]));
    });

    test('a page nobody has opened yet is never offered', () {
      final raw =
          jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>;
      final countries = raw['countries'] as Map<String, dynamic>;
      for (final MapEntry(key: code, :value) in countries.entries) {
        final checked = [
          for (final page in (value as Map<String, dynamic>)['pages'] as List<dynamic>)
            if ((page as Map<String, dynamic>)['checked_on'] != null) page['url'],
        ];
        expect(data.pages[code]!.map((p) => '${p.url}'), checked, reason: code);
      }
    });
  });

  group('screen', () {
    late TravelGuideData data;
    setUpAll(() => data = TravelGuideData.fromJson(
        jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>));

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      PetDemoStore.instance.reset();
      await LocationPreferenceStore.instance.update(const UserLocationPreference(
        home: Coordinates(latitude: 45.46, longitude: 9.19),
        homeCountryCode: 'IT',
      ));
    });

    Future<void> open(
      WidgetTester tester, {
      List<TravelCard> cards = const [],
      bool fail = false,
      TravelGuideData? old,
    }) async {
      _tall(tester);
      await tester.pumpWidget(_app(TravelGuidePage(
        repository: _FakeRepository(cards, fail: fail),
        data: old ?? data,
        today: data.rulesCheckedOn,
      )));
      await tester.pumpAndSettle();
    }

    Future<void> goTo(WidgetTester tester, String typed, String pick) async {
      await tester.tap(pickerNamed('Dove vai'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), typed);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, pick));
      await tester.pumpAndSettle();
    }

    testWidgets('it starts from the residence, and the warning is there at once', (tester) async {
      await open(tester);

      expect(find.textContaining('Italia'), findsOneWidget);
      // The residence is only the default: no sentence about it.
      expect(find.textContaining('È la tua residenza'), findsNothing);
      expect(find.textContaining('Manca ancora: chi porti con te, dove vai.'), findsOneWidget);
      // One line in sight, everything else behind its «i».
      expect(find.textContaining('non una lista completa'), findsOneWidget);
      expect(find.textContaining('non incoraggia a spostare né a importare'), findsNothing);

      await tester.tap(find.byTooltip('Maggiori informazioni'));
      await tester.pumpAndSettle();
      for (final text in [
        'non incoraggia a spostare né a importare',
        'Le regole ufficiali prevalgono',
        'Non è una consulenza veterinaria o legale',
        'senza scopo commerciale',
        'non è un\'agenzia di viaggi',
        'Usanze e consuetudini locali',
        'restano solo su questo dispositivo',
        'Open Government Licence',
      ]) {
        await tester.scrollUntilVisible(find.textContaining(text), 100,
            scrollable: find.byType(Scrollable).last);
      }
    });

    testWidgets('without a residence it asks instead of guessing', (tester) async {
      await LocationPreferenceStore.instance.clear();
      await open(tester);

      expect(find.text('Cerca o scegli dall\'elenco'), findsNWidgets(2));
      expect(find.textContaining('È la tua residenza'), findsNothing);

      // Only what is missing is named.
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'franc', 'Francia');
      expect(find.textContaining('Manca ancora: da dove parti.'), findsOneWidget);
    });

    testWidgets('the whole list is there without typing', (tester) async {
      await open(tester);
      await tester.tap(pickerNamed('Dove vai'));
      await tester.pumpAndSettle();

      expect(find.text('Afghanistan'), findsOneWidget);
      expect(find.text('Albania'), findsOneWidget);
    });

    testWidgets('the answer opens by itself, with warning, points and official pages',
        (tester) async {
      await open(tester, fail: true);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'maro', 'Marocco');

      expect(find.textContaining('non una lista completa'), findsOneWidget);
      expect(find.text('Per arrivare: Marocco'), findsOneWidget);
      expect(find.text('Per tornare: Italia'), findsOneWidget);
      // A few words, and all of it behind the «i».
      const wayBack = 'Test degli anticorpi per il ritorno, prima di partire';
      expect(find.text(wayBack), findsOneWidget);
      expect(find.textContaining('per rientrare da questo Paese (Marocco) serve'), findsNothing);
      await tester.tap(find.byTooltip('Maggiori informazioni: $wayBack'));
      await tester.pumpAndSettle();
      expect(find.textContaining('per rientrare da questo Paese (Marocco) serve'), findsOneWidget);
      expect(find.text('Marocco: ONSSA'), findsOneWidget);
      expect(find.text('Unione europea: Commissione europea'), findsOneWidget);
      expect(find.text('Italia: Ministero della Salute'), findsOneWidget);

      // No page of its own in the list.
      await goTo(tester, 'alban', 'Albania');
      expect(
          find.textContaining('non abbiamo ancora un sito ufficiale controllato'), findsOneWidget);
    });

    testWidgets('of several animals only the chosen ones travel', (tester) async {
      final pets = PetDemoStore.instance;
      pets
        ..debugOwnerId = (() => 'owner')
        ..debugFetchRows = ((_) async => [
              for (final (id, name, species) in [
                ('luna', 'Luna', 'Gatto'),
                ('dante', 'Dante', 'Cane'),
              ])
                {'id': id, 'owner_id': 'owner', 'name': name, 'species': species},
            ]);
      addTearDown(() => pets
        ..debugOwnerId = null
        ..debugFetchRows = null
        ..reset());
      await tester.runAsync(pets.ensureHydrated);
      await open(tester);
      await goTo(tester, 'franc', 'Francia');

      // Nobody is chosen for the owner, and each one shows a circle to fill.
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNWidgets(2));
      expect(find.textContaining('Manca ancora: chi porti con te.'), findsOneWidget);

      await tester.tap(find.text('Luna'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
      expect(find.textContaining('Microchip'), findsWidgets);

      await tester.tap(find.text('Luna'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Manca ancora: chi porti con te.'), findsOneWidget);
    });

    testWidgets('with five animals the choice scrolls sideways and counts who goes',
        (tester) async {
      final pets = PetDemoStore.instance;
      pets
        ..debugOwnerId = (() => 'owner')
        ..debugFetchRows = ((_) async => [
              for (final (id, name, species) in [
                ('a', 'Argo', 'Cane'),
                ('b', 'Bea', 'Gatto'),
                ('c', 'Ciro', 'Cane'),
                ('d', 'Dora', 'Gatto'),
                ('e', 'Ettore', 'Cane'),
              ])
                {'id': id, 'owner_id': 'owner', 'name': name, 'species': species},
            ]);
      addTearDown(() => pets
        ..debugOwnerId = null
        ..debugFetchRows = null
        ..reset());
      await tester.runAsync(pets.ensureHydrated);
      await open(tester);

      expect(find.byKey(const ValueKey('travel-who-scroll')), findsOneWidget);
      expect(find.text('0 di 5 scelti'), findsOneWidget);
      await tester.tap(find.text('Argo'));
      await tester.pumpAndSettle();
      expect(find.text('1 di 5 scelti'), findsOneWidget);
    });

    testWidgets('who to ask is in the page, and the destination is not a Slovenian form',
        (tester) async {
      await open(tester);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'alban', 'Albania');
      expect(find.textContaining('Servizio veterinario della tua ASL'), findsOneWidget);
      expect(find.textContaining('Autorità veterinaria (Albania)'), findsOneWidget);
      expect(find.textContaining('Ambasciata o consolato (Albania)'), findsOneWidget);
      // The page says how to start, not how many months.
      expect(find.textContaining('Per tempo'), findsNothing);
    });

    testWidgets('the points are under the same steps as in the saved list', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'alban', 'Albania');
      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('Subito: chiedi e decidi'), lessThan(y('Certificato ufficiale: chiedi quale serve')));
      expect(y('Certificato ufficiale: chiedi quale serve'),
          lessThan(y('Mesi o settimane prima: microchip, vaccino, analisi')));
      expect(y('Mesi o settimane prima: microchip, vaccino, analisi'),
          lessThan(y('Microchip, prima del vaccino')));
      expect(y('Microchip, prima del vaccino'), lessThan(y('Negli ultimi giorni')));
    });

    testWidgets('animals with and without rules are told apart', (tester) async {
      await open(tester);
      await tester.tap(find.text('Gatto'));
      await tester.tap(find.text('Altro animale'));
      await goTo(tester, 'franc', 'Francia');

      String who(String title) =>
          tester.widget<TravelPointRow>(find.widgetWithText(TravelPointRow, title)).who!;
      expect(who('Microchip, prima del vaccino'), 'Gatto');
      expect(who('Specie protette: chiedi se servono permessi'), 'Altro animale');
    });

    testWidgets('the same country twice is said', (tester) async {
      await open(tester);
      await tester.tap(find.text('Gatto'));
      await goTo(tester, 'italia', 'Italia');

      expect(find.textContaining('Hai scelto lo stesso paese'), findsOneWidget);
    });

    testWidgets('points nobody has rechecked for too long are not shown, the pages are',
        (tester) async {
      final json =
          jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>;
      (json['rules'] as Map<String, dynamic>)['checked_on'] = '2020-01-01';
      await open(tester, old: TravelGuideData.fromJson(json));
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'franc', 'Francia');

      expect(find.textContaining('per ora non le mostriamo'), findsOneWidget);
      expect(find.text('Per arrivare: Francia'), findsNothing);
      expect(find.text('Francia: service-public.gouv.fr'), findsOneWidget);
    });

    testWidgets('an approved card adds its detail under the points', (tester) async {
      await open(tester, cards: [_card('EU', TravelSpecies.dog)]);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'germania', 'Germania');

      expect(find.textContaining('da Italia a Germania'), findsOneWidget);
      expect(find.text('Frase per tutti.'), findsOneWidget);
      expect(find.text('Solo da UE.'), findsOneWidget);
      expect(find.text('Solo da fuori UE.'), findsNothing);
      expect(find.text('Consiglio di Quokka (non della fonte)'), findsOneWidget);
    });

    testWidgets('an old card warns and a hidden one keeps only its source', (tester) async {
      await open(tester, cards: [
        _card('GB', TravelSpecies.dog, visibility: TravelCardVisibility.old),
        _card('EU', TravelSpecies.dog, visibility: TravelCardVisibility.hidden),
      ]);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'regno', 'Regno Unito');
      expect(find.textContaining('potrebbe essere cambiata'), findsOneWidget);

      await goTo(tester, 'francia', 'Francia');
      expect(find.textContaining('non la mostriamo'), findsOneWidget);
      expect(find.text('Apri la fonte ufficiale'), findsOneWidget);
    });
  });

  group('activities', () {
    // The test font is wider than any phone's.
    setUpAll(loadBundledAppFonts);

    testWidgets('seven bands on one screen with the text a third larger', (tester) async {
      tester.view.physicalSize = const Size(360, 560);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app(ActivitiesPage(travelCardsRepository: _FakeRepository([]))));
      await tester.pumpAndSettle();

      final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(scroll.position.maxScrollExtent, 0);
    });

    for (final (name, size) in [
      ('small', const Size(360, 560)),
      ('ordinary', const Size(390, 690)),
      ('tall', const Size(430, 830)),
    ]) {
      for (final language in ['it', 'en', 'es', 'de', 'fr']) {
        testWidgets('seven bands on one $name screen, $language', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(ActivitiesPage(travelCardsRepository: _FakeRepository([])), language),
          );
          await tester.pumpAndSettle();

          expect(find.byType(IslandBand), findsNWidgets(7));
          final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
          expect(scroll.position.maxScrollExtent, 0);
          expect(tester.getBottomLeft(find.byType(IslandBand).last).dy,
              lessThanOrEqualTo(size.height));
        });
      }
    }
  });
}

class _Config extends AppRuntimeConfigLoader {
  const _Config();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
        environment: AppEnvironment.development,
        appName: 'test',
        apiBaseUrl: 'https://api.example.com',
        supabaseUrl: '',
        supabaseAnonKey: '',
        logLevel: 'INFO',
        enableTelemetry: false,
      );
}
