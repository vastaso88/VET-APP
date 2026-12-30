import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/shell/shell_bottom_bar.dart';
import 'package:vet_app_mobile/app/splash/splash_page.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_portrait.dart';
import 'package:vet_app_mobile/design_system/island/island_scene_calendar.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/activities/presentation/pages/activities_page.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/auth_placeholder_page.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vet_app_mobile/features/billing/data/billing_demo_store.dart';
import 'package:vet_app_mobile/features/billing/domain/billing_models.dart';
import 'package:vet_app_mobile/features/billing/presentation/pages/paywall_page.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/store_plan_offers.dart';
import 'package:vet_app_mobile/features/chat/data/chat_seed_data.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/first_run/presentation/pages/plan_intro_page.dart';
import 'package:vet_app_mobile/features/first_run/presentation/pages/tutorial_page.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/local_events/presentation/pages/local_events_page.dart';
import 'package:vet_app_mobile/features/location/data/device_location_service.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/nearby_places/data/radar_places_repository.dart';
import 'package:vet_app_mobile/features/nearby_places/domain/radar_place.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/widgets/did_you_know_card.dart';
import 'package:vet_app_mobile/features/notifications/application/arrived_notices.dart';
import 'package:vet_app_mobile/features/notifications/data/local_notifications_gateway.dart';
import 'package:vet_app_mobile/features/notifications/presentation/notice_mark.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pets_list_page.dart';
import 'package:vet_app_mobile/features/reminders/data/reminder_answers_store.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_cards_repository.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_trips_store.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_card.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_countries.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_trip.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/pages/travel_guide_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/types/result.dart';
import 'package:vet_app_mobile/shared/widgets/page_header.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';

import '../design_system/real_fonts.dart';

/// Photographs of the real pages in every scene, light and dark, to put beside
/// the drawings of the Isola style. Not a check: without a folder it is skipped.
///
///     ISOLA_PHOTOS=C:/somewhere flutter test test/photos --name home
///
/// ISOLA_WIDTH (390), ISOLA_LANG (it) and ISOLA_TEXT (1.0) try a narrow phone,
/// another language and a larger text.
final _folder = Platform.environment['ISOLA_PHOTOS'] ?? '';
final _width = double.parse(Platform.environment['ISOLA_WIDTH'] ?? '390');
final _height = double.parse(Platform.environment['ISOLA_HEIGHT'] ?? '844');
final _lang = Platform.environment['ISOLA_LANG'] ?? 'it';
final _text = double.parse(Platform.environment['ISOLA_TEXT'] ?? '1');
final _only = Platform.environment['ISOLA_SCENES'] ?? '';

PetProfile _pet(String id, String name, String species, String breed, Color colour) => PetProfile(
      id: id,
      name: name,
      species: species,
      breed: breed,
      birthDateLabel: '12 mar 2020',
      sex: 'Femmina',
      weightLabel: '4,2 kg',
      medicalNote: '',
      healthBadge: '',
      nextVisitLabel: '',
      avatarEmoji: name[0],
      accentColor: PetDemoStore.optionForSpecies(species).accentColor,
      identityColor: colour,
    );

/// What a person would have written themselves, in the language of the photo: these
/// pictures are also the ones of the public site (apps/site/assets/app).
const _written = {
  'en': {
    'Europeo': 'European Shorthair',
    'Antiparassitario': 'Flea and tick treatment',
    'Passeggiata al parco': 'Walk in the park',
    'Pesata': 'Weigh-in',
    'Sciroppo': 'Syrup',
  },
  'es': {
    'Europeo': 'Europeo común',
    'Antiparassitario': 'Antiparasitario',
    'Passeggiata al parco': 'Paseo por el parque',
    'Pesata': 'Control de peso',
    'Sciroppo': 'Jarabe',
  },
  'de': {
    'Europeo': 'Europäisch Kurzhaar',
    'Antiparassitario': 'Parasitenschutz',
    'Passeggiata al parco': 'Spaziergang im Park',
    'Pesata': 'Wiegen',
    'Sciroppo': 'Sirup',
  },
  'fr': {
    'Europeo': 'Européen',
    'Antiparassitario': 'Antiparasitaire',
    'Passeggiata al parco': 'Promenade au parc',
    'Pesata': 'Pesée',
    'Sciroppo': 'Sirop',
  },
};

String _said(String italian) => _written[_lang]?[italian] ?? italian;

