import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_disk_cache.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_edition.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

class _Config extends AppRuntimeConfigLoader {
  const _Config();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
    environment: AppEnvironment.development,
    appName: 'QA',
    apiBaseUrl: 'https://news.example.invalid',
    supabaseUrl: '',
    supabaseAnonKey: '',
    logLevel: 'INFO',
    enableTelemetry: false,
  );
}

class _NoDisk extends PetNewsDiskCache {
  const _NoDisk();

  @override
  Future<({String body, DateTime savedAt})?> load({DateTime? now}) async => null;

  @override
  Future<void> save(String body, DateTime at) async {}
}

void main() {
  test('only first-party explicitly authorized summary is exposed', () async {
    BackendPetNewsRepository.resetCache();
    addTearDown(BackendPetNewsRepository.resetCache);
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      expect(request.url.host, 'news.example.invalid');
      expect(request.url.path, '/news');
      return http.Response(jsonEncode({
        'country': 'IT',
        'categories': {
          'Gatto': [
            {
              'title': 'Authorized example',
              'url': 'https://example.com/authorized',
              'source': 'Publisher',
              'authorized_summary': '  An authorized plain-text sample.  ',
              'description': 'Do not expose unrelated feed text',
            },
            {
              'title': 'Headline only',
              'url': 'https://example.com/headline',
              'source': 'Publisher',
              'summary': 'Unmarked summary',
              'description': 'Unmarked RSS text',
            },
            {
              'title': 'Invalid field',
              'url': 'https://example.com/invalid',
              'source': 'Publisher',
              'authorized_summary': {'html': '<p>not plain text</p>'},
            },
          ],
        },
      }), 200);
    });
    addTearDown(client.close);
    final repo = BackendPetNewsRepository(
      client: client,
      configLoader: const _Config(),
      diskCache: const _NoDisk(),
      editionProvider: () => petNewsEditionFor('it', 'IT'),
    );
    final items = await repo.fetchForSpecies('Gatto', limit: 3);
    expect(requests, 1);
    expect(items, hasLength(3));
    expect(items.first.authorizedSummary, 'An authorized plain-text sample.');
    expect(items.first.extract, 'Publisher');
    expect(items[1].authorizedSummary, isNull);
    expect(items[2].authorizedSummary, isNull);
  });
}
