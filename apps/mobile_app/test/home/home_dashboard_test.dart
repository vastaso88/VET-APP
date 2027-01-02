import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_portrait.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/design_system/tokens/app_text_styles.dart';
import 'package:vet_app_mobile/features/activities/presentation/pages/activities_page.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_ask_quokka_band.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_news_section.dart';
import 'package:vet_app_mobile/features/pet_news/data/did_you_know_repository.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/did_you_know_card.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/reminders/presentation/widgets/kind_sign.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_cards_repository.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_card.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/island/quokka_face.dart';

/// Wednesday 25 November 2026, at lunch time: the day of the approved draft.
final _now = DateTime(2026, 11, 25, 12, 30);

PetProfile _pet(
  String id,
  String name, {
  String species = 'Gatto',
  String breed = '',
  Color identityColor = AppIdentityColors.amber,
  bool isMemorial = false,
}) =>
    PetProfile(
      id: id,
      name: name,
      species: species,
      breed: breed,
      birthDateLabel: '',
      sex: 'Sconosciuto',
      weightLabel: '',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: name[0],
      accentColor: PetDemoStore.optionForSpecies(species).accentColor,
      identityColor: identityColor,
      isMemorial: isMemorial,
    );

final _lilla = _pet('lilla', 'Lilla');
final _ciuffo = _pet(
  'ciuffo',
  'Ciuffo',
  species: 'Piccoli mammiferi',
  breed: 'Coniglio nano',
  identityColor: AppIdentityColors.violet,
);

ReminderEntry _reminder(String id, String title, PetProfile pet, DateTime dueAt) => ReminderEntry(
      id: id,
      petName: pet.name,
      petId: pet.id,
      title: title,
      kind: EventKind.spot,
      dueAt: dueAt,
    );

final _draftReminders = [
  _reminder('1', 'Visita di controllo', _ciuffo, DateTime(2026, 11, 25, 17, 30)),
  _reminder('2', 'Spazzolata', _lilla, DateTime(2026, 11, 25, 11)),
  _reminder('3', 'Antiparassitario', _lilla, DateTime(2026, 11, 26, 9)),
  _reminder('4', 'Pesata', _ciuffo, DateTime(2026, 11, 28)),
  _reminder('5', 'Vaccino', _lilla, DateTime(2026, 11, 30, 10)),
];

PetNewsItem _story(String species, String title, {String source = 'Fonte di esempio', DateTime? at}) =>
    PetNewsItem(
      species: species,
      title: title,
      extract: source,
      sourceUrl: 'https://example.com/$title',
      publishedAt: at ?? DateTime(2026, 11, 25, 9),
    );

final _news = {
  'Gatto': [_story('Gatto', 'Il gatto anziano che cambia abitudini')],
  'Piccoli mammiferi': [
    _story('Piccoli mammiferi', 'Conigli e inverno', at: DateTime(2026, 11, 24, 9)),
  ],
  'Generale': [
    _story('Generale', 'Adozioni in aumento nei rifugi', at: DateTime(2026, 11, 23, 9)),
    _story('Generale', 'Il giorno dedicato agli animali', at: DateTime(2026, 11, 22, 9)),
  ],
};

class _NewsRepository implements PetNewsRepository {
  _NewsRepository(this.byCategory);

  Map<String, List<PetNewsItem>> byCategory;
  Object? error;

  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async {
    final failure = error;
    if (failure != null) throw failure;
    return (byCategory[species] ?? const <PetNewsItem>[]).take(limit).toList();
  }
}

class _Reminders extends RemindersRepository {
  _Reminders(this.load);

  Future<List<ReminderEntry>> Function() load;

  /// How many times Home asked for the reminders.
  int reads = 0;

  @override
  Future<List<ReminderEntry>> loadActiveReminders() {
    reads++;
    return load();
  }
}

class _NoTravelCards implements TravelCardsRepository {
  @override
  Future<List<TravelCard>> fetchAll() async => const [];
}

/// Puts [pets] in the shared store, as read from the server.
void _seedPets(List<PetProfile> pets) {
  final store = PetDemoStore.instance;
  store.debugOwnerId = () => 'owner';
  store.debugFetchRows = (_) async => [for (final pet in pets) store.petToRow(pet, 'owner')];
}

Widget _app(Widget page, {Locale locale = const Locale('it')}) => MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // The same text scaling the app applies in app.dart.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final factor = (mq.size.width / referenceScreenWidth).clamp(0.85, 1.35);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: AppTextScaler(system: mq.textScaler, appFactor: factor),
          ),
          child: child!,
        );
      },
      home: page,
    );

/// The stories alone (the «Lo sapevi?» cards: test/pet_news/did_you_know_test.dart).
final _noCards = DidYouKnowRepository(read: () async => '{"animals":{},"cards":[]}');

