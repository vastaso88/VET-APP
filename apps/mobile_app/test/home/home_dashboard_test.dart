import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';
import 'package:vet_app_mobile/features/auth/data/auth_repository_factory.dart';
import 'package:vet_app_mobile/shared/auth/auth_credentials.dart';
import 'package:vet_app_mobile/features/billing/data/billing_demo_store.dart';
import 'package:vet_app_mobile/features/billing/domain/subscription_status.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/app/shell/shell_bottom_bar.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/design_system/tokens/app_text_styles.dart';
import 'package:vet_app_mobile/features/activities/presentation/pages/activities_page.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/auth_placeholder_page.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/home/presentation/pages/home_dashboard_page.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_ask_quokka_band.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_news_section.dart';
import 'package:vet_app_mobile/features/pet_news/data/pet_news_repository.dart';
import 'package:vet_app_mobile/features/pet_news/domain/pet_news_item.dart';
import 'package:vet_app_mobile/features/pet_news/presentation/pages/news_feed_page.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_picker.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_create_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pets_list_page.dart';
import '../design_system/real_fonts.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/species_figure.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_calendar.dart';
import 'package:vet_app_mobile/features/reminders/domain/reminder_category.dart';
import 'package:vet_app_mobile/features/reminders/presentation/pages/reminders_pages.dart';
import 'package:vet_app_mobile/features/settings/data/layout_settings_store.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_cards_repository.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_card.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';
import 'package:vet_app_mobile/shared/widgets/quokka_logo.dart';

/// Wednesday 25 November 2026, at lunch time: the day of the approved draft.
final _now = DateTime(2026, 11, 25, 12, 30);

PetProfile _pet(
  String id,
  String name, {
  String species = 'Gatto',
  String breed = '',
  String birthDateLabel = '',
  Color identityColor = AppIdentityColors.amber,
  bool isMemorial = false,
}) =>
    PetProfile(
      id: id,
      name: name,
      species: species,
      breed: breed,
      birthDateLabel: birthDateLabel,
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
  Future<List<ReminderEntry>> loadReminders() => load();

  @override
  Future<List<ReminderEntry>> loadActiveReminders() {
    reads++;
    return load();
  }
}

