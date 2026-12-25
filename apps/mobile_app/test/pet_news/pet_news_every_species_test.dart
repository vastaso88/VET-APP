import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/for_all_animals.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_edition.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/pet_news_card.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

/// The owner, 24/12/2026: «non ci sono notizie se non per cani, gatti». A species without
/// stories shows those for every animal, also with a server that leaves «Generale» empty.
/// The headlines are made up.

class _Config extends AppRuntimeConfigLoader {
  const _Config();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
        environment: AppEnvironment.development,
        appName: 'test',
        apiBaseUrl: 'http://api.test',
        supabaseUrl: '',
        supabaseAnonKey: '',
        logLevel: 'INFO',
        enableTelemetry: false,
      );
}

Map<String, Object> _raw(String title, String id) => {
      'title': title,
      'source': 'Fonte',
      'url': 'https://example.com/$id',
      'published_at': '2026-12-2${id.length % 5}T10:00:00+00:00',
      'tone': 'neutral',
    };

final _fireworks = _raw('Botti: dieci consigli per cani e gatti', 'botti');
final _puppy = _raw('Un cucciolo sotto l’albero di Natale', 'cucciolo');

/// The answer of the server in use before the change: «Generale» is there, and empty.
final _oldAnswer = <String, Object>{
  'country': 'IT',
  'categories': {
    'Cane': [_raw('Il cane e la neve', 'neve'), _fireworks, _puppy],
    'Gatto': [_fireworks, _puppy, _raw('Il gatto viaggiatore', 'gatto')],
    'Piccoli mammiferi': [_raw('Il criceto dorme di giorno', 'criceto')],
    'Uccello': <Object>[],
    'Generale': <Object>[],
  },
};