final _luna = _pet('luna', 'Luna', 'Gatto', _said('Europeo'), AppIdentityColors.coral);
final _dante = _pet('dante', 'Dante', 'Cane', 'Barboncino', AppIdentityColors.teal);
final _kiwi = _pet('kiwi', 'Kiwi', 'Uccello', 'Pappagallo cenerino', AppIdentityColors.green);

ReminderEntry _reminder(String id, String title, PetProfile pet, DateTime due,
        {bool done = false, int? every, int? days}) =>
    ReminderEntry(
      id: id,
      petName: pet.name,
      petId: pet.id,
      title: _said(title),
      kind: every != null
          ? EventKind.recurring
          : days != null
              ? EventKind.course
              : EventKind.spot,
      dueAt: due,
      intervalUnit: every == null ? null : IntervalUnit.days,
      intervalValue: every,
      courseDurationDays: days,
    ).copyWith(isDone: done);

List<ReminderEntry> _remindersOn(DateTime day) {
  DateTime at(int days, [int hour = 0, int minute = 0]) =>
      DateTime(day.year, day.month, day.day + days, hour, minute);
  return [
    _reminder('a', 'Antiparassitario', _luna, at(0, 18, 30)),
    _reminder('b', 'Passeggiata al parco', _dante, at(0, 20), every: 3),
    _reminder('c', 'Pesata', _kiwi, at(0, 9), done: true),
    _reminder('d', 'Vaccino', _luna, at(6, 10)),
    _reminder('e', 'Toelettatura', _dante, at(4, 11)),
    _reminder('f', 'Antibiotico', _luna, at(1, 8), days: 7),
    _reminder('g', 'Vitamine', _luna, at(7, 13), every: 7),
    _reminder('h', 'Gocce alle orecchie', _dante, at(5, 9), days: 10),
    _reminder('i', 'Spazzolata', _luna, at(4, 9)),
    _reminder('l', 'Taglio unghie', _kiwi, at(4, 10)),
    _reminder('m', 'Controllo', _dante, at(4, 16)),
    // Behind us: done, one by one, and a course under way.
    _reminder('n', 'Visita di controllo', _luna, at(-11, 11), done: true),
    _reminder('o', 'Bagno', _dante, at(-16, 18), done: true),
    _reminder('p', 'Collirio', _dante, at(-19, 9), days: 5, done: true),
    _reminder('q', 'Sciroppo', _kiwi, at(-3, 9), days: 6),
  ];
}

/// The answers of the sample chat carry the label every real answer has.
ChatConversationDetail _chat() {
  final sample = ChatSeedData.detailForSummary(ChatSeedData.conversations.first);
  return ChatConversationDetail(
    id: 'photo',
    title: sample.title.replaceAll('Moka', 'Luna'),
    petName: 'Luna',
    petId: 'luna',
    statusLabel: sample.statusLabel,
    messages: [
      for (final message in sample.messages)
        ChatMessage(
          id: message.id,
          author: message.author,
          text: message.text,
          timeLabel: message.timeLabel,
          aiGenerated: message.author == ChatMessageAuthor.assistant,
        ),
    ],
  );
}

/// The offers with the prices of the store, that a test has not.
class _Plans extends StatefulWidget {
  const _Plans();

  @override
  State<_Plans> createState() => _PlansState();
}

class _PlansState extends State<_Plans> {
  static const _prices = {
    PlanTier.plus: '34,95 €',
    PlanTier.pro: '69,95 €',
    PlanTier.ultra: '119,95 €',
  };
  var _cycle = BillingCycle.yearly;

  @override
  Widget build(BuildContext context) => IslandPage(
        header: PageHeader(title: context.l10n.billingTitle, showBack: true),
        child: StorePlanOffers(
          cycle: _cycle,
          onCycleChanged: (cycle) => setState(() => _cycle = cycle),
          priceFor: (tier) => _prices[tier],
          yearlySavingFor: (_) => 16,
          featuresFor: BillingDemoStore.instance.limitFeaturesFor,
          current: null,
          storeName: 'Google Play',
          busy: false,
          onBuy: (_) {},
        ),
      );
}

/// Every portrait at three sizes, its one-colour figure, and the loader with each
/// animal, on the page and on the petrol of the opening screen. Best on a wide page:
/// ISOLA_WIDTH=1230 ISOLA_HEIGHT=1590.
class _Portraits extends StatelessWidget {
  const _Portraits();