class _VisualTravelCards implements TravelCardsRepository {
  @override
  Future<List<TravelCard>> fetchAll() async => [
    TravelCard(
      id: 'canvas-demo-travel',
      country: 'EU',
      species: TravelSpecies.cat,
      title: 'Scheda dimostrativa',
      checkedOn: DateTime(2026, 12, 22),
      officialUrl: '',
      visibility: TravelCardVisibility.fresh,
      blocks: const [TravelBlock(kind: 'documenti', sentences: [
        TravelSentence(text: 'Dati sintetici per verifica grafica, non regole di viaggio.')
      ])],
    ),
  ];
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

Widget _app(Widget page, {Locale locale = const Locale('it'), int? visualTab, bool visualFrame=false}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppColors.isDark ? AppTheme.dark() : AppTheme.light(),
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
      home: !visualFrame ? page : Scaffold(
        body:Padding(padding:const EdgeInsets.only(top:39),child:page),
        bottomNavigationBar:visualTab==null?null:Builder(builder:(context)=>ShellBottomBar(width:MediaQuery.sizeOf(context).width,selectedIndex:visualTab,onDestinationSelected:(_){},destinations:[
          NavigationDestination(icon:const Icon(Icons.home_outlined),selectedIcon:const Icon(Icons.home_rounded),label:context.l10n.shellTabHome),
          NavigationDestination(icon:const Icon(Icons.pets_outlined),selectedIcon:const Icon(Icons.pets_rounded),label:context.l10n.shellTabPets),
          NavigationDestination(icon:const Icon(Icons.explore_outlined),selectedIcon:const Icon(Icons.explore_rounded),label:context.l10n.shellTabActivities),
          NavigationDestination(icon:const Icon(Icons.settings_outlined),selectedIcon:const Icon(Icons.settings_rounded),label:context.l10n.shellTabSettings),
        ])),
      ),
    );

Widget _home({
  _NewsRepository? news,
  _Reminders? reminders,
  Future<bool> Function(BuildContext)? noticeGate,
  ValueChanged<PetNewsItem>? onOpenNews,
  Locale locale = const Locale('it'),
  DateTime? visualDate,
  bool visualFrame=false,
}) =>
    _app(
      locale: locale,
      visualFrame: visualFrame,
      visualTab: visualFrame?0:null,
      Scaffold(
        body: HomeDashboardPage(
          petNewsRepository: news ?? _NewsRepository(_news),
          remindersRepository: reminders ?? _Reminders(() async => _draftReminders),
          noticeGate: noticeGate ?? (_) async => true,
          onOpenNews: onOpenNews,
          clock: () => visualDate??_now,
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
    await LayoutSettingsStore.instance.update(const LayoutSettings());
  });

  tearDown(() {
    PetDemoStore.instance
      ..debugOwnerId = null
      ..debugFetchRows = null
      ..reset();
    ChatDemoStore.instance.reset();
  });

  if (const bool.fromEnvironment('QUOKKA_VISUAL_CAPTURE')) {
    testWidgets('capture real Canvas pages at 390x824 in light and dark', (tester) async {
      _size(tester, const Size(390, 824));
      await tester.runAsync(() async {
        await loadBundledAppFonts();
        // Widget tests otherwise use an empty replacement glyph for Material icons.
        const fontPath = String.fromEnvironment('QUOKKA_VISUAL_MATERIAL_FONT');
        expect(fontPath, isNotEmpty);
        final bytes = await File(fontPath).readAsBytes();
        await (FontLoader('MaterialIcons')
              ..addFont(Future.value(bytes.buffer.asByteData(bytes.offsetInBytes, bytes.lengthInBytes))))
            .load();
      });
      // Same offline demo account lifecycle as the secondary harness. Do not
      // access a real account or persist any identity/location to the backend.
      expect(const AppRuntimeConfigLoader().load().hasSupabaseCredentials, isFalse);
      final auth = const AuthRepositoryFactory().create();
      await tester.runAsync(() => auth.signInWithPassword(const AuthEmailPasswordCredentials(
        email: 'demo@vetapp.local', password: 'VETAPP'), rememberMe: false).timeout(const Duration(seconds: 15)));
      expect(auth.currentContext.user?.id, 'user_demo');
      addTearDown(() async { await auth.signOut().timeout(const Duration(seconds: 15)); });
      BillingDemoStore.instance.applyStatus(SubscriptionStatus(
        trialEndsAt: DateTime.now().add(const Duration(days: 7, hours: 12)),
        plan: null, isDeveloper: false, hasAccess: true));
      addTearDown(BillingDemoStore.instance.reset);
      await LocationPreferenceStore.instance.update(const UserLocationPreference(
        mode: LocationMode.homeResidence, home: Coordinates(latitude: 45.58, longitude: 9.27),
        homeCity: 'Monza', homeLabel: 'Monza', homeCountryCode: 'IT'));
      addTearDown(LocationPreferenceStore.instance.clear);
      final milo = _pet('milo','Milo',breed:'Gatto europeo',birthDateLabel:'2023',identityColor:AppIdentityColors.teal);
      final nina = _pet('nina','Nina',species:'Cane',birthDateLabel:'2021',identityColor:AppIdentityColors.green);
      final neve = _pet('neve','Neve',isMemorial:true);
      final visualDate=DateTime(2026,12,22,12,30);
      _seedPets([milo,nina,neve]);
      await LayoutSettingsStore.instance.update(const LayoutSettings(weeksShown:1));
      Future<void> capture(String name, Widget page) async {
        const key = ValueKey('canvas-render');
        // Clear navigator routes after exercising the actual login path.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(RepaintBoundary(key: key, child: page));
        await _load(tester);
        if(name.endsWith('-home')) {
          await _tap(tester,find.byKey(const ValueKey('canvas-home-family-picker')));
          await _tap(tester,find.byKey(const ValueKey('home-family-pet-milo')));
        }
        if(name.endsWith('-login')) {
          await _tap(tester,find.widgetWithText(ElevatedButton,appL10n.authLoginButton));
          expect(find.byType(LoginPage),findsOneWidget);
          final fields=find.byType(TextFormField);
          await tester.enterText(fields.at(0),'demo@vetapp.local');
          await tester.enterText(fields.at(1),'QA-not-sent');
          final remember=find.byType(SwitchListTile);
          if(tester.widget<SwitchListTile>(remember).value) await _tap(tester,remember);
          expect(tester.widget<SwitchListTile>(remember).value,isFalse);
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump();
          // Only local form entry. Do not send or contact any auth backend.
        }
        // Allow asynchronous asset decoding before taking the real widget image.
        await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
            final folder = Directory('build/canvas-qa')..createSync(recursive: true);
            File('${folder.path}/$name.png').writeAsBytesSync(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
          } finally {
            image.dispose();
          }
        });
      }
      for (final (name, palette) in [('light', AppPalette.light), ('dark', AppPalette.dark)]) {
        AppColors.use(palette);
        await capture('$name-home', _home(visualFrame:true,visualDate:visualDate,news:_NewsRepository({'Gatto':[_story('Gatto','Giochi di caccia in casa',at:visualDate)], 'Cane':[_story('Cane','Passeggiate nella natura',at:visualDate.subtract(const Duration(days:1)))]}),reminders:_Reminders(() async=>[
          _reminder('m1','Colazione',milo,DateTime(2026,12,22,8)).copyWith(isDone:true),
          _reminder('m2','Gioco con Milo',milo,DateTime(2026,12,22,18,30)),
          _reminder('m3','Spazzolata',milo,DateTime(2026,12,22,21)).copyWith(category:ReminderCategory.grooming),
        ])));
        await capture('$name-activities', _app(ActivitiesPage(travelCardsRepository: _VisualTravelCards()), visualFrame:true,visualTab:2));
        expect(find.text(appL10n.aroundWorldTitle), findsOneWidget);
        expect(find.text('Monza'), findsOneWidget);
        await capture('$name-pets', _app(const PetsListPage(),visualFrame:true,visualTab:1));
        expect(find.text('Ricordi'), findsOneWidget);
        await capture('$name-profile', _app(PetDetailPage(pet: milo,remindersNow:()=>visualDate,remindersRepository:_Reminders(() async=>[
          _reminder('m2','Gioco con Milo',milo,DateTime(2026,12,22,18,30)),
          _reminder('m3','Spazzolata',milo,DateTime(2026,12,22,21)).copyWith(category:ReminderCategory.grooming),
          _reminder('m4','Controllo peso',milo,DateTime(2026,12,24,9)),
        ])),visualFrame:true,visualTab:1));
        expect(find.text(appL10n.sharedComingSoon), findsOneWidget);
        expect(find.textContaining('4 giorni fa'), findsNothing);
        await capture('$name-settings', _app(const SettingsPage(),visualFrame:true,visualTab:3));
        expect(BillingDemoStore.instance.isOnTrial, isTrue);
        expect(find.text('demo@vetapp.local'), findsOneWidget);
        expect(find.textContaining('Prova · scade il'), findsOneWidget);
        await capture('$name-login', _app(const AuthPlaceholderPage(),visualFrame:true));
      }
      // Keep native capture complete before checking narrow interactions.
      for (final palette in [AppPalette.light, AppPalette.dark]) {
        AppColors.use(palette);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(_app(ActivitiesPage(travelCardsRepository: _VisualTravelCards()), visualFrame:true,visualTab:2));
        _size(tester, const Size(320,568), text:2);
        await _load(tester);
        final activitiesList=find.descendant(of:find.byType(ActivitiesPage),matching:find.byType(Scrollable)).first;
        final eventFeature=find.byKey(const ValueKey('canvas-activity-events'));
        final newsFeature=find.byKey(const ValueKey('canvas-activity-news'));
        await tester.scrollUntilVisible(eventFeature,150,scrollable:activitiesList,maxScrolls:30);
        await _load(tester);
        final eventTitle=find.descendant(of:eventFeature,matching:find.text(appL10n.activitiesEventsTitle));
        expect(tester.widget<Text>(eventTitle).textScaler,isNull);
        final scaler = MediaQuery.textScalerOf(tester.element(eventTitle)) as AppTextScaler;
        expect(scaler.scale(16), closeTo(16 * scaler.appFactor * 2, .01));
        final eventLeft=tester.getRect(eventFeature).left;
        await tester.scrollUntilVisible(newsFeature,150,scrollable:activitiesList,maxScrolls:30);
        await _load(tester);
        expect(tester.getRect(newsFeature).left,closeTo(eventLeft,1));
        final travel=find.byKey(const ValueKey('canvas-activity-travel'));
        await tester.scrollUntilVisible(travel,150,scrollable:activitiesList,maxScrolls:30);
        await tester.ensureVisible(travel);
        await _load(tester);
        expect(travel.hitTestable(),findsOneWidget);
        expect(tester.takeException(),isNull);
        _size(tester, const Size(390,824));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(_app(const PetsListPage(),visualFrame:true,visualTab:1));
        _size(tester, const Size(320,568), text:2);
        await _load(tester);
        final memoriesRow=find.byKey(const ValueKey('memories-row'));
        final list=find.descendant(of:find.byType(PetsListPage),matching:find.byType(Scrollable)).first;
        await tester.scrollUntilVisible(memoriesRow,150,scrollable:list,maxScrolls:30);
        await _load(tester);
        final subtitle=find.text(appL10n.petsListMemoriesRowSubtitle);
        expect(tester.renderObject<RenderParagraph>(subtitle).didExceedMaxLines,isFalse);
        expect(tester.getRect(subtitle).bottom,lessThanOrEqualTo(tester.getRect(memoriesRow).bottom));
        await _tap(tester,memoriesRow);
        expect(find.text('Neve'),findsOneWidget);
        expect(tester.takeException(),isNull);
        _size(tester, const Size(390,824));
      }
      AppColors.use(AppPalette.light);
    });
  }

  testWidgets('Canvas family selector scopes agenda to the chosen animal', (tester) async {
    _size(tester, _tall);
    _seedPets([_lilla, _ciuffo]);
    await tester.pumpWidget(_home());
    await _load(tester);
    await _tap(tester, find.byKey(const ValueKey('canvas-home-family-picker')));
    await _tap(tester, find.byKey(ValueKey('home-family-pet-${_ciuffo.id}')));
    final card = find.byKey(const ValueKey('home-now'));
    expect(find.descendant(of: card, matching: find.text('Visita di controllo')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('Spazzolata')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('sections', () {
    testWidgets('Canvas: heading, calendar, next reminder, chat, news, animal profiles',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final tops = [
        for (final text in [
          'Oggi',
          'Chiedi a Quokka',
          'In programma',
          'Da scoprire',
          'Notizie',
          'I tuoi animali',
        ])
          tester.getTopLeft(find.text(text).first).dy,
      ];
      expect(tops, List.of(tops)..sort());
      expect(tops.toSet(), hasLength(tops.length));
    });

    testWidgets('the reminders are read once for the header, Adesso and the calendar',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      final reminders = _Reminders(() async => _draftReminders);
      await tester.pumpWidget(_home(reminders: reminders));
      await _load(tester);

      expect(find.byKey(const ValueKey('home-header-today')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-now')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-calendar')), findsOneWidget);
      expect(reminders.reads, 1);

      // A change of the reminders anywhere reads them again, once.
      RemindersRepository.changes.value++;
      await _load(tester);
      expect(reminders.reads, 2);
    });

    testWidgets('pet reminders separate previous days, today and future with one clock', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_app(PetDetailPage(
        pet: _lilla,
        remindersNow: () => _now,
        remindersRepository: _Reminders(() async => [
          _reminder('past', 'Da ieri', _lilla, DateTime(2026, 11, 24, 9)),
          _reminder('today', 'Per oggi', _lilla, DateTime(2026, 11, 25, 17)),
          _reminder('next', 'Per domani', _lilla, DateTime(2026, 11, 26, 10)),
        ]),
      )));
      await _load(tester);
      final order = [
        appL10n.remindersPreviousDays, 'Da ieri',
        appL10n.remindersTodayCapitalized, 'Per oggi',
        appL10n.sharedComingSoon, 'Per domani',
      ].map((text) => tester.getTopLeft(find.text(text).first).dy).toList();
      expect(order, orderedEquals(List<double>.of(order)..sort()));
      expect(find.textContaining('ieri · 09:00'), findsOneWidget);
      expect(find.textContaining('oggi · 17:00'), findsOneWidget);
      expect(find.textContaining('domani · 10:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Activities uses chosen home city only, never the address or stale location', (tester) async {
      _size(tester, _tall);
      final location = LocationPreferenceStore.instance;
      addTearDown(location.clear);
      await location.update(const UserLocationPreference(
        mode: LocationMode.homeResidence,
        home: Coordinates(latitude: 45.58, longitude: 9.27),
        homeCity: 'Monza',
        homeLabel: 'Via dimostrativa, Monza',
      ));
      await tester.pumpWidget(_app(ActivitiesPage(travelCardsRepository: _VisualTravelCards())));
      await _load(tester);
      expect(find.text('Monza'), findsOneWidget);
      expect(find.textContaining('Via dimostrativa'), findsNothing);
      expect(find.byKey(const ValueKey('canvas-activity-travel')), findsOneWidget);
      await location.update(location.preference.copyWith(mode: LocationMode.currentPosition));
      await _load(tester);
      expect(find.text('Monza'), findsNothing);
      expect(find.text(appL10n.activitiesNearbySubtitle), findsOneWidget);
      expect(tester.takeException(), isNull);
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
    testWidgets('the date, the greeting, the name and one line about today', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final header = find.byKey(const ValueKey('home-header'));
      expect(find.descendant(of: header, matching: find.text('Mercoledì 25 novembre')), findsOneWidget);
      expect(find.descendant(of: header, matching: find.byWidgetPredicate((w)=>w is Semantics && (w.properties.label??'').startsWith('Buongiorno'))), findsOneWidget);
      expect(
        find.descendant(of: header, matching: find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Oggi: 2 cose da fare')),
        findsOneWidget,
      );
      final band = tester.widget<Container>(header);
      final decoration = band.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.surface);
      expect(decoration.borderRadius, isNull);
      // The band spans the whole width; the quokka is there, but not read out.
      expect(tester.getSize(header).width, _tall.width);
      expect(find.byKey(const ValueKey('canvas-home-family-picker')), findsOneWidget);
    });

    testWidgets('nothing today, all done, or not read: what the line says', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);
      expect(find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Oggi niente in calendario'), findsOneWidget);
      final quietCard = find.byKey(const ValueKey('home-day-free'));
      expect(quietCard, findsOneWidget);
      expect(tester.getSize(find.byKey(const ValueKey('home-free-day-art'))), const Size(78,78));
      expect(find.descendant(of: quietCard,
        matching: find.text('Nessuna attività in questo giorno.')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-today')), findsNothing,
        reason: 'free day is explained once by the actual day-state card');
      expect(find.byKey(const ValueKey('home-day-completed')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _reminder('d', 'Spazzolata', _lilla, DateTime(2026, 11, 25, 11)).copyWith(isDone: true),
        ]),
      ));
      await _load(tester);
      expect(find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Oggi: tutto fatto'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-day-completed')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-now-progress')), findsOneWidget);
      final completedList = find.byKey(const ValueKey('home-completed-list'));
      expect(completedList, findsOneWidget);
      expect(find.descendant(of: completedList, matching: find.text('Spazzolata')), findsOneWidget);
      expect(find.text('Nessuna attività in questo giorno.'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(reminders: _Reminders(() async => throw Exception('offline'))));
      await _load(tester);
      expect(find.byKey(const ValueKey('home-header-today')), findsNothing);
      expect(find.byKey(const ValueKey('home-day-free')), findsNothing);
      expect(find.byKey(const ValueKey('home-day-completed')), findsNothing);
    });

    testWidgets('free day art scales down and real calendar action remains reachable at 2x', (tester) async {
      _size(tester, const Size(320,568), text:2);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);
      final card = find.byKey(const ValueKey('home-day-free'));
      final scroll = find.descendant(of: find.byType(HomeDashboardPage),
        matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(card, 120, scrollable: scroll, maxScrolls: 20);
      expect(tester.getSize(find.byKey(const ValueKey('home-free-day-art'))), const Size(48,48));
      final calendar = find.descendant(of: card,
        matching: find.widgetWithText(TextButton, appL10n.remindersViewCalendar));
      await tester.scrollUntilVisible(calendar, 120, scrollable: scroll, maxScrolls: 20);
      await tester.ensureVisible(calendar);
      await tester.pump();
      expect(calendar.hitTestable(), findsOneWidget);
      await _tap(tester,calendar);
      expect(find.byType(RemindersListPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the calendar starts below the neutral daily masthead', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final bandBottom = tester.getBottomLeft(find.byKey(const ValueKey('home-header'))).dy;
      final calendarTop = tester.getTopLeft(find.byType(HomeCalendarSection)).dy;
      expect(calendarTop, greaterThanOrEqualTo(bandBottom));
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
      expect(find.descendant(of: card, matching: find.text('11:00 · Lilla')), findsOneWidget);
      final avatar = find.descendant(of: card, matching: find.byType(PetRingAvatar));
      expect(avatar, findsOneWidget);
      final ring = tester.widget<Container>(
        find.descendant(of: avatar, matching: find.byType(Container)).first,
      );
      expect(((ring.decoration! as BoxDecoration).border! as Border).top.color, AppIdentityColors.amber);
      expect(tester.widget<Container>(card).decoration, isA<BoxDecoration>());
      expect((tester.widget<Container>(card).decoration! as BoxDecoration).color, AppColors.surface);
      expect(tester.getSize(find.byKey(const ValueKey('home-now-done'))).height,
          greaterThanOrEqualTo(48));
    });

    testWidgets('a done one gives way to the next; the ring says how much is done',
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
      expect(find.descendant(of: card, matching: find.text('Spazzolata')), findsNothing);
      expect(find.bySemanticsLabel('1 attività fatta su 3 oggi'), findsOneWidget);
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
      expect(find.descendant(of: card, matching: find.text('Domani, 09:00 · Lilla')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-now-progress')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_home(
        reminders: _Reminders(() async => [
          _reminder('l', 'Vaccino', _lilla, DateTime(2026, 11, 30, 10)),
        ]),
      ));
      await _load(tester);
      expect(find.byKey(const ValueKey('home-now')), findsNothing);
      expect(find.text('In programma'), findsNothing);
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
            dueAt: DateTime(2026, 11, 24),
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
          of: find.byKey(const ValueKey('home-today')),
          matching: find.text('Farmaco'),
        ),
        findsOneWidget,
      );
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
  });

  group('I tuoi animali', () {
    testWidgets('a breed longer than the card is made smaller, never split inside a word '
        '(col-est-home, 9 Dec)', (tester) async {
      _size(tester, _tall);
      _seedPets([_pet('kiwi', 'Kiwi', species: 'Uccelli', breed: 'Canarino')]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final word = find.descendant(
        of: find.byKey(const ValueKey('home-pet-kiwi')),
        matching: find.text('Canarino'),
      );
      expect(tester.widget<Text>(word).style!.fontSize, lessThan(13));
      // One line: the word was not split onto a second one (test letters are
      // squares, so a short breed already overflows the card here).
      final paragraph = tester.renderObject<RenderParagraph>(word);
      expect(paragraph.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(paragraph.size.width + 0.5));
    });

    testWidgets('a card per animal and "Aggiungi"; those in Ricordi are not here', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo, _pet('nuvola', 'Nuvola', isMemorial: true)]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.byKey(const ValueKey('home-pet-lilla')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-pet-ciuffo')), findsOneWidget);
      expect(find.text('Nuvola'), findsNothing);
      expect(
        find.descendant(of: find.byKey(const ValueKey('home-pet-lilla')), matching: find.text('Gatto')),
        findsOneWidget,
        reason: 'no breed: the kind of animal',
      );
      expect(find.text('Coniglio nano'), findsOneWidget);
      expect(find.text('Aggiungi'), findsOneWidget);
    });

    testWidgets('without a photo: the figure of the species in a ring of the pet\'s colour',
        (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final card = find.byKey(const ValueKey('home-pet-ciuffo'));
      expect(find.descendant(of: card, matching: find.byType(SpeciesFigure)), findsOneWidget);
      final ring = tester.widget<Container>(
        find
            .descendant(
              of: find.descendant(of: card, matching: find.byType(PetRingAvatar)),
              matching: find.byType(Container),
            )
            .first,
      );
      final border = (ring.decoration! as BoxDecoration).border! as Border;
      expect(border.top.color, AppIdentityColors.violet);
    });

    testWidgets('a tap opens the animal\'s page', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-pet-ciuffo')));

      final page = tester.widget<PetDetailPage>(find.byType(PetDetailPage));
      expect(page.pet?.id, 'ciuffo');
    });

    testWidgets('"Aggiungi" opens the creation of an animal', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-add-pet')));

      expect(find.byType(PetCreatePage), findsOneWidget);
    });

    testWidgets('every card is read as one button and is at least 48 px', (tester) async {
      final handle = tester.ensureSemantics();
      _size(tester, const Size(320, 2400));
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.bySemanticsLabel('Lilla, Gatto'), findsOneWidget);
      expect(find.bySemanticsLabel('Ciuffo, Coniglio nano'), findsOneWidget);
      expect(find.bySemanticsLabel('Aggiungi un animale'), findsOneWidget);
      for (final key in [
        'home-pet-lilla',
        'home-add-pet',
        'home-ask-quokka',
        'home-now-done',
        'home-news-more',
      ]) {
        final box = tester.getSize(find.byKey(ValueKey(key)));
        expect(box.shortestSide, greaterThanOrEqualTo(48), reason: key);
      }
      handle.dispose();
    });

    testWidgets('a new animal shows up without reopening Home', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.text('Ciuffo'), findsNothing);

      await PetDemoStore.instance.upsert(_ciuffo);
      await _load(tester);

      expect(find.byKey(const ValueKey('home-pet-ciuffo')), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('no animal: the invitation, no chat band', (tester) async {
      _size(tester, _tall);
      _seedPets(const []);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.byKey(const ValueKey('home-first-pet-hero')), findsOneWidget);
      expect(find.text('Nessun pet ancora'), findsOneWidget);
      expect(find.text('Aggiungi un animale'), findsOneWidget);
      expect(find.byType(HomeAskQuokkaBand), findsNothing);
      expect(find.byType(HomeCalendarSection), findsNothing, reason: 'no animal, no reminders');

      await _tap(tester, find.byKey(const ValueKey('home-add-pet')));
      expect(find.byType(PetCreatePage), findsOneWidget);
    });

    testWidgets('only animals in Ricordi: the soft wording, no push', (tester) async {
      _size(tester, _tall);
      _seedPets([_pet('nuvola', 'Nuvola', isMemorial: true)]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.text('Quando vorrai, potrai aggiungere un nuovo profilo.'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-first-pet-hero')), findsNothing);
      expect(find.text('Nessun pet ancora'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(HomeAskQuokkaBand), findsNothing);
      expect(find.byType(HomeCalendarSection), findsNothing);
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
      expect(find.byKey(const ValueKey('home-pet-lilla')), findsOneWidget);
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
      expect(find.byKey(const ValueKey('home-first-pet-hero')), findsNothing);
      expect(find.text('Nessun pet ancora'), findsNothing);

      fail = false;
      await _tap(tester, find.byKey(const ValueKey('home-pets-retry')));
      expect(find.byKey(const ValueKey('home-pet-lilla')), findsOneWidget);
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

    testWidgets('the calendar cannot be read: it says so and "Riprova" asks again', (tester) async {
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
      await _tap(tester, find.byKey(const ValueKey('home-calendar-retry')));
      expect(find.descendant(of:find.byKey(const ValueKey('home-now')),matching:find.text('Spazzolata')), findsOneWidget);
    });
  });

  group('Chiedi a Quokka', () {
    testWidgets('the quokka is the app\'s own, light on petrol, in a light frame', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(find.descendant(of:find.byType(HomeAskQuokkaBand),matching:find.byIcon(Icons.chat_bubble_outline_rounded)),findsOneWidget);
      expect(find.byType(QuokkaHeadRound),findsNothing);

    });

    testWidgets('one animal: a tap opens a new chat with it, with no question', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Scrivi una domanda su Lilla'), findsOneWidget);
      expect(find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Per quale animale?'), findsNothing);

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
      expect(find.byWidgetPredicate((w)=>w is Semantics && w.properties.label=='Per quale animale?'), findsOneWidget);

      await _tap(tester, find.byKey(const ValueKey('home-ask-quokka')));
      expect(find.byType(ChatPetPickerPage), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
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
      expect(find.byType(ChatPetPickerPage), findsOneWidget);
      await _tap(tester, find.byTooltip('Indietro'));
      expect(find.byType(ChatPetPickerPage), findsNothing);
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

  group('Il tuo calendario', () {
    Finder chip(int day) => find.byWidgetPredicate(
          (widget) => widget is HomeDayChip && widget.day == DateTime(2026, 11, day),
        );
    /// What the mark under a day reads: the animal's initial (one animal) or
    /// how many activities (more); null when the day has none.
    String? mark(WidgetTester tester, int day) {
      final marks = find.descendant(of: chip(day), matching: find.byType(DayMark));
      if (marks.evaluate().isEmpty) return null;
      return tester.widget<Text>(find.descendant(of: marks, matching: find.byType(Text))).data;
    }

    /// The ring colour of the mark under a day.
    Color? ring(WidgetTester tester, int day) {
      final box = tester.widget<Container>(find.descendant(
        of: find.descendant(of: chip(day), matching: find.byType(DayMark)),
        matching: find.byType(Container),
      ).first);
      return ((box.decoration! as BoxDecoration).border! as Border).top.color;
    }

    testWidgets('the animal is told by its initial in a ring of its colour, never by colour '
        'alone (col-est-accessibile, 9 Dec)', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      expect(mark(tester, 26), 'L');
      expect(ring(tester, 26), AppIdentityColors.amber);
      expect(mark(tester, 28), 'C');
      expect(ring(tester, 28), AppIdentityColors.violet);
      // Two activities: how many, as in the reminders calendar.
      expect(mark(tester, 25), '2');
      expect(mark(tester, 27), isNull);
      expect(find.text('5 attività nei prossimi 10 giorni'), findsOneWidget);
    });

    testWidgets('a busy day shows how many; the day says them all aloud', (tester) async {
      _size(tester, _tall);
      final pets = [
        for (final (i, colour) in AppIdentityColors.palette.take(5).indexed)
          _pet('p$i', 'Animale$i', identityColor: colour),
      ];
      _seedPets(pets);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => [
            for (final pet in pets) _reminder('r-${pet.id}', 'Pappa', pet, DateTime(2026, 11, 27, 8)),
          ])));
      await _load(tester);

      expect(mark(tester, 27), '5');
      // What the day says aloud counts them all (test/shared/accessibility_round2_test.dart).
      expect(tester.widget<HomeDayChip>(chip(27)).markers, hasLength(5));
    });

    testWidgets('today is a solid accent block with paper text', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final block = tester.widget<Container>(
        find.descendant(of: chip(25), matching: find.byType(Container)).first,
      );
      expect((block.decoration! as BoxDecoration).color, AppColors.primary);
      final number = tester.widget<Text>(find.descendant(of: chip(25), matching: find.text('25')));
      expect(number.style?.color, AppColors.surface);
      final other = tester.widget<Container>(
        find.descendant(of: chip(26), matching: find.byType(Container)).first,
      );
      expect(other.decoration, isNull);
    });

    testWidgets('today: its activities by time, with the animal', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla, _ciuffo]);
      await tester.pumpWidget(_home());
      await _load(tester);

      final panel = find.byKey(const ValueKey('home-today'));
      final first = find.descendant(of: find.byKey(const ValueKey('home-now')), matching: find.text('Spazzolata'));
      final second = find.descendant(of: panel, matching: find.text('Visita di controllo'));
      expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
      expect(find.descendant(of: find.byKey(const ValueKey('home-now')), matching: find.text('11:00 · Lilla')), findsOneWidget);
      expect(find.descendant(of: panel, matching: find.text('17:30 · Ciuffo')), findsOneWidget);
      expect(find.text('Antiparassitario'), findsNothing, reason: 'that is tomorrow');
    });

    testWidgets('a day without activities today says so', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home(reminders: _Reminders(() async => const [])));
      await _load(tester);
      expect(find.text('Nessuna attività in questo giorno.'), findsOneWidget);
    });

    testWidgets('the weeks and the first day follow the settings', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);
      expect(find.byType(HomeDayChip), findsNWidgets(14));
      expect(
        tester.widget<HomeDayChip>(find.byType(HomeDayChip).first).day,
        DateTime(2026, 11, 23),
      );

      await LayoutSettingsStore.instance.update(
        const LayoutSettings(weeksShown: 1, weekStartDay: WeekStartDay.sunday),
      );
      await _load(tester);
      expect(find.byType(HomeDayChip), findsNWidgets(7));
      expect(
        tester.widget<HomeDayChip>(find.byType(HomeDayChip).first).day,
        DateTime(2026, 11, 22),
      );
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
      expect(mark(tester, 25), 'L');
    });

    testWidgets('a tap opens the reminders', (tester) async {
      _size(tester, _tall);
      _seedPets([_lilla]);
      await tester.pumpWidget(_home());
      await _load(tester);

      await _tap(tester, find.byKey(const ValueKey('home-calendar')));

      expect(find.byType(RemindersListPage), findsOneWidget);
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

      final figure = tester.widget<SpeciesFigure>(find.descendant(of:card,matching:find.byType(SpeciesFigure)));
      expect(SpeciesFigure.figureFor(figure.species),AnimalFigure.cat);
      expect(figure.showBackground,isFalse);

      expect(find.descendant(of: card, matching: find.text('Gatto')), findsOneWidget);
      final source = tester.widget<Text>(
        find.descendant(of: card, matching: find.byKey(const ValueKey('home-news-source'))),
      );
      expect(source.data, newsSourceLine(_news['Gatto']!.single));
      expect(source.data, startsWith('Fonte di esempio'));
      expect(source.data, contains('25'));
      expect(
        find.descendant(of: card, matching: find.byIcon(Icons.chevron_right_rounded)),
        findsOneWidget,
      );
      final title = tester.widget<Text>(find.text('Il gatto anziano che cambia abitudini'));
      expect(title.maxLines, 3);
      expect(title.style?.fontFamily, AppTextStyles.sans);
    });

    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      testWidgets('news title lines are not vertically cut at $width / $scale', (tester) async {
        _size(tester, Size(width, 824));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        const title = 'Il giorno dedicato agli animali';
        final item = PetNewsItem(species: 'Generale', title: title, extract: 'Fonte di esempio',
          sourceUrl: 'https://example.com/news', publishedAt: DateTime(2026, 12, 22));
        await tester.pumpWidget(MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Padding(
            padding: const EdgeInsets.all(20),
            child: HomeNewsCarousel(items: [item], onOpen: (_) {}),
          )),
        ));
        await tester.pump();
        final titleFinder = find.byKey(const ValueKey('home-news-title'));
        final paragraph = tester.renderObject<RenderParagraph>(titleFinder);
        final boxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: title.length));
        expect(boxes, isNotEmpty);
        if (scale == 1.0) expect(paragraph.didExceedMaxLines, isFalse);
        expect(boxes.every((box) => box.bottom <= paragraph.size.height + 1), isTrue);
        expect(tester.getRect(titleFinder).bottom, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('home-news-category'))).top + 1));
        expect(tester.takeException(), isNull);
      });
    }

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

      final start = tester.getTopLeft(find.byKey(const ValueKey('home-calendar'))).dx;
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
}