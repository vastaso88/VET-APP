import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_edition.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

/// The owner, 13/12/2026: «concentriamoci sulle notizie positive oltre a quelle istituzionali».
/// The server sends a tone with each story; the Home and «Tutti» show the positive ones first,
/// then the institutional ones, then the rest.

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

PetNewsItem _item(String species, String title, String tone, {int hoursAgo = 0}) {
  return PetNewsItem(
    species: species,
    title: title,
    extract: 'Fonte',
    sourceUrl: 'https://example.com/$species/$title',
    publishedAt: DateTime(2026, 12, 13, 12).subtract(Duration(hours: hoursAgo)),
    tone: tone,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    BackendPetNewsRepository.resetCache();
  });

  test('the tone is read from the server, and a server with none gives neutral', () async {
    const body = '{"country":"IT","categories":{"Cane":['
        '{"title":"Adottato","source":"Fonte","url":"https://example.com/a","tone":"positive"},'
        '{"title":"Vecchio server","source":"Fonte","url":"https://example.com/b"}'
        ']},"stale":false}';
    final repository = BackendPetNewsRepository(
      client: MockClient((_) async => http.Response(body, 200)),
      configLoader: const _Config(),
      editionProvider: () => petNewsEditionFor('it', 'IT'),
    );
    final items = await repository.fetchForSpecies('Cane');
    expect({for (final i in items) i.title: i.tone},
        {'Adottato': 'positive', 'Vecchio server': 'neutral'});
  });

  test('on the Home a positive story comes before a newer neutral one', () {
    final slots = selectHomeNewsSlots(
      nonGenericCategories: ['Cane', 'Generale', 'Generale'],
      poolByCategory: {
        'Cane': [
          _item('Cane', 'Neutra recente', 'neutral'),
          _item('Cane', 'Positiva di ieri', 'positive', hoursAgo: 20),
        ],
        'Generale': [
          _item('Generale', 'Istituzionale', 'institutional', hoursAgo: 5),
          _item('Generale', 'Neutra generale', 'neutral'),
          _item('Generale', 'Positiva generale', 'positive', hoursAgo: 30),
        ],
      },
    );
    final titles = slots.map((i) => i.title).toList();
    expect(titles, contains('Positiva di ieri'));
    expect(titles, isNot(contains('Neutra recente')));
    // the generic slot takes the positive story, the next ones the institutional one
    expect(slots[2].title, 'Positiva generale');
    expect(titles, contains('Istituzionale'));
  });

  test('in «Tutti» the positive stories come first, then the institutional ones', () {
    final candidates = [
      for (var i = 0; i < 4; i++) _item('Cane', 'Neutra $i', 'neutral'),
      _item('Gatto', 'Positiva', 'positive'),
      _item('Gatto', 'Istituzionale', 'institutional'),
      _item('Generale', 'Generale neutra', 'neutral'),
    ];
    for (var seed = 0; seed < 20; seed++) {
      final picked = pickNewsCards(
        candidates: candidates,
        count: 3,
        random: Random(seed),
        requireGeneric: false,
      );
      expect(picked.first.title, 'Positiva', reason: 'seed $seed');
      expect(picked[1].title, 'Istituzionale', reason: 'seed $seed');
    }
  });

  test('positiveFirst keeps the order inside each group', () {
    final items = [
      _item('Cane', 'n1', 'neutral'),
      _item('Cane', 'p1', 'positive'),
      _item('Cane', 'n2', 'neutral'),
      _item('Cane', 'p2', 'positive'),
      _item('Cane', 'i1', 'institutional'),
    ];
    expect(positiveFirst(items).map((i) => i.title), ['p1', 'p2', 'i1', 'n1', 'n2']);
  });
}