  static Widget _loaders() => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final figure in PetLoader.animals)
            Builder(builder: (_) {
              // Read by the loader when it is put on the page, right after this.
              PetLoader.orderOf = (_) => [figure];
              return const PetLoader(size: 40);
            }),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 16,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final figure in AnimalFigure.values)
                    Column(
                      spacing: 8,
                      children: [
                        AnimalPortraitDisc(figure, size: 160),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            AnimalPortraitDisc(figure, size: 48),
                            AnimalPortraitDisc(figure, size: 24),
                            AnimalFigureIcon(figure, size: 32, color: AppColors.text),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
              _loaders(),
              ColoredBox(
                color: AppColors.brandDeep,
                child: Padding(padding: const EdgeInsets.all(12), child: _loaders()),
              ),
            ],
          ),
        ),
      );
}

class _Radar extends RadarPlacesRepository {
  @override
  Future<RadarSourcesInfo> loadSources() async =>
      const RadarSourcesInfo(sources: [], supportContactEmail: 'aiuto@example.com');

  @override
  Future<Result<RadarPlacesResult>> loadNearby({
    required Coordinates center,
    required double radiusKm,
  }) async =>
      Result.success(const RadarPlacesResult(
        places: [
          RadarPlace(
            id: 'clinic',
            type: RadarPlaceType.veterinary,
            name: 'Clinica Esempio',
            location: Coordinates(latitude: 45.465, longitude: 9.19),
            distanceMeters: 800,
            addressLabel: 'Via Esempio 10, Milano',
          ),
          RadarPlace(
            id: 'park',
            type: RadarPlaceType.dogPark,
            name: 'Area cani',
            location: Coordinates(latitude: 45.47, longitude: 9.2),
            distanceMeters: 1500,
            species: ['dog'],
          ),
        ],
        searchRadiusKm: 50,
        isStale: false,
      ));
}

class _NoGps implements LocationSampler {
  const _NoGps();

  @override
  Future<DeviceLocationResult> requestCurrentPosition() => Completer<DeviceLocationResult>().future;
}

class _News implements PetNewsRepository {
  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => [
        PetNewsItem(
          species: species,
          title: 'Il gatto anziano che cambia abitudini',
          extract: 'Fonte di esempio',
          sourceUrl: 'https://example.com/$species',
          publishedAt: DateTime(2026, 12, 20),
        ),
      ];
}

/// Four stories on dogs and four for every animal: nothing on the others.
class _FewNews implements PetNewsRepository {
  @override
  Future<List<PetNewsItem>> fetchForSpecies(String species, {int limit = 2}) async => [
        if (species == 'Cane' || species == 'Generale')
          for (final (i, title) in (species == 'Cane'
                  ? ['Il cane e la neve', 'In treno con il cane', 'Un parco per cani', 'Cani in ufficio']
                  : [
                      'Botti: come aiutare gli animali di casa',
                      'In viaggio con gli animali domestici',
                      'Un regalo per chi ama gli animali',
                      'Animali in condominio: le regole',
                    ])
              .indexed)
            PetNewsItem(
              species: species,
              title: title,
              extract: 'Fonte di esempio',
              sourceUrl: 'https://example.com/$species/$i',
              publishedAt: DateTime(2026, 12, 20 - i),
            ),
      ];
}

class _Reminders extends RemindersRepository {
  _Reminders(this.day);

  final DateTime day;

  @override
  Future<List<ReminderEntry>> loadActiveReminders() async => _remindersOn(day);
}

class _NoTravelCards implements TravelCardsRepository {
  @override
  Future<List<TravelCard>> fetchAll() async => const [];
}

ReminderEntry _shown({required bool isDone}) {
  final now = DateTime.now();
  return ReminderEntry(
    id: 'photo-shown',
    petName: 'Luna',
    petId: 'luna',
    title: 'Antiparassitario',
    kind: EventKind.recurring,
    dueAt: DateTime(now.year, now.month, now.day + (isDone ? 0 : 1), 18, 30),
    intervalUnit: IntervalUnit.days,
    intervalValue: 30,
    isDone: isDone,
  );
}

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final (family, pattern) in [
    ('Roboto', RegExp(r'[/\\]roboto-(regular|medium|bold)\.ttf$', caseSensitive: false)),
    ('MaterialIcons', RegExp(r'materialicons-regular\.otf$', caseSensitive: false)),
  ]) {
    final loader = FontLoader(family);
    for (final entity in Directory('$root/bin/cache/artifacts/material_fonts').listSync()) {
      if (entity is File && pattern.hasMatch(entity.path)) {
        loader.addFont(Future.value(ByteData.sublistView(entity.readAsBytesSync())));
      }
    }
    await loader.load();
  }
  await loadBundledAppFonts();
}