Widget _home({
  DidYouKnowRepository? didYouKnow,
  _NewsRepository? news,
  _Reminders? reminders,
  Future<bool> Function(BuildContext)? noticeGate,
  ValueChanged<PetNewsItem>? onOpenNews,
  Locale locale = const Locale('it'),
}) =>
    _app(
      locale: locale,
      Scaffold(
        body: HomeDashboardPage(
          petNewsRepository: news ?? _NewsRepository(_news),
          didYouKnow: didYouKnow ?? _noCards,
          remindersRepository: reminders ?? _Reminders(() async => _draftReminders),
          noticeGate: noticeGate ?? (_) async => true,
          onOpenNews: onOpenNews,
          clock: () => _now,
        ),
      ),
    );

void _size(WidgetTester tester, Size size, {double text = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

/// Lets the pets, the news and the reminders land. Never settles: the app's
/// loader turns for ever.
Future<void> _load(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _tall = Size(390, 2400);

/// What the date in the sky says aloud: the whole date and the line of today.
String _spokenDate(WidgetTester tester) => tester
    .widget<Semantics>(find.byKey(const ValueKey('home-header-date')))
    .properties
    .label!;

/// A row of the block of today.
Finder _row(String id) => find.byKey(ValueKey('home-today-$id'));

/// One dot per story under the news cards (the cards themselves are built
/// only as they come into view).
Finder _newsDots() => find.descendant(
      of: find.byKey(const ValueKey('home-news-dots')),
      matching: find.byType(AnimatedContainer),
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppLocaleHolder.current = const Locale('it');
    PetDemoStore.instance.reset();
    ChatDemoStore.instance.reset();
    await ReminderAnswersStore.instance.clear();
  });

  tearDown(() {
    PetDemoStore.instance
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset();
    ChatDemoStore.instance.reset();
  });

  group('sections', () {
    testWidgets('the island, today, news, Chiedi a Quokka: in this order, and nothing else',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final tops = [
        for (final text in [
          'Buongiorno, Ospite',
          'Novembre 2026',
          'ADESSO · 11:00',
          'Curiosità per i tuoi animali',
          'Scopri altre notizie',
          'Chiedi a Quokka',
        ])
          tester.getTopLeft(find.text(text)).dy,
      ];
      expect(tops, List.of(tops)..sort());
      expect(tops.toSet(), hasLength(tops.length));
      expect(find.text('I tuoi animali'), findsNothing);
      expect(find.byType(MonthDayCell), findsNothing);
    });

    testWidgets('the reminders are read once for the header and the block of today',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      final reminders = _Reminders(() async => _draftReminders);
      await tester.pumpWidget(_home(reminders: reminders));
      await _load(tester);

      expect(_spokenDate(tester), contains('Oggi: 2 cose da fare'));
      expect(find.byKey(const ValueKey('home-now')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-today')), findsOneWidget);
      expect(reminders.reads, 1);

      // A change of the reminders anywhere reads them again, once.
      RemindersRepository.changes.value++;
      await _load(tester);
      expect(reminders.reads, 2);
    });

    testWidgets('"Vicino a me" is not on Home any more; it is in Attività', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.text('Vicino a me'), findsNothing);

      await tester.pumpWidget(_app(ActivitiesPage(travelCardsRepository: _NoTravelCards())));
      await tester.pump();
      expect(find.text('Vicino a me'), findsOneWidget);
    });
  });

  group('header', () {
    testWidgets('the landscape with the date in it, the greeting and the quokka', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final header = find.byKey(const ValueKey('home-header'));
      for (final text in ['Buongiorno, Ospite', 'MERCOLEDÌ', '25', 'Novembre 2026']) {
        expect(find.descendant(of: header, matching: find.text(text)), findsOneWidget);
      }
      // Aloud, the date is one thing, with the line about today.
      expect(_spokenDate(tester), 'Mercoledì 25 novembre. Oggi: 2 cose da fare');
      expect(find.descendant(of: header, matching: find.byType(IslandLandscape)), findsWidgets);
      expect(tester.getSize(header).width, _tall.width);
      final face = find.descendant(of: header, matching: find.byType(QuokkaFace));
      expect(tester.widget<QuokkaFace>(face).mood, QuokkaMood.smile);
      expect(tester.getSize(face).width, 64);
      // Today's two activities stand on the way of the sun.
      expect(find.descendant(of: header, matching: find.byType(PetRingAvatar)), findsNWidgets(2));
    });

    testWidgets('a tap on the date opens the calendar', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      await _tap(tester, find.byKey(const ValueKey('home-header-date')));
      expect(find.byType(RemindersCalendarPage), findsOneWidget);
    });

    testWidgets('nothing today, all done, or not read: what the line says', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);
      expect(find.text('Oggi niente in calendario'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _reminder('d', 'Spazzolata', _lilla, DateTime(2026, 11, 25, 11)).copyWith(isDone: true),
        ]),
      ));
      await _load(tester);
      expect(find.text('Oggi: tutto fatto'), findsOneWidget);
      expect(tester.widget<QuokkaFace>(find.byType(QuokkaFace).first).mood, QuokkaMood.happy);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(reminders: _Reminders(() async => throw Exception('offline'))));
      await _load(tester);
      expect(find.byKey(const ValueKey('home-header-today')), findsNothing);
      expect(_spokenDate(tester), 'Mercoledì 25 novembre');
    });
  });

  group('Adesso', () {
    testWidgets('the first reminder of today not done yet, with its animal and time',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final card = find.byKey(const ValueKey('home-now'));
      // 11:00 has passed at 12:30, but it is still to be done.
      expect(find.descendant(of: card, matching: find.text('Spazzolata')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('ADESSO · 11:00')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Lilla')), findsOneWidget);
      final avatar = find.descendant(of: card, matching: find.byType(PetRingAvatar));
      expect(avatar, findsOneWidget);
      final ring = tester.widget<Container>(
        find.descendant(of: avatar, matching: find.byType(Container)).first,
      );
      expect(((ring.decoration! as BoxDecoration).border! as Border).top.color, AppIdentityColors.amber);
      final ground = tester.widget<Material>(
        find.descendant(of: card, matching: find.byType(Material)).first,
      );
      expect(ground.color, AppColors.sea);
      expect(tester.getSize(find.byKey(const ValueKey('home-now-done'))).height,
          greaterThanOrEqualTo(48));
    });

    testWidgets('a done one gives way to the next; the discs say how much is done',
        (tester) async {
      final handle = tester.ensureSemantics();
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _draftReminders[0],
          _draftReminders[1].copyWith(isDone: true),
          _reminder('6', 'Pappa', _lilla, DateTime(2026, 11, 25, 19)),
        ]),
      ));
      await _load(tester);

      final card = find.byKey(const ValueKey('home-now'));
      expect(find.descendant(of: card, matching: find.text('Visita di controllo')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('PROSSIMO · 17:30')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Spazzolata')), findsNothing);
      // The rows keep their place, in order of time: done or not, none moves.
      expect(find.descendant(of: _row('done-2'), matching: find.text('Spazzolata')), findsOneWidget);
      expect(tester.getTopLeft(_row('done-2')).dy, lessThan(tester.getTopLeft(_row('6')).dy));
      final progress = tester.widget<Semantics>(find.byKey(const ValueKey('home-now-progress')));
      expect(progress.properties.label, '1 attività fatta su 3 oggi');
      expect(find.text('1 di 3 fatte'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('nothing today: the next one within 24 hours, else no card', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _reminder('t', 'Antiparassitario', _lilla, DateTime(2026, 11, 26, 9)),
        ]),
      ));
      await _load(tester);
      final card = find.byKey(const ValueKey('home-now'));
      expect(find.descendant(of: card, matching: find.text('Antiparassitario')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('PROSSIMO · DOMANI, 09:00')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-now-progress')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _reminder('l', 'Vaccino', _lilla, DateTime(2026, 11, 30, 10)),
        ]),
      ));
      await _load(tester);
      expect(find.byKey(const ValueKey('home-now')), findsNothing);
      expect(find.text('Oggi niente in calendario'), findsOneWidget);
    });

    testWidgets('today only a running course: no card, not the activity of tomorrow '
        '(col-telefono, 9 Dec)', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          ReminderEntry(
            id: 'cure',
            petName: 'Lilla',
            petId: 'lilla',
            title: 'Farmaco',
            kind: EventKind.course,
            dueAt: DateTime(2026, 11, 25),
            courseDurationDays: 3,
            doseTimes: const ['21:45'],
          ),
          _reminder('t', 'Antiparassitario', _lilla, DateTime(2026, 11, 26, 9)),
        ]),
      ));
      await _load(tester);

      expect(find.byKey(const ValueKey('home-now')), findsNothing);
      expect(find.text('Antiparassitario'), findsNothing);
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('home-dose-cure-20261125-2145')),
              matching: find.text('Farmaco')),
          findsOneWidget);
      expect(find.text('Lilla · 21:45', findRichText: true), findsOneWidget);
    });

    testWidgets('"Fatto" asks "Fatto?" as the reminders list does', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-now-done')));

      expect(find.text('Fatto?'), findsOneWidget);
      expect(find.text('Non fatto'), findsOneWidget);
    });

    testWidgets('the circle of a row asks "Fatto?" too', (tester) async {
      final handle = tester.ensureSemantics();
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final circle = find.bySemanticsLabel(RegExp('Visita di controllo\$'));
      expect(tester.getSize(circle).shortestSide, greaterThanOrEqualTo(48));
      await _tap(tester, circle);
      expect(find.text('Fatto?'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('every button is at least 48 px', (tester) async {
    _size(tester, const Size(320, 2400));
    _seedPets([_lilla, _ciuffo]);
    await tester.pumpWidget(_home());
    await _load(tester);
    for (final key in ['home-ask-quokka', 'home-now-done', 'home-news-more']) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      final box = tester.getSize(find.byKey(ValueKey(key)));
      expect(box.shortestSide, greaterThanOrEqualTo(48), reason: key);
    }
  });

  group('states', () {
    testWidgets('no animal: the invitation, no chat band', (tester) async {
      _size(tester, _tall);
      _seedPets(const []);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.text('Nessun pet ancora'), findsOneWidget);
      expect(find.text('Aggiungi un animale'), findsOneWidget);
      expect(find.byType(HomeAskQuokkaBand), findsNothing);
      expect(find.byKey(const ValueKey('home-today')), findsNothing, reason: 'no animal, no reminders');

      await _tap(tester, find.byKey(const ValueKey('home-add-pet')));
      expect(find.byType(PetCreatePage), findsOneWidget);
    });

    testWidgets('only animals in Ricordi: the soft wording, no push', (tester) async {
      _size(tester, _tall);
      _seedPets([_pet('nuvola', 'Nuvola', isMemorial: true)]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.text('Quando vorrai, potrai aggiungere un nuovo profilo.'), findsOneWidget);
      expect(find.text('Nessun pet ancora'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(HomeAskQuokkaBand), findsNothing);
      expect(find.byKey(const ValueKey('home-today')), findsNothing);
    });

    testWidgets('while the animals are read: the spinning animal, not "nessun pet"', (tester) async {
      _size(tester, _tall);
      final answer = Completer<List<dynamic>>();
      PetDemoStore.instance
        ..debugOwnerId = (() => 'owner')
        ..debugFetchRows = (_) => answer.future;
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await tester.pump();

      expect(find.byType(PetLoader), findsWidgets);
      expect(find.text('Nessun pet ancora'), findsNothing);

      answer.complete([PetDemoStore.instance.petToRow(_lilla, 'owner')]);
      await _load(tester);
      expect(find.byKey(const ValueKey('home-today')), findsOneWidget);
    });

    testWidgets('the animals cannot be read: it says so and "Riprova" asks again', (tester) async {
      _size(tester, _tall);
      var fail = true;
      PetDemoStore.instance
        ..debugOwnerId = (() => 'owner')
        ..debugFetchRows = (_) async {
          if (fail) throw Exception('offline');
          return [PetDemoStore.instance.petToRow(_lilla, 'owner')];
        };
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.text('Al momento non riesco a caricare i profili pet.'), findsOneWidget);
      expect(find.text('Nessun pet ancora'), findsNothing);

      fail = false;
      await _tap(tester, find.byKey(const ValueKey('home-pets-retry')));
      expect(find.byKey(const ValueKey('home-today')), findsOneWidget);
    });

    testWidgets('news: loading, unavailable with "Riprova", then the stories', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      final news = _NewsRepository(const {})..error = Exception('down');
      await tester.pumpWidget(_home(news: news));
      await _load(tester);

      expect(
        find.text('Curiosità non disponibili al momento. Riprova più tardi.'),
        findsOneWidget,
      );
      expect(find.byType(HomeNewsCard), findsNothing);

      news
        ..error = null
        ..byCategory = _news;
      await _tap(tester, find.byKey(const ValueKey('home-news-retry')));
      expect(find.byType(HomeNewsCard), findsWidgets);
      expect(_newsDots(), findsNWidgets(3));
    });

    testWidgets('news: only on other species, and nothing in general: shown with their name',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
        news: _NewsRepository({
          'Pesce': [_story('Pesce', 'Un acquario in salotto')],
        }),
      ));
      await _load(tester);
      expect(find.byType(HomeNewsCard), findsOneWidget);
      expect(find.text('Pesce'), findsOneWidget);
    });

    for (final (species, breed, stories, cards) in [
      ('Rettili e anfibi', 'Gecko leopardino', 0, 2),
      ('Cane', 'Beagle', 2, 2),
      ('Cane', 'Beagle', 4, 0),
    ]) {
      testWidgets('«Lo sapevi?»: $species with $stories stories, $cards cards', (tester) async {
        _size(tester, const Size(1400, 2400));
        _seedPets([_pet('p', 'Prova', species: species, breed: breed)]);
        await tester.pumpWidget(_home(
          didYouKnow: DidYouKnowRepository(
            read: () async => File(DidYouKnowRepository.asset).readAsStringSync(),
            clock: () => DateTime(2026, 12, 25),
          ),
          news: _NewsRepository({
            species: [for (var i = 0; i < stories; i++) _story(species, '$species $i')],
            'Generale': [for (var i = 0; i < 4; i++) _story('Generale', 'Per tutti $i')],
          }),
        ));
        await _load(tester);
        // The whole row, also what is not built because it is out of the screen.
        final row = tester.widget<HomeNewsCarousel>(find.byType(HomeNewsCarousel)).cards;
        final kinds = [
          for (final card in row) card is HomeNewsCard ? card.item.species : 'Lo sapevi?',
        ];
        expect(kinds.where((kind) => kind == 'Lo sapevi?'), hasLength(cards));
        if (cards > 0) {
          expect(kinds, [
            ...kinds.where((kind) => kind == species),
            for (var i = 0; i < cards; i++) 'Lo sapevi?',
            'Generale',
          ]);
        }
      });
    }

    testWidgets('no story at all: the cards, and «Riprova» for the stories', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
        didYouKnow: DidYouKnowRepository(
          read: () async => File(DidYouKnowRepository.asset).readAsStringSync(),
          clock: () => DateTime(2026, 12, 25),
        ),
        news: _NewsRepository(const {}),
      ));
      await _load(tester);
      expect(find.byType(DidYouKnowTile), findsWidgets);
      expect(find.byKey(const ValueKey('home-news-retry')), findsOneWidget);
    });

    testWidgets('the first animal added here: its stories at once (emulator, 25 Dec)',
        (tester) async {
      _size(tester, _tall);
      _seedPets([]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.text('Il gatto anziano che cambia abitudini'), findsNothing);

      PetDemoStore.instance.upsert(_lilla);
      await _load(tester);
      expect(find.text('Il gatto anziano che cambia abitudini'), findsOneWidget);
    });

    testWidgets('the reminders cannot be read: it says so and "Riprova" asks again', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      var fail = true;
      await tester.pumpWidget(_home(reminders: _Reminders(() async {
        if (fail) throw Exception('offline');
        return _draftReminders;
      })));
      await _load(tester);
      expect(find.text('Sincronizzazione promemoria fallita.'), findsOneWidget);

      fail = false;
      await _tap(tester, find.byKey(const ValueKey('home-today-retry')));
      expect(find.text('Spazzolata'), findsOneWidget);
    });
  });

  group('Chiedi a Quokka', () {
    testWidgets('one animal: a tap opens a new chat with it, with no question', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));

      expect(find.byType(SimpleDialog), findsNothing);
      final page = tester.widget<ChatConversationDetailPage>(
        find.byType(ChatConversationDetailPage),
      );
      expect(page.initialConversation?.petId, 'lilla');
      expect(ChatDemoStore.instance.countForPet('lilla'), 1);
    });

    testWidgets('more animals: it asks which one, and the chat is about that one', (tester) async {
      _size(tester, _tall);
      // The same name twice: the choice goes by animal, not by name.
      _seedPets([_lilla, _pet('lilla-2', 'Lilla', species: 'Cane')]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));
      expect(find.byType(SimpleDialog), findsOneWidget);
      expect(find.text('Per quale animale?'), findsOneWidget);
      expect(find.byType(ChatConversationDetailPage), findsNothing);

      await _tap(tester, find.byKey(const ValueKey('pick-pet-lilla-2')));
      final page = tester.widget<ChatConversationDetailPage>(
        find.byType(ChatConversationDetailPage),
      );
      expect(page.initialConversation?.petId, 'lilla-2');
    });

    testWidgets('leaving the question opens nothing and creates nothing', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);
      final before = ChatDemoStore.instance.conversations.length;

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));
      await tester.tapAt(const Offset(5, 5));
      await _load(tester);

      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.byType(ChatConversationDetailPage), findsNothing);
      expect(ChatDemoStore.instance.conversations.length, before);
    });

    testWidgets('the notice declined: no chat is left behind', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      var asked = 0;
      await tester.pumpWidget(_home(noticeGate: (_) async {
        asked++;
        return false;
      }));
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));

      expect(asked, 1);
      expect(find.byType(ChatConversationDetailPage), findsNothing);
      expect(ChatDemoStore.instance.countForPet('lilla'), 0);
      // And the band can be tapped again.
      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));
      expect(asked, 2);
    });

    testWidgets('the limit of chats per animal is the one of the Chat tab', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      for (var i = 0; i < ChatDemoStore.maxConversationsPerPet; i++) {
        ChatDemoStore.instance.startConversation(petId: 'lilla', petName: 'Lilla');
      }

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));

      expect(find.text('Limite chat raggiunto'), findsOneWidget);
      expect(find.byType(ChatConversationDetailPage), findsNothing);
      expect(
        ChatDemoStore.instance.countForPet('lilla'),
        ChatDemoStore.maxConversationsPerPet,
      );
    });

    testWidgets('from the choice of the animal until the chat opens the band is busy', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      final gate = Completer<bool>();
      await tester.pumpWidget(_home(noticeGate: (_) => gate.future));
      await _load(tester);
      final loader = find.descendant(
        of: find.byType(HomeAskQuokkaBand),
        matching: find.byType(PetLoader),
      );
      expect(loader, findsNothing);

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));
      await _tap(tester, find.byKey(const ValueKey('pick-pet-lilla')));
      // The notice (or the server) is slow: a sign, and no second tap.
      expect(find.byType(ChatConversationDetailPage), findsNothing);
      expect(loader, findsOneWidget);

      gate.complete(true);
      await _load(tester);
      expect(find.byType(ChatConversationDetailPage), findsOneWidget);
      expect(loader, findsNothing);
    });

    testWidgets('two quick taps open one chat', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      final gate = Completer<bool>();
      await tester.pumpWidget(_home(noticeGate: (_) => gate.future));
      await _load(tester);

      final band = find.byKey(const ValueKey('home-ask-quokka'));
      await tester.tap(band);
      await tester.tap(band);
      await tester.pump();
      gate.complete(true);
      await _load(tester);

      expect(ChatDemoStore.instance.countForPet('lilla'), 1);
    });
  });

  group('Oggi', () {
    testWidgets('in the block of today each activity has its sign', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-today')),
          matching: find.byType(ReminderKindSign),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('today: its activities by time, with the animal', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final panel = find.byKey(const ValueKey('home-today'));
      final first = find.descendant(of: panel, matching: find.text('Spazzolata'));
      final second = find.descendant(of: panel, matching: find.text('Visita di controllo'));
      expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
      expect(find.descendant(of: panel, matching: find.text('Ciuffo · 17:30', findRichText: true)),
          findsOneWidget);
      expect(find.text('Antiparassitario'), findsNothing, reason: 'that is tomorrow');
    });

    testWidgets('a day without activities today says so', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);
      expect(find.text('Oggi niente in calendario'), findsOneWidget);
    });

    testWidgets('an animal moved to Ricordi takes its activities away at once', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.text('Visita di controllo'), findsOneWidget);

      await PetDemoStore.instance.upsert(_ciuffo.copyWith(isMemorial: true));
      await _load(tester);

      expect(find.text('Visita di controllo'), findsNothing);
      expect(find.text('Spazzolata'), findsOneWidget);
    });

    testWidgets('a past reminder not done stays in Oggi as «In ritardo» until done (F9)',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
          reminders: _Reminders(() async => [
                _reminder('late', 'Vermifugo', _lilla, DateTime(2026, 11, 23, 9)),
              ])));
      await _load(tester);

      expect(find.text('Lilla · In ritardo', findRichText: true), findsOneWidget);
      expect(find.text('Vermifugo'), findsOneWidget);
      expect(find.text('Oggi: 1 cosa da fare'), findsOneWidget);
    });

    testWidgets('an animal\'s birthday is said, with no «Fatto» (F2)',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla.copyWith(birthDateLabel: '25 nov 2020')]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);

      expect(find.text('Buon compleanno, Lilla!'), findsOneWidget);
    });
  });

  group('what was done today stays in sight (owner, 25 Dec)', () {
    ReminderEntry weekly(DateTime due) => ReminderEntry(
          id: 'weekly',
          petName: 'Lilla',
          petId: 'lilla',
          title: 'Vitamine',
          kind: EventKind.recurring,
          dueAt: due,
          intervalUnit: IntervalUnit.days,
          intervalValue: 7,
        );
    Finder onTheArc() => find.descendant(
        of: find.byKey(const ValueKey('home-header')), matching: find.byType(PetRingAvatar));

    testWidgets('a repeating one, that has moved to its next date, is on the arc and in the '
        'list with its tick; a tap opens the real one', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      final next = weekly(DateTime(2026, 12, 2, 9));
      await tester.pumpWidget(_home(reminders: _Reminders(() async => [next])));
      await _load(tester);
      expect(onTheArc(), findsNothing);

      await ReminderAnswersStore.instance.add(AnsweredOccurrence(
          reminderId: 'weekly', dueAt: DateTime(2026, 11, 25, 9), at: _now, done: true));
      await _load(tester);
      expect(onTheArc(), findsOneWidget);
      expect(find.descendant(
              of: find.byKey(const ValueKey('home-header')),
              matching: find.byIcon(Icons.check_rounded)),
          findsOneWidget);
      expect(find.text('Lilla · 09:00', findRichText: true), findsOneWidget);
      expect(find.text('1 di 1 fatta'), findsOneWidget);

      await _tap(tester, _row('done-weekly'));
      expect(tester.widget<ReminderDetailPage>(find.byType(ReminderDetailPage)).reminder?.dueAt,
          next.dueAt);
    });

    testWidgets('one done and due again on the same day is there twice', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await ReminderAnswersStore.instance.add(AnsweredOccurrence(
          reminderId: 'weekly', dueAt: DateTime(2026, 11, 25, 9), at: _now, done: true));
      await tester.pumpWidget(_home(
          reminders: _Reminders(() async => [
                weekly(DateTime(2026, 11, 25, 18)),
                _reminder('first', 'Pappa', _lilla, DateTime(2026, 11, 25, 13)),
              ])));
      await _load(tester);
      expect(tester.takeException(), isNull);
      expect(_row('weekly'), findsOneWidget);
      expect(_row('done-weekly'), findsOneWidget);
      expect(onTheArc(), findsNWidgets(3));
    });

    testWidgets('a medicine at 8:00 and 20:00 is on the arc twice; a tap says only when and what',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      final course = ReminderEntry(
        id: 'course',
        petName: 'Lilla',
        petId: 'lilla',
        title: 'Antibiotico',
        note: 'Dopo il pasto',
        kind: EventKind.course,
        dueAt: DateTime(2026, 11, 25, 8),
        courseDurationDays: 5,
        doseTimes: const ['08:00', '20:00'],
      );
      await ReminderAnswersStore.instance.add(
          AnsweredOccurrence(reminderId: 'course', dueAt: course.dueAt, at: _now, done: true));
      await tester.pumpWidget(_home(reminders: _Reminders(() async => [course])));
      await _load(tester);
      expect(onTheArc(), findsNWidgets(2));
      // The first dose was given, the other is still to give.
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('home-header')),
              matching: find.byIcon(Icons.check_rounded)),
          findsOneWidget);

      await tester.tapAt(tester.getTopLeft(find.byKey(const ValueKey('home-day-arc'))) +
          const Offset(40, 60));
      await _load(tester);
      final popup = find.byKey(const ValueKey('home-day-popup'));
      final words = [
        for (final text in tester
            .widgetList<Text>(find.descendant(of: popup, matching: find.byType(Text))))
          text.data ?? text.textSpan!.toPlainText(),
      ];
      expect(words, [
        '08:00  Antibiotico',
        'Fatta alle 12:30',
        'Dopo il pasto',
        '20:00  Antibiotico',
        'Dopo il pasto',
      ]);
    });

    testWidgets('one without a time is on the arc too', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(
          reminders: _Reminders(() async => [
                ReminderEntry(
                  id: 'day',
                  petName: 'Lilla',
                  petId: 'lilla',
                  title: 'Spazzolata',
                  kind: EventKind.spot,
                  dueAt: DateTime(2026, 11, 25),
                  allDay: true,
                ),
              ])));
      await _load(tester);
      expect(onTheArc(), findsOneWidget);
    });
  });

  group('the header folds as the page goes up (owner, 25 Dec)', () {
    testWidgets('the greeting, the quokka and the two shores stay; the day goes', (tester) async {
      _size(tester, const Size(390, 720));
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);
      final header = find.byKey(const ValueKey('home-header'));
      final open = tester.getSize(header).height;

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
      // Until the stretch at the end of the page has gone too.
      for (var i = 0; i < 4; i++) {
        await _load(tester);
      }
      expect(tester.getTopLeft(header).dy, closeTo(0, 0.1));
      expect(tester.getSize(header).height, lessThan(open * 0.4));
      final bar = tester.getRect(header);
      final greeting = tester.getRect(find.text('Buongiorno, Ospite').first);
      final face = tester.getRect(find.descendant(of: header, matching: find.byType(QuokkaFace)));
      for (final part in [greeting, face]) {
        expect(part.top, greaterThanOrEqualTo(bar.top));
        expect(part.bottom, lessThanOrEqualTo(bar.bottom + 8));
      }
      expect(greeting.left, greaterThan(face.right));
      expect(find.byKey(const ValueKey('home-header-date')), findsNothing);
      expect(find.descendant(of: header, matching: find.byType(PetRingAvatar)), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 4000));
      await _load(tester);
      expect(find.byKey(const ValueKey('home-header-date')), findsOneWidget);
      expect(tester.getSize(header).height, open);
    });

    testWidgets('nothing is loaded again and the stories stay on their card', (tester) async {
      _size(tester, const Size(390, 720));
      _seedPets([_lilla, _ciuffo]);
      final reminders = _Reminders(() async => _draftReminders);
      await tester.pumpWidget(_home(reminders: reminders));
      await _load(tester);
      final state = tester.state(find.byType(HomeNewsCarousel));
      await tester.ensureVisible(find.byKey(const ValueKey('home-news-cards')));
      await tester.pump();
      await tester.fling(find.byKey(const ValueKey('home-news-cards')), const Offset(-150, 0), 800);
      await _load(tester);
      await _load(tester);
      final second = tester.getTopLeft(find.text('Conigli e inverno')).dx;

      for (final down in [-60.0, -200.0, 90.0, 4000.0]) {
        await tester.drag(find.byType(CustomScrollView), Offset(0, down));
        await tester.pump();
      }
      expect(tester.state(find.byType(HomeNewsCarousel)), same(state));
      expect(tester.getTopLeft(find.text('Conigli e inverno')).dx, second);
      expect(reminders.reads, 1);
    });
  });

  group('Curiosità', () {
    testWidgets('cards: the species\' colour and figure, whose, the title, always the source',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(_newsDots(), findsNWidgets(4));
      final card = find.ancestor(
        of: find.text('Il gatto anziano che cambia abitudini'),
        matching: find.byType(HomeNewsCard),
      );
      expect(card, findsOneWidget);

      final portrait = tester.widget<AnimalPortrait>(
        find.descendant(of: card, matching: find.byType(AnimalPortrait)),
      );
      expect(portrait.figure, AnimalFigure.cat);
      final tint = tester.widget<Container>(
        find.descendant(of: card, matching: find.byKey(const ValueKey('home-news-tint'))),
      );
      expect(tint.color, AnimalPortraitDisc.groundOf(AnimalFigure.cat));

      expect(find.descendant(of: card, matching: find.text('Gatto')), findsOneWidget);
      final source = tester.widget<Text>(
        find.descendant(of: card, matching: find.byKey(const ValueKey('home-news-source'))),
      );
      expect(source.data, newsSourceLine(_news['Gatto']!.single));
      expect(source.data, startsWith('Fonte di esempio'));
      expect(source.data, contains('25'));
      expect(
        find.descendant(of: card, matching: find.byIcon(Icons.open_in_new_rounded)),
        findsOneWidget,
      );
      final title = tester.widget<Text>(find.text('Il gatto anziano che cambia abitudini'));
      expect(title.maxLines, 3);
      expect(title.style?.fontFamily, AppTextStyles.serif);
    });

    testWidgets('on a wide page the last dot lights when the row reaches its end', (tester) async {
      _size(tester, const Size(900, 2400));
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      double dotWidth(int i) => tester.getSize(_newsDots().at(i)).width;
      expect(dotWidth(0), greaterThan(dotWidth(3)));
      await tester.drag(find.byKey(const ValueKey('home-news-cards')), const Offset(-2000, 0));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(dotWidth(3), greaterThan(dotWidth(0)));
    });

    testWidgets('the cards are swiped one at a time, the next one peeking in', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final start = tester.getTopLeft(find.byKey(const ValueKey('home-today'))).dx;
      final second = find.text('Conigli e inverno');
      final before = tester.getTopLeft(second).dx;
      expect(before, lessThan(_tall.width), reason: 'the next card peeks in');
      await tester.fling(find.byKey(const ValueKey('home-news-cards')), const Offset(-150, 0), 800);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.getTopLeft(second).dx, lessThan(before));
      expect(
        tester.getTopLeft(find.ancestor(of: second, matching: find.byType(HomeNewsCard))).dx,
        closeTo(start, 1),
        reason: 'the next card snaps to the start',
      );
    });

    testWidgets('a tap opens that story; "Scopri altre notizie" opens the news', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      final opened = <String>[];
      await tester.pumpWidget(_home(onOpenNews: (item) => opened.add(item.title)));
      await _load(tester);

      await _tap(tester, find.text('Conigli e inverno'));
      expect(opened, ['Conigli e inverno']);

      await _tap(tester, find.byKey(const ValueKey('home-news-more')));
      expect(find.byType(NewsFeedPage), findsOneWidget);
    });
  });

  group('no overflow', () {
    final long = [
      _pet('a', 'Principessa Serafina della Valle', species: 'Cane', breed: 'Norvegese delle foreste'),
      _ciuffo,
      _pet('c', 'Re', species: 'Rettili e anfibi', breed: 'Riccio africano (Atelerix albiventris)'),
      _pet('d', 'Pico', species: 'Uccello'),
      _pet('e', 'Moka', species: 'Altro', breed: 'Cavallo'),
    ];
    final busy = [
      for (var i = 0; i < 7; i++)
        _reminder(
          'b$i',
          'Controllo annuale del peso e della dentatura con visita completa',
          long.first,
          DateTime(2026, 11, 25, 8 + i),
        ),
      ReminderEntry(
        id: 'course',
        petName: 'Ciuffo',
        petId: 'ciuffo',
        title: 'Terapia',
        kind: EventKind.course,
        dueAt: DateTime(2026, 11, 20),
        courseDurationDays: 20,
        doseTimes: const ['06:00', '12:00', '18:00', '23:00'],
      ),
    ];
    final longNews = {
      for (final category in _news.keys)
        category: [
          for (var i = 0; i < 4; i++)
            _story(
              category,
              '$i Il giorno dedicato agli animali di famiglia arriva nelle scuole con incontri e giochi',
              source: 'Fonte di esempio con un nome molto lungo che non sta in una riga',
            ),
        ],
    };

    for (final width in [320.0, 360.0, 390.0, 900.0]) {
      for (final text in [1.0, 1.3]) {
        for (final locale in ['it', 'de', 'fr']) {
          testWidgets('$width px, text $text, $locale', (tester) async {
            _size(tester, Size(width, 900), text: text);
            AppLocaleHolder.current = Locale(locale);
            for (final pets in [
              const <PetProfile>[],
              [_ciuffo],
              [_lilla, _ciuffo],
              long,
            ]) {
              PetDemoStore.instance.reset();
              _seedPets(pets);
              await tester.pumpWidget(_home(
                locale: Locale(locale),
                reminders: _Reminders(() async => busy),
                news: _NewsRepository(longNews),
              ));
              await _load(tester);
              expect(tester.takeException(), isNull, reason: '${pets.length} animals');
              // The whole page: what is below is laid out too, and it does not
              // scroll sideways.
              await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
              await tester.pump();
              expect(tester.takeException(), isNull, reason: '${pets.length} animals');
              await tester.pumpWidget(const SizedBox());
            }
          });
        }
      }
    }
  });

  group('midnight (collaudo 22/12: Home stayed on yesterday)', () {
    Widget homeAt(DateTime Function() clock) => _app(
          Scaffold(
            body: HomeDashboardPage(
              petNewsRepository: _NewsRepository(_news),
              remindersRepository: _Reminders(() async => _draftReminders),
              noticeGate: (_) async => true,
              clock: clock,
            ),
          ),
        );

    testWidgets('the day changes at midnight with the app left open', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      var now = DateTime(2026, 11, 25, 23, 59, 30);
      await tester.pumpWidget(homeAt(() => now));
      await _load(tester);
      expect(_spokenDate(tester), startsWith('Mercoledì 25 novembre'));

      now = DateTime(2026, 11, 26, 0, 0, 40);
      await tester.pump(const Duration(seconds: 32));
      expect(_spokenDate(tester), startsWith('Giovedì 26 novembre'));

      // And the next midnight is armed again.
      now = DateTime(2026, 11, 27, 0, 0, 40);
      await tester.pump(const Duration(hours: 24));
      expect(_spokenDate(tester), startsWith('Venerdì 27 novembre'));
    });

    testWidgets('coming back to the foreground after midnight moves on', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      var now = DateTime(2026, 11, 25, 22, 0);
      await tester.pumpWidget(homeAt(() => now));
      await _load(tester);
      expect(_spokenDate(tester), startsWith('Mercoledì 25 novembre'));

      now = DateTime(2026, 11, 26, 7, 30);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(_spokenDate(tester), startsWith('Giovedì 26 novembre'));
    });
  });
}