void main() {
  var requests = 0;

  BackendPetNewsRepository repository(Object answer) => BackendPetNewsRepository(
        client: MockClient((_) async {
          requests++;
          return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
        }),
        configLoader: const _Config(),
        editionProvider: () => petNewsEditionFor('it', 'IT'),
      );

  setUp(() {
    requests = 0;
    SharedPreferences.setMockInitialValues({});
    BackendPetNewsRepository.resetCache();
  });

  group('isForAllAnimals', () {
    for (final title in [
      'Botti: dieci consigli per cani e gatti',
      'Idee regalo per chi ama gli animali',
      'In aereo con animali domestici',
      'Caldo, proteggere gli animali',
      'Tutti gli animali di casa sentono la festa',
    ]) {
      test('yes: $title', () => expect(isForAllAnimals(title), isTrue));
    }
    for (final title in [
      'Il cane e la neve',
      'Natale con un gatto: i cibi da evitare',
      'Microchip per i gatti: che cosa cambia per gli animali',
      'Cani e gatti: come vivono insieme',
      'Il gatto e la capra di Natale',
      'Caldo, gli animali selvatici cercano acqua',
      'Un cucciolo sotto l’albero di Natale',
      'La vita segreta degli animali',
    ]) {
      test('no: $title', () => expect(isForAllAnimals(title), isFalse));
    }
    test('no species in the title, but told of more than one by the server', () {
      expect(isForAllAnimals('Un cucciolo sotto l’albero di Natale', categories: 2), isTrue);
      expect(isForAllAnimals('Un cucciolo ritrovato', categories: 2), isFalse);
    });
  });

  test('an old server: «Generale» is filled from the titles, each link once, one request',
      () async {
    final news = repository(_oldAnswer);
    final all = await Future.wait([
      for (final category in allPetNewsCategories) news.fetchForSpecies(category, limit: 12),
    ]);
    final general = all.last;
    expect(general.map((i) => i.sourceUrl).toSet(),
        {'https://example.com/botti', 'https://example.com/cucciolo'});
    expect(general, hasLength(2));
    expect(general.every((i) => i.species == petNewsGeneralCategory), isTrue);
    expect(all.first, hasLength(3), reason: 'the story stays with the dogs too');
    expect(requests, 1);
  });

  test('a new server that already files a story under «Generale» gives no copy', () async {
    final news = repository({
      'country': 'IT',
      'categories': {
        'Cane': [_fireworks],
        'Generale': [_fireworks],
      },
    });
    expect(await news.fetchForSpecies(petNewsGeneralCategory, limit: 12), hasLength(1));
  });

  test('the copy kept on the phone by the version before is read with the same rule', () async {
    await repository(_oldAnswer).fetchForSpecies('Cane');
    await pumpEventQueue();
    BackendPetNewsRepository.resetCache();
    BackendPetNewsRepository.retryPause = Duration.zero;
    final offline = BackendPetNewsRepository(
      client: MockClient((_) async => http.Response('', 500)),
      configLoader: const _Config(),
      editionProvider: () => petNewsEditionFor('it', 'IT'),
    );
    expect(await offline.fetchForSpecies(petNewsGeneralCategory, limit: 12), hasLength(2));
  });

  group('on the Home', () {
    PetNewsItem story(String species) => PetNewsItem(
        species: species, title: species, extract: '', sourceUrl: 'https://example.com/$species');
    final pools = {
      for (final species in ['Cane', 'Gatto', 'Pesce', 'Altro', 'Generale']) species: [story(species)],
      'Uccello': <PetNewsItem>[],
    };

    test('a species without stories leaves its place to «Generale»', () {
      expect(
        homeNewsCategories(
            owned: ['Uccello', 'Cane'], poolByCategory: pools, today: DateTime(2026, 12, 24)),
        ['Cane', 'Generale', 'Generale'],
      );
    });

    test('with more than three species every one has its day', () {
      final seen = <String>{};
      for (var day = 1; day <= 4; day++) {
        final chosen = homeNewsCategories(
          owned: ['Uccello', 'Cane', 'Gatto', 'Pesce', 'Altro'],
          poolByCategory: pools,
          today: DateTime(2026, 12, day),
        );
        expect(chosen.toSet(), hasLength(3));
        seen.addAll(chosen);
      }
      expect(seen, {'Cane', 'Gatto', 'Pesce', 'Altro'});
    });
  });

  test('an old server and any owner: a general story is always on the Home', () async {
    final news = repository(_oldAnswer);
    final pools = {
      for (final category in allPetNewsCategories)
        category: await news.fetchForSpecies(category, limit: petNewsPoolLimitPerCategory),
    };
    for (final owned in [
      <String>[],
      ['Uccello'],
      ['Cane'],
      ['Cane', 'Gatto', 'Piccoli mammiferi'],
      ['Cane', 'Gatto', 'Piccoli mammiferi', 'Uccello', 'Pesce'],
    ]) {
      final shown = selectHomeNewsSlots(
        nonGenericCategories: homeNewsCategories(
          owned: owned,
          poolByCategory: pools,
          today: DateTime(2026, 12, 24),
        ),
        poolByCategory: pools,
      );
      expect(shown.any((item) => item.species == petNewsGeneralCategory), isTrue,
          reason: '$owned');
      expect({for (final item in shown) item.sourceUrl}, hasLength(shown.length));
    }
  });

  group('the News page', () {
    Future<void> open(WidgetTester tester, Object answer) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NewsFeedPage(repository: repository(answer)),
      ));
      await tester.pumpAndSettle();
    }

    List<String> links(WidgetTester tester) => [
          for (final card in tester.widgetList<PetNewsCard>(find.byType(PetNewsCard)))
            card.item.sourceUrl,
        ];

    testWidgets('«Tutti» shows each story once, the general one as general', (tester) async {
      await open(tester, _oldAnswer);
      expect(links(tester), hasLength(5));
      expect(links(tester).toSet(), hasLength(5));
      expect(find.byKey(const ValueKey('news-general-title')), findsNothing);
      final cards = tester.widgetList<PetNewsCard>(find.byType(PetNewsCard));
      expect(cards.where((c) => c.item.species == petNewsGeneralCategory), hasLength(2));
    });

    testWidgets('«Generale» comes right after «Tutti», and shows its stories', (tester) async {
      await open(tester, _oldAnswer);
      final chip = find.text('Generale').first;
      double left(Finder finder) => tester.getTopLeft(finder.first).dx;
      expect(left(chip), greaterThan(left(find.text('Tutti'))));
      expect(left(chip), lessThan(left(find.text('Cane'))));
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(links(tester).toSet(), {'https://example.com/botti', 'https://example.com/cucciolo'});
    });

    testWidgets('a species without stories: those for every animal, under their title',
        (tester) async {
      await open(tester, _oldAnswer);
      await tester.tap(find.text('Uccello'));
      await tester.pumpAndSettle();
      expect(find.text('Per tutti gli animali'), findsOneWidget);
      expect(links(tester), hasLength(2));
      expect(requests, 1);
    });

    testWidgets('a species with one story: that one first, then the general ones', (tester) async {
      await open(tester, _oldAnswer);
      await tester.tap(find.text('Piccoli mammiferi'));
      await tester.pumpAndSettle();
      expect(links(tester).first, 'https://example.com/criceto');
      expect(links(tester), hasLength(3));
      final title = tester.getTopLeft(find.byKey(const ValueKey('news-general-title'))).dy;
      expect(title, greaterThan(tester.getTopLeft(find.byType(PetNewsCard).first).dy));
    });

    testWidgets('a species with enough stories has no other title', (tester) async {
      await open(tester, _oldAnswer);
      await tester.tap(find.text('Cane'));
      await tester.pumpAndSettle();
      expect(links(tester), hasLength(3));
      expect(find.byKey(const ValueKey('news-general-title')), findsNothing);
    });
  });
}