/// A page as the shell shows it: the strip of the status bar and the bar below.
class _Phone extends StatelessWidget {
  const _Phone({required this.child, required this.tab, required this.sky});

  final Widget child;
  final int? tab;
  final bool sky;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tab = this.tab;
    return Scaffold(
      body: Column(
        children: [
          ColoredBox(
            color: AppColors.sky,
            child: SizedBox(height: MediaQuery.paddingOf(context).top, width: double.infinity),
          ),
          Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child)),
        ],
      ),
      bottomNavigationBar: tab == null
          ? null
          : ShellBottomBar(
              width: MediaQuery.sizeOf(context).width,
              selectedIndex: tab,
              onDestinationSelected: (_) {},
              destinations: [
                for (final (icon, selected, label) in [
                  (Icons.home_outlined, Icons.home_rounded, l10n.shellTabHome),
                  (Icons.pets_outlined, Icons.pets_rounded, l10n.shellTabPets),
                  (Icons.explore_outlined, Icons.explore_rounded, l10n.shellTabActivities),
                  (Icons.settings_outlined, Icons.settings_rounded, l10n.shellTabSettings),
                ])
                  NavigationDestination(
                    icon: _waiting(icon, on: label == l10n.shellTabPets),
                    selectedIcon: _waiting(selected, on: label == l10n.shellTabPets),
                    label: label,
                  ),
              ],
            ),
    );
  }
}

/// As the shell does.
Widget _waiting(IconData icon, {required bool on}) =>
    NoticeMarked(count: (notices) => on ? notices.ofPets : 0, child: Icon(icon));

typedef _Page = ({
  Widget Function(DateTime now) build,
  int? tab,
  bool sky,
  bool bare,
  Future<void> Function(WidgetTester tester)? then,
  List<PetProfile>? pets,
});

_Page _page(Widget Function(DateTime now) build,
        {int? tab,
        bool sky = false,
        bool bare = false,
        Future<void> Function(WidgetTester tester)? then,
        List<PetProfile>? pets}) =>
    (build: build, tab: tab, sky: sky, bare: bare, then: then, pets: pets);

/// «Lo sapevi?» for who lives with [pet]: the end of Home, the news page on its species and
/// a note opened.
Map<String, _Page> _didYouKnowPages(String name, PetProfile pet) {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openSpecies(WidgetTester tester) async {
    await tester.ensureVisible(find.text(petNewsChipOf(pet.species)));
    await settle(tester);
    await tester.tap(find.text(petNewsChipOf(pet.species)));
    await settle(tester);
  }

  return {
    'sapevi_home_$name': _page(
      (now) => HomeDashboardPage(
        petNewsRepository: _FewNews(),
        remindersRepository: _Reminders(now),
        clock: () => now,
      ),
      tab: 0,
      sky: true,
      pets: [pet],
      then: (tester) async {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
        await settle(tester);
      },
    ),
    'sapevi_curiosita_$name': _page((_) => NewsFeedPage(repository: _FewNews()),
        pets: [pet], then: openSpecies),
    if (pet.species != 'Cane')
      'sapevi_nota_$name': _page((_) => NewsFeedPage(repository: _FewNews()),
          pets: [pet],
          then: (tester) async {
            await openSpecies(tester);
            await tester.tap(find.byType(DidYouKnowTile).first);
            await settle(tester);
          }),
  };
}

/// The chip of a species in the language of the photographs.
String petNewsChipOf(String species) => switch (species) {
      'Cane' => appL10n.petNewsCategoryDog,
      'Uccello' => appL10n.petNewsCategoryBird,
      _ => appL10n.petNewsCategoryReptiles,
    };

_Page _home({Future<void> Function(WidgetTester tester)? then, List<PetProfile>? pets}) => _page(
      (now) => HomeDashboardPage(
        petNewsRepository: _News(),
        remindersRepository: _Reminders(now),
        clock: () => now,
      ),
      tab: 0,
      sky: true,
      then: then,
      pets: pets,
    );

