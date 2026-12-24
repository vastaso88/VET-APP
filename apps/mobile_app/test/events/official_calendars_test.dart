import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/events/domain/official_calendars.dart';
import 'package:vet_app_mobile/features/events/presentation/widgets/official_calendars_card.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

void main() {
  test('the links are exactly the approved ones (Normativa, 24/12/2026)', () {
    expect(officialCalendars.map((c) => c.url), [
      'https://www.enci.it/manifestazioni-ed-eventi/calendario-esposizioni',
      'https://www.fci.be/en/schedules/',
      'https://www.vdh.de/ausstellungen/karte/jahr/2026/',
      'https://cfa.org/shows-events/',
      'https://dogsaustralia.org.au/members/events/national-events/',
      'https://dogsaustralia.org.au/members/events/fci-international-shows-cacib/',
      'https://www.gccfcats.org/',
      'https://www.westminsterkennelclub.org/',
    ]);
  });

  test('a club whose terms forbid deep links gets its home page only', () {
    for (final calendar in officialCalendars) {
      final isHome = calendar.uri.path.isEmpty || calendar.uri.path == '/';
      expect(calendar.homeOnly, isHome, reason: calendar.name);
    }
    expect(
      officialCalendars.where((c) => c.homeOnly).map((c) => c.name),
      ['GCCF', 'Westminster Kennel Club'],
    );
  });

  test('a calendar with a year in its address is hidden once that year has passed', () {
    final vdh = officialCalendars.singleWhere((c) => c.name == 'VDH');
    expect(vdh.url, contains('/jahr/${vdh.yearInPath}/'), reason: 'the year is the one in the path');

    expect(currentCalendars(officialCalendars, DateTime(2026, 12, 31)), contains(vdh));
    final in2027 = currentCalendars(officialCalendars, DateTime(2027, 1, 1));
    expect(in2027, isNot(contains(vdh)));
    expect(in2027, hasLength(officialCalendars.length - 1));
    for (final calendar in officialCalendars.where((c) => c.yearInPath == null)) {
      expect(RegExp(r'/20\d\d/').hasMatch(calendar.url), isFalse, reason: calendar.url);
    }
  });

  test('no tracking, no PDF, no host whose terms were not read', () {
    const excludedHosts = [
      'show.enci.it',
      'ecat.cfa.org',
      'rsce.es',
      'centrale-canine.fr',
      'royalkennelclub.com',
      'thekennelclub.org.uk',
      'crufts.org.uk',
      'akc.org',
    ];
    for (final calendar in officialCalendars) {
      final uri = calendar.uri;
      expect(uri.scheme, 'https', reason: calendar.url);
      expect(uri.query, isEmpty, reason: calendar.url);
      expect(uri.fragment, isEmpty, reason: calendar.url);
      expect(uri.path.toLowerCase().endsWith('.pdf'), isFalse, reason: calendar.url);
      for (final host in excludedHosts) {
        expect(uri.host == host || uri.host.endsWith('.$host'), isFalse, reason: calendar.url);
      }
    }
  });

  testWidgets('each club is a link with its name in letters, opened outside the app',
      (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OfficialCalendarsCard(
              onOpen: (url) async => opened.add(url),
              today: DateTime(2026, 12, 24),
            ),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(OfficialCalendarsCard));

    expect(find.text(context.l10n.eventsCalendarsTitle), findsOneWidget);
    expect(find.text('Dogs Australia'), findsNWidgets(2));
    expect(find.byType(Image), findsNothing, reason: 'names, never logos');
    expect(find.text('Australia · Esposizione canina · Nazionale'), findsOneWidget);
    expect(find.text('Regno Unito · Esposizione felina · Sito principale'), findsOneWidget);
    expect(find.text('Internazionale · Esposizione canina'), findsOneWidget);

    await tester.tap(find.text('VDH'));
    await tester.pump();

    expect(opened, [Uri.parse('https://www.vdh.de/ausstellungen/karte/jahr/2026/')]);
  });
}
