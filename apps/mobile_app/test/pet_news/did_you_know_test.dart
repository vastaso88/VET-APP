import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/home/domain/home_curiosities.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_news_section.dart';
import 'package:vet_app_mobile/features/pet_news/data/did_you_know_repository.dart';
import 'package:vet_app_mobile/features/pet_news/data/did_you_know_stores.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/did_you_know.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/did_you_know_card.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/did_you_know_sheet.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/pet_news_card.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_species_breeds.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// The «Lo sapevi?» cards (owner, 25/12/2026): always true, with their source, only for the
/// species with few stories, new ones at every refresh, also without a connection.

final _today = DateTime(2026, 12, 25);
final _file = File('assets/did_you_know/cards.json').readAsStringSync();

PetProfile _pet(String species, String breed, {List<FishStock> stock = const []}) => PetProfile(
      id: '$species $breed',
      name: 'Prova',
      species: species,
      breed: breed,
      birthDateLabel: '',
      sex: '',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: 'P',
      accentColor: Colors.teal,
      identityColor: Colors.teal,
      aquariumStock: stock,
    );

/// A made-up card: a gecko-like reptile's, unless told otherwise.
Map<String, Object?> _card(
  String id, {
  String category = 'Rettili e anfibi',
  String animal = 'terrarium_reptile',
  String route = 'B1',
  String validUntil = '2027-03-24',
  String host = 'example.com',
  String? page,
}) =>
    {
      'id': id,
      'category': category,
      'animal': animal,
      'route': route,
      'valid_until': validUntil,
      'title': {'it': 'Titolo $id'},
      'text': {'it': 'Testo $id.'},
      'source': {
        'kind': 'facts',
        'publisher': 'Ente di prova',
        'title': 'Pagina di prova',
        'url': 'https://$host/${page ?? id}',
        'read_on': '2026-12-24',
      },
    };

DidYouKnowRepository _repository(List<Object?> cards, {DateTime? now}) => DidYouKnowRepository(
      read: () async => jsonEncode({
        'animals': {
          'terrarium_reptile': {'it': 'Rettili da terrario'},
          'budgie': {'it': 'Pappagallino'},
        },
        'cards': cards,
      }),
      clock: () => now ?? _today,
      random: Random(1),
    );

Future<List<DidYouKnowCard>> _real({String language = 'it', DateTime? now}) =>
    DidYouKnowRepository(read: () async => _file, clock: () => now ?? _today)
        .load(language: language);

DidYouKnowWithdrawals _server(
  Future<http.Response> Function() answer, {
  DateTime? now,
  void Function(http.Request)? onRequest,
}) =>
    DidYouKnowWithdrawals(
      client: MockClient((request) {
        onRequest?.call(request);
        return answer();
      }),
      baseUrl: 'http://api.test',
      clock: () => now ?? _today,
    );

class _News implements PetNewsRepository {
  _News(this.counts);

  final Map<String, int> counts;

  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => [
        for (var i = 0; i < (counts[species] ?? 0); i++)
          PetNewsItem(
            species: species,
            title: '$species $i',
            extract: 'Fonte',
            sourceUrl: 'https://example.com/$species/$i',
          ),
      ];
}