/// Every animal of the photographs, from [from] (Italy is the residence) to [to].
Future<void> _trip(WidgetTester tester, String from, String to) async {
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final chip in find.byType(FilterChip).evaluate().toList()) {
    await tester.tap(find.byWidget(chip.widget));
    await settle();
  }
  Future<void> pick(Finder field, String code) async {
    await tester.tap(field);
    await settle();
    final name = travelCountryByCode(code)!.nameIn(_lang);
    await tester.enterText(find.byType(TextField), name);
    await settle();
    await tester.tap(find.widgetWithText(ListTile, name).first);
    await settle();
  }

  if (from != 'IT') {
    await pick(find.textContaining(travelCountryByCode('IT')!.nameIn(_lang)).first, from);
  }
  await pick(find.text(appL10n.aroundWorldToHint).last, to);
}

/// A trip saved from the page, with two things done and a row of one's own; [list] stays
/// on its checklist, otherwise it goes back to the page with the saved trips.
Future<void> _savedTrip(WidgetTester tester, String to, {required bool list}) async {
  TravelTripsStore.instance.debugReset();
  await _trip(tester, 'IT', to);
  final save = find.text(appL10n.travelTripSave);
  await tester.ensureVisible(save);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(save);
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  await settle();
  await tester.runAsync(() => TravelTripsStore.instance.update(
        TravelTripsStore.instance.trips.first.id,
        (trip) => trip.copyWith(
          done: {'there:vetVisit', 'there:chip'},
          ownRows: const [TripOwnRow(id: 'a', text: 'Trasportino')],
        ),
      ));
  await settle();
  if (list) return;
  await tester.tap(find.byTooltip(appL10n.commonBack));
  await settle();
}

