import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// News reach the app only through our backend's GET /news: the client never
/// calls a news or RSS service itself (a re-merge once brought back Google
/// News through rss2json).
void main() {
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  test('no news or RSS host appears in the app code', () {
    for (final file in sources) {
      final text = file.readAsStringSync();
      for (final host in ['news.google.', 'rss2json', 'feeds.feedburner']) {
        expect(text, isNot(contains(host)), reason: '${file.path} mentions $host');
      }
    }
  });

  test('the app reaches no outside host beyond the known ones', () {
    // Everything else goes through our backend. A new host goes here only
    // with a reason (and, if it receives data, a row in the vendor list).
    const known = {
      'tile.openstreetmap.org', // map tiles
      'www.openstreetmap.org', // attribution link
      'www.google.com', // directions handed to Google Maps
      'docs.overturemaps.org', // data-source credit links
      'opendata.comune.bologna.it',
      'dati.comune.milano.it',
      'aperto.comune.torino.it',
      // License texts linked next to the data (CC BY 4.0, ODbL, CDLA): opened in the browser.
      'creativecommons.org',
      'opendatacommons.org',
      'cdla.dev',
      // Apache License 2.0 and the notice of Foursquare, part of Overture's places: the same.
      'www.apache.org',
      'opensource.foursquare.com',
      // Subscription management: links handed to the system (App Store, Google Play
      // and the Quokka account page), nothing is sent to them by the app.
      'apps.apple.com',
      'play.google.com',
      'quokkapet.net',
      // Official show calendars of the clubs (official_calendars.dart, approved on
      // 24/12/2026): opened in the browser on tap, no request and no data from the app.
      'www.enci.it',
      'www.fci.be',
      'www.vdh.de',
      'dogsaustralia.org.au',
      'cfa.org',
      'www.gccfcats.org',
      'www.westminsterkennelclub.org',
    };
    final hosts = <String>{};
    for (final file in sources) {
      hosts.addAll(RegExp(r'https?://([a-zA-Z0-9.-]+)')
          .allMatches(file.readAsStringSync())
          .map((match) => match.group(1)!));
    }
    expect(hosts.difference(known), isEmpty);
  });

  test('the backend repository is the only news repository', () {
    final implementations = <String>[];
    for (final file in sources) {
      final matches = RegExp(r'class (\w+)[^{]*\b(?:implements|extends) PetNewsRepository\b')
          .allMatches(file.readAsStringSync());
      implementations.addAll(matches.map((match) => match.group(1)!));
    }
    expect(implementations, ['BackendPetNewsRepository']);
  });
}