void main() {
  setUpAll(loadBundledAppFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
  });

  group('the cards inside the app', () {
    test('every one is shown today: source, https address, an animal, a next check', () async {
      final written = (jsonDecode(_file) as Map)['cards'] as List;
      final cards = await _real();
      expect(cards, hasLength(written.length));
      expect({for (final card in cards) card.id}, hasLength(cards.length));
      for (final card in cards) {
        expect(allPetNewsCategories, contains(card.category), reason: card.id);
        expect(card.source.host, isNotEmpty, reason: card.id);
        expect(card.source.readOn.isAfter(_today), isFalse, reason: card.id);
        expect(card.validUntil.isAfter(_today), isTrue, reason: card.id);
        if (card.source.kind == 'ogl') expect(card.source.attribution, isNotEmpty);
        if (card.source.kind == 'cc_by') {
          expect(card.source.authors, isNotEmpty, reason: card.id);
          expect(card.source.year, isNotNull, reason: card.id);
          expect(card.source.licenceUrl, isNotEmpty, reason: card.id);
        }
      }
    });

    test('no B2 card is on, and the proof in English is not in the file', () {
      final cards = ((jsonDecode(_file) as Map)['cards'] as List).cast<Map>();
      expect({for (final card in cards) card['route']}, {'B1', 'open'});
      expect(didYouKnowRoutesShown, {'B1', 'open'});
      expect(_file, isNot(contains('frase_prova')));
    });

    test('only what may be public: no line of our register, no text of others', () {
      final cards = ((jsonDecode(_file) as Map)['cards'] as List).cast<Map>();
      expect(
        {for (final card in cards) ...card.keys}.difference(const {
          'id', 'category', 'animal', 'route', 'owners_only', 'valid_until', //
          'title', 'text', 'source',
        }),
        isEmpty,
      );
      expect(
        {for (final card in cards) ...(card['source'] as Map).keys}.difference(const {
          'kind', 'publisher', 'title', 'url', 'read_on', 'authors', 'year', //
          'notice', 'licence', 'licence_url', 'attribution',
        }),
        isEmpty,
      );
    });

    test('no illness, drug, urgency, telephone number or «verificata»', () async {
      final banned = RegExp(
        r'malatti|sintom|farmac|\bdos[ei]\b|veleno|urgen|emergenz|pronto soccorso|verificat|'
        r'telefon|\d{5,}|compra(?!re scalette)|acquist',
        caseSensitive: false,
      );
      for (final card in await _real()) {
        expect('${card.title} ${card.text}', isNot(matches(banned)), reason: card.id);
      }
    });

    test('a language without the text of a card does not get it in Italian', () async {
      final english = await _real(language: 'en');
      expect(english, isNotEmpty);
      expect(english.every((card) => card.route == 'open'), isTrue);
      expect(await _real(language: 'pt'), isEmpty);
      for (final language in ['es', 'fr', 'de']) {
        expect(await _real(language: language), hasLength((await _real()).length));
      }
    });
  });

  group('left out', () {
    test('the day after its last good day', () async {
      final cards = [_card('A', validUntil: '2027-03-24')];
      Future<int> on(DateTime day) async => (await _repository(cards, now: day).load()).length;
      expect(await on(DateTime(2027, 3, 24, 23, 59)), 1);
      expect(await on(DateTime(2027, 3, 25)), 0);
    });

    test('a route that is off, or a card without its source', () async {
      final noSource = _card('C')..remove('source');
      final cards = await _repository([
        _card('A', route: 'B2'),
        _card('B', route: 'permission'),
        noSource,
        _card('D'),
      ]).load();
      expect(cards.map((card) => card.id), ['D']);
    });

    test('the cards and the sites the server took back', () async {
      await _server(() async => http.Response('{"ids":["A"],"hosts":["stop.example.com"]}', 200))
          .refreshIfDue();
      final cards =
          await _repository([_card('A'), _card('B', host: 'stop.example.com'), _card('C')]).load();
      expect(cards.map((card) => card.id), ['C']);
    });
  });

  group('the list of the cards taken back', () {
    test('is asked once a day at most, at its address', () async {
      final asked = <http.Request>[];
      Future<void> at(DateTime now) =>
          _server(() async => http.Response('{"ids":[]}', 200), now: now, onRequest: asked.add)
              .refreshIfDue();
      await at(_today);
      await at(_today.add(const Duration(hours: 23)));
      expect(asked, hasLength(1));
      expect(asked.single.url.toString(), 'http://api.test/did-you-know/withdrawn');
      await at(_today.add(const Duration(hours: 25)));
      expect(asked, hasLength(2));
    });

    test('an old server (404) or a broken answer keeps the last list, for the day', () async {
      await _server(() async => http.Response('{"ids":["A"]}', 200)).refreshIfDue();
      for (final (i, answer) in [
        http.Response('Not Found', 404),
        http.Response('<html>', 200),
      ].indexed) {
        await _server(() async => answer, now: _today.add(Duration(days: i + 2))).refreshIfDue();
        expect((await const DidYouKnowWithdrawals().load()).ids, {'A'});
      }
    });

    test('no connection: nothing breaks, and the next opening asks again', () async {
      await _server(() async => throw const SocketException('offline')).refreshIfDue();
      expect((await const DidYouKnowWithdrawals().load()).ids, isEmpty);
      var asked = 0;
      await _server(() async => http.Response('{"ids":[]}', 200), onRequest: (_) => asked++)
          .refreshIfDue();
      expect(asked, 1);
    });
  });

  group('a refresh', () {
    final pets = [_pet('Rettili e anfibi', 'Gecko leopardino')];
    List<String> next(DidYouKnowDeck deck) => [
          for (final card
              in deck.next(categories: ['Rettili e anfibi'], pets: pets, count: 2))
            card.id,
        ];

    test('shows the cards never seen first, then starts again from the oldest', () async {
      final repository = _repository([for (final id in 'ABCDE'.split('')) _card(id)]);
      final deck = await repository.deck();
      final first = next(deck);
      final second = next(deck);
      final third = next(deck);
      expect({...first, ...second}, hasLength(4));
      expect({...first, ...second, ...third}, hasLength(5));
      expect(third.last, first.first, reason: 'seen the longest ago');
      expect(next(deck).toSet().intersection(third.toSet()), isEmpty);
    });

    test('two at most from one page, the others at the next one', () async {
      final repository = _repository([
        for (final id in 'ABC'.split('')) _card(id, page: 'stessa'),
      ]);
      final deck = await repository.deck();
      List<String> three() => [
            for (final card
                in deck.next(categories: ['Rettili e anfibi'], pets: pets, count: 3))
              card.id,
          ];
      final first = three();
      expect(first, hasLength(mostCardsFromOnePage));
      expect({...first, ...three()}, {'A', 'B', 'C'});
    });

    test('remembers them after the app is closed, until the sign-out', () async {
      final repository = _repository([_card('A'), _card('B'), _card('C'), _card('D')]);
      final first = next(await repository.deck());
      await pumpEventQueue();
      expect(next(await repository.deck()).toSet().intersection(first.toSet()), isEmpty);
      await pumpEventQueue();
      expect(await const DidYouKnowSeenStore().load(), hasLength(4));
      await clearDidYouKnowStores();
      expect(await const DidYouKnowSeenStore().load(), isEmpty);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    });

    test('the sign-out empties what these cards keep on the phone', () {
      final source = File('lib/app/bootstrap.dart').readAsStringSync();
      final signedOut = source.substring(source.indexOf('AuthChangeEvent.signedOut'));
      expect(signedOut.indexOf('clearDidYouKnowStores()'), isPositive);
      expect(signedOut.indexOf('clearDidYouKnowStores()'),
          lessThan(signedOut.indexOf('AuthChangeEvent.signedIn')));
    });
  });

  group('whose cards', () {
    late List<DidYouKnowCard> cards;
    setUp(() async => cards = await _real());

    Set<String> animals(PetProfile pet) => {
          for (final card
              in didYouKnowFor(cards: cards, pets: [pet], category: pet.species))
            card.animal,
        };

    for (final (species, breed, expected) in [
      ('Rettili e anfibi', 'Gecko leopardino', {'reptile', 'terrarium_reptile', 'leopard_gecko'}),
      ('Rettili e anfibi', 'Gecko crestato', {'reptile', 'terrarium_reptile'}),
      ('Rettili e anfibi', 'Serpente del mais', {'reptile', 'terrarium_reptile', 'corn_snake'}),
      ('Rettili e anfibi', 'Drago barbuto (Pogona vitticeps)',
          {'reptile', 'terrarium_reptile', 'bearded_dragon', 'bearded_dragon_hermann'}),
      ('Rettili e anfibi', 'Scinco dalla lingua blu (Tiliqua scincoides)',
          {'reptile', 'terrarium_reptile', 'blue_tongue_skink'}),
      ('Rettili e anfibi', 'Testuggine di Hermann (Testudo hermanni)',
          {'reptile', 'hermann_tortoise', 'bearded_dragon_hermann'}),
      ('Rettili e anfibi', 'Testuggine dai piedi rossi (Chelonoidis carbonarius)',
          {'reptile', 'red_footed_tortoise'}),
      ('Rettili e anfibi', 'Tartaruga dipinta (Chrysemys picta)', {'reptile', 'water_turtle'}),
      ('Rettili e anfibi', 'Testuggine palustre', {'reptile', 'water_turtle'}),
      ('Rettili e anfibi', 'Axolotl', {'axolotl'}),
      ('Rettili e anfibi', 'Altro anfibio', <String>{}),
      ('Uccello', 'Cocorita (Melopsittacus undulatus)', {'parrot', 'budgie'}),
      ('Uccello', 'Pappagallo cenerino', {'parrot'}),
      ('Uccello', 'Ara', {'parrot'}),
      ('Uccello', 'Canarino Gloster', {'canary'}),
      ('Uccello', 'Calopsite (Nymphicus hollandicus)', {'parrot', 'cockatiel'}),
      ('Uccello', 'Agapornis (inseparabile)', {'parrot', 'lovebird'}),
      ('Uccello', 'Fringuello', <String>{}),
      ('Piccoli mammiferi', 'Coniglio nano', {'rabbit', 'rabbit_guinea_pig'}),
      ('Piccoli mammiferi', 'Cavia peruviana (pelo lungo)', {'rabbit_guinea_pig', 'guinea_pig'}),
      ('Piccoli mammiferi', 'Coniglio cincillà (razza)', {'rabbit', 'rabbit_guinea_pig'}),
      ('Piccoli mammiferi', 'Chinchilla', {'chinchilla'}),
      ('Piccoli mammiferi', 'Criceto siriano (Mesocricetus auratus)', {'syrian_hamster'}),
      ('Piccoli mammiferi', 'Criceto cinese', <String>{}),
      ('Piccoli mammiferi', 'Furetto (Mustela putorius furo)', {'ferret'}),
      ('Altro', 'Cavallo', {'horse'}),
      ('Altro', 'Asino', {'donkey'}),
      ('Altro', 'Alpaca (Vicugna pacos)', <String>{}),
      ('Cane', '', {'dog'}),
      ('Gatto', 'Siamese', {'cat'}),
    ]) {
      test('$species, «$breed»: ${expected.isEmpty ? 'none' : expected.join(', ')}',
          () => expect(animals(_pet(species, breed)), expected));
    }

    test('an aquarium: of the fish in it', () {
      const betta = FishStock(species: 'Betta (pesce combattente)', maleCount: 1);
      const neon = FishStock(species: 'Neon', maleCount: 6);
      expect(animals(_pet('Pesce', '', stock: const [neon, betta])), {'betta'});
      expect(animals(_pet('Pesce', '', stock: const [neon])), isEmpty);
    });

    test('species not said: all of the category, never those only for who has the animal', () {
      expect(animals(_pet('Rettili e anfibi', 'Altro rettile')), {
        for (final card in cards)
          if (card.category == 'Rettili e anfibi' && !card.ownersOnly) card.animal,
      });
      expect(cards.where((card) => card.animal == 'water_turtle').every((card) => card.ownersOnly),
          isTrue);
    });

    test('every card reaches an animal one can choose in the app', () {
      final reached = {
        for (final category in allPetNewsCategories)
          for (final breed in ['', ...?otherSpeciesBreedOptions(category)])
            for (final card in didYouKnowFor(
              cards: cards,
              pets: [_pet(category, breed.isEmpty ? 'Altro anfibio' : breed)],
              category: category,
            ))
              card.id,
      };
      expect({for (final card in cards) if (!reached.contains(card.id)) card.id}, isEmpty);
    });

    test('a card is always presented with the animal it speaks of', () {
      expect(cards.every((card) => card.animalName.isNotEmpty), isTrue);
    });
  });

  group('Home', () {
    PetNewsItem story(String species) =>
        PetNewsItem(species: species, title: species, extract: '', sourceUrl: 'https://$species');

    test('only a gecko: its two cards, then one story for every animal', () async {
      final cards = (await _real()).take(2).toList();
      final home = HomeCuriosities.of(
        stories: [story('Generale'), story('Generale')],
        didYouKnow: cards,
        owned: {'Rettili e anfibi'},
      );
      expect(home.own, isEmpty);
      expect(home.didYouKnow, cards);
      expect(home.others, hasLength(1));
    });

    test('without cards the stories stay as they were chosen', () {
      final stories = [story('Cane'), story('Gatto'), story('Generale'), story('Cane')];
      final home = HomeCuriosities.of(stories: stories, didYouKnow: const [], owned: {'Cane'});
      expect(home.own, stories);
      expect(home.others, isEmpty);
    });
  });

  group('the news page', () {
    Future<void> open(WidgetTester tester, Map<String, int> counts) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NewsFeedPage(
          repository: _News(counts),
          didYouKnow: _repository([for (var i = 0; i < 7; i++) _card('R$i')]),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Set<String> shown(WidgetTester tester) => {
          for (final tile in tester.widgetList<DidYouKnowTile>(find.byType(DidYouKnowTile)))
            tile.card.id,
        };

    for (final (stories, expected) in [(0, 3), (2, 3), (3, 0), (5, 0)]) {
      testWidgets('$stories stories on the species: $expected cards', (tester) async {
        await open(tester, {'Rettili e anfibi': stories, 'Generale': 4});
        expect(shown(tester), isEmpty, reason: '«Tutti» has stories');
        await tester.tap(find.text('Rettili e anfibi'));
        await tester.pumpAndSettle();
        expect(shown(tester), hasLength(expected));
      });
    }

    testWidgets('after the stories of the species, before «Per tutti gli animali»',
        (tester) async {
      await open(tester, {'Rettili e anfibi': 1, 'Generale': 4});
      await tester.tap(find.text('Rettili e anfibi'));
      await tester.pumpAndSettle();
      double top(Finder finder) => tester.getTopLeft(finder).dy;
      final general = top(find.byKey(const ValueKey('news-general-title')));
      expect(top(find.byType(PetNewsCard).first), lessThan(top(find.byType(DidYouKnowTile).first)));
      expect(top(find.byType(DidYouKnowTile).last), lessThan(general));
      expect(find.byType(PetNewsCard), findsNWidgets(3), reason: 'six cards in all');
    });

    testWidgets('the refresh changes them', (tester) async {
      await open(tester, {'Generale': 4});
      await tester.tap(find.text('Rettili e anfibi'));
      await tester.pumpAndSettle();
      final before = shown(tester);
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();
      expect(shown(tester), hasLength(3));
      expect(shown(tester).intersection(before), isEmpty);
    });

    testWidgets('no story at all (no connection): the cards are there in «Tutti» too',
        (tester) async {
      await open(tester, const {});
      expect(shown(tester), hasLength(3));
    });

    testWidgets('a tap opens the whole note with its source and the link', (tester) async {
      await open(tester, const {});
      final id = shown(tester).first;
      await tester.tap(find.text('Titolo $id'));
      await tester.pumpAndSettle();
      expect(find.text('Testo $id.'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('did-you-know-source-line'))).data,
        'Fonte: Ente di prova, «Pagina di prova», letta il 24 dicembre 2026; '
        'fatti riassunti da Quokka.',
      );
      expect(find.byKey(const ValueKey('did-you-know-open-source')), findsOneWidget);
    });
  });

  testWidgets('every note, in every language, fits a narrow phone with large text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final language in ['it', 'en', 'es', 'fr', 'de']) {
      AppLocaleHolder.current = Locale(language);
      for (final card in (await tester.runAsync(() => _real(language: language)))!) {
        await tester.pumpWidget(MaterialApp(
          key: ValueKey('$language ${card.id}'),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(children: [DidYouKnowTile(card: card), DidYouKnowSheet(card: card)]),
          ),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$language ${card.id}');
      }
    }
  });

  for (final text in [1.0, 1.3]) {
    testWidgets('every card fits the height of Home\'s row, 320 wide, text $text',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final language in ['it', 'en', 'es', 'fr', 'de']) {
        AppLocaleHolder.current = Locale(language);
        for (final card in (await tester.runAsync(() => _real(language: language)))!) {
          await tester.pumpWidget(MaterialApp(
            key: ValueKey('$language ${card.id}'),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
              child: child!,
            ),
            home: Scaffold(
              body: ListView(children: [
                HomeNewsCarousel(cards: [DidYouKnowTile.tall(card: card)]),
              ]),
            ),
          ));
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$language ${card.id}');
          if (text == 1) {
            final title = tester.renderObject<RenderParagraph>(find.text(card.title));
            expect(title.didExceedMaxLines, isFalse, reason: '$language ${card.title}');
          }
        }
      }
    });
  }
}