Future<void> _scroll(WidgetTester tester, double down) async {
  final finger = await tester.startGesture(Offset(_width / 2, _height * 0.7));
  await finger.moveBy(const Offset(0, -20));
  await finger.moveBy(Offset(0, -down));
  await tester.pump(const Duration(milliseconds: 300));
  await finger.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _pages = <String, _Page>{
  'ritratti': _page((_) => const _Portraits(), bare: true),
  'avvio': _page(
      (_) => SplashPage(restoreSignedIn: () => Completer<bool>().future),
      bare: true),
  'accesso': _page((_) => const AuthPlaceholderPage(), bare: true),
  'accesso_modulo': _page((_) => const LoginPage(), bare: true),
  'home': _home(),
  // The header folding away under the finger.
  for (final (name, down) in [('a_poco', 30.0), ('a_meta', 90.0), ('chiusa', 260.0), ('fondo', 4000.0)])
    'home_$name': _home(then: (tester) => _scroll(tester, down)),
  'home_senza_animali': _home(pets: const []),
  'calendario': _page((_) => const RemindersCalendarPage(), tab: 2),
  'calendario_giu': _page((_) => const RemindersCalendarPage(), tab: 2,
      then: (tester) => _scroll(tester, 4000)),
  'calendario_gira': _page((_) => const RemindersCalendarPage(), tab: 2, then: (tester) async {
    await tester.startGesture(tester.getCenter(find.byType(PageView))).then((finger) async {
      await finger.moveBy(const Offset(-20, 0));
      await finger.moveBy(Offset(-_width * 0.4, 0));
      await tester.pump(const Duration(milliseconds: 100));
    });
  }),
  'calendario_altro_mese': _page((_) => const RemindersCalendarPage(), tab: 2, then: (tester) async {
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }),
  'giorno_vuoto': _page(
      (_) => RemindersCalendarPage(initialDay: DateTime.now().add(const Duration(days: 5))),
      tab: 2),
  'nuovo_impegno': _page((_) => const ReminderCreatePage(petName: 'Luna', petId: 'luna')),
  'dettaglio': _page((_) => ReminderDetailPage(reminder: _shown(isDone: false))),
  'dettaglio_fatto': _page((_) => ReminderDetailPage(reminder: _shown(isDone: true))),
  'piani': _page((_) => const _Plans(), bare: true),
  'piani_fine_prova': _page((_) => const PaywallPage(), bare: true),
  'animale': _page((_) => PetDetailPage(pet: _luna), tab: 1),
  // The header folding away under the finger.
  for (final (name, down) in [('aperta', 0.0), ('a_poco', 40.0), ('a_meta', 90.0), ('chiusa', 420.0)])
    'animale_$name': _page((_) => PetDetailPage(pet: _dante, initialTab: 2), tab: 1,
        then: (tester) async {
      final finger = await tester.startGesture(Offset(_width / 2, _height * 0.7));
      await finger.moveBy(const Offset(0, -20));
      await finger.moveBy(Offset(0, -down));
      await tester.pump(const Duration(milliseconds: 300));
      await finger.up();
      await tester.pump(const Duration(milliseconds: 300));
    }),
  'chat': _page((_) => ChatConversationDetailPage(
        conversationId: 'photo',
        initialConversation: _chat(),
        noticeGate: (_) async => true,
      )),
  'vicino_a_me': _page(
      (_) => LocalEventsPage(radarPlacesRepository: _Radar(), locationSampler: const _NoGps()),
      tab: 2),
  'attivita': _page((_) => ActivitiesPage(travelCardsRepository: _NoTravelCards()), tab: 2),
  'stai_partendo': _page((_) => TravelGuidePage(repository: _NoTravelCards()), tab: 2),
  'stai_partendo_scelti': _page((_) => TravelGuidePage(repository: _NoTravelCards()), tab: 2,
      then: (tester) async {
    await tester.tap(find.text('Luna'));
    // The chip fills only once its animation is over.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }),
  for (final (from, to) in [
    ('IT', 'FR'),
    ('IT', 'MA'),
    ('IT', 'AL'),
    ('IT', 'NO'),
    ('IT', 'GB'),
    ('IT', 'FI'),
    ('MA', 'IT'),
  ])
    'stai_partendo_${from}_$to': _page((_) => TravelGuidePage(repository: _NoTravelCards()),
        tab: 2, then: (tester) => _trip(tester, from, to)),
  for (final to in ['FR', 'AL', 'GB']) ...{
    'viaggio_lista_$to': _page((_) => TravelGuidePage(repository: _NoTravelCards()),
        tab: 2, then: (tester) => _savedTrip(tester, to, list: true)),
    'viaggi_salvati_$to': _page((_) => TravelGuidePage(repository: _NoTravelCards()),
        tab: 2, then: (tester) => _savedTrip(tester, to, list: false)),
  },
  'animali': _page((_) => const PetsListPage(), tab: 1),
  ..._didYouKnowPages('geco', _pet('gigi', 'Gigi', 'Rettili e anfibi', 'Gecko leopardino', AppIdentityColors.coral)),
  ..._didYouKnowPages('pappagallo', _pet('pippo', 'Pippo', 'Uccello', 'Pappagallo cenerino', AppIdentityColors.coral)),
  ..._didYouKnowPages('cane', _pet('birba', 'Birba', 'Cane', 'Beagle', AppIdentityColors.coral)),
  'impostazioni': _page((_) => const SettingsPage(), tab: 3),
  'primo_avvio': _page((_) => const TutorialPage(), bare: true),
  'primo_avvio_piani': _page((_) => const PlanIntroPage(), bare: true),
};

/// Days, never scenes: what is photographed is what the calendar gives.
final _scenes = {
  'primavera': ('IT', DateTime(2027, 4, 15, 15, 40)),
  'estate': ('IT', DateTime(2027, 7, 15, 15, 40)),
  'autunno': ('IT', DateTime(2027, 10, 14, 15, 40)),
  'inverno': ('IT', DateTime(2027, 1, 21, 15, 40)),
  'natale': ('IT', DateTime(2026, 12, 24, 15, 40)),
  'capodanno': ('IT', DateTime(2026, 12, 31, 21, 40)),
  'pasqua': ('IT', DateTime(2027, 3, 28, 15, 40)),
  'halloween': ('IT', DateTime(2027, 10, 31, 15, 40)),
  'estate_australia': ('AU', DateTime(2027, 1, 21, 15, 40)),
  'natale_australia': ('AU', DateTime(2026, 12, 24, 15, 40)),
  'capodanno_australia': ('AU', DateTime(2026, 12, 31, 21, 40)),
  'pasqua_australia': ('AU', DateTime(2027, 3, 28, 15, 40)),
  'halloween_australia': ('AU', DateTime(2027, 10, 31, 15, 40)),
};

void main() {
  if (_folder.isEmpty) {
    test('photographs', () {}, skip: 'Set ISOLA_PHOTOS to a folder to take them.');
    return;
  }

  setUpAll(() async {
    await _loadFonts();
    await initializeDateFormatting(_lang);
  });

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    for (final MapEntry(key: season, value: (country, now)) in _scenes.entries) {
      if (_only.isNotEmpty && !_only.split(',').contains(season)) continue;
      for (final dark in [false, true]) {
        testWidgets('$name $season ${dark ? 'sera' : 'chiaro'}', (tester) async {
          SharedPreferences.setMockInitialValues({});
          AppLocaleHolder.current = Locale(_lang);
          await tester.runAsync(() => LocationPreferenceStore.instance.update(
                const UserLocationPreference(
                  mode: LocationMode.homeResidence,
                  home: Coordinates(latitude: 45.4642, longitude: 9.1900),
                  homeCountryCode: 'IT',
                ),
              ));
          // The map keeps its tiles in the phone's cache folder.
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => _folder,
          );
          final pets = PetDemoStore.instance..reset();
          pets
            ..debugOwnerId = (() => 'owner')
            ..debugFetchRows = ((_) async =>
                [for (final pet in page.pets ?? [_luna, _dante, _kiwi]) pets.petToRow(pet, 'owner')]);
          await tester.runAsync(pets.ensureHydrated);
          for (final reminder in _remindersOn(DateTime.now())) {
            await tester.runAsync(() => RemindersRepository().saveReminder(reminder));
          }
          // A repeating one done today: its reminder has already moved on.
          await tester.runAsync(() async {
            await ReminderAnswersStore.instance.clear();
            for (final (id, daysAgo) in [
              ('g', 21), ('g', 14), ('g', 7), ('g', 0), ('b', 18), ('b', 7), //
              ('q', 3), ('q', 2), ('q', 1),
            ]) {
              final today = DateTime.now();
              final at = DateTime(today.year, today.month, today.day - daysAgo, 13);
              await ReminderAnswersStore.instance
                  .add(AnsweredOccurrence(reminderId: id, dueAt: at, at: at, done: true));
            }
          });
          // With ISOLA_NOTICES: what has arrived today and waits, a birthday and a dose in
          // the shade.
          final evening = DateTime.now();
          final marked = Platform.environment['ISOLA_NOTICES'] != null;
          ArrivedNotices.instance.debugShow(!marked ? const {} : readNotices(
            shown: const [
              ShownNotice(id: 1, tag: 'pet:kiwi#course:q'),
              ShownNotice(id: 2, tag: 'pet:dante#birthday'),
            ],
            reminders: _remindersOn(evening),
            pets: [_luna, _dante, _kiwi],
            postponedUntil: const {},
            answers: const [],
            now: DateTime(evening.year, evening.month, evening.day, 18, 45),
          ).notices);
          final palette = dark ? AppPalette.dark : AppPalette.light;
          final scene = islandSceneFor(now, countryCode: country);
          AppColors.use(palette, scene: ScenePalette.of(scene, dark: dark));
          addTearDown(() => AppColors.use(AppPalette.light));

          tester.view
            ..physicalSize = Size(_width * 2, _height * 2)
            ..devicePixelRatio = 2
            ..padding = const FakeViewPadding(top: 92);
          tester.platformDispatcher.textScaleFactorTestValue = _text;
          tester.platformDispatcher.platformBrightnessTestValue =
              dark ? Brightness.dark : Brightness.light;
          addTearDown(() {
            tester.view.reset();
            tester.platformDispatcher
              ..clearTextScaleFactorTestValue()
              ..clearPlatformBrightnessTestValue();
          });

          final frame = GlobalKey();
          await tester.pumpWidget(RepaintBoundary(
            key: frame,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.of(AppColors.palette),
              locale: Locale(_lang),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) {
                final mq = MediaQuery.of(context);
                return MediaQuery(
                  data: mq.copyWith(
                    textScaler: AppTextScaler(
                      system: mq.textScaler,
                      appFactor: (mq.size.width / referenceScreenWidth).clamp(0.85, 1.35),
                    ),
                  ),
                  child: child!,
                );
              },
              home: page.bare
                  ? page.build(now)
                  : _Phone(tab: page.tab, sky: page.sky, child: page.build(now)),
            ),
          ));
          // The images of the page are decoded outside the test's own clock.
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          await page.then?.call(tester);

          final boundary = frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            final suffix = [
              if (_width != 390) '${_width.round()}',
              if (_lang != 'it') _lang,
              if (_text != 1) 'testo$_text',
            ].map((part) => '_$part').join();
            await File('$_folder/${name}_${season}_${dark ? 'sera' : 'chiaro'}$suffix.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
          });
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }
}
