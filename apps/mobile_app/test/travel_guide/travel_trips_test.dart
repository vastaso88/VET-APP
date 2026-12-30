import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/location/data/location_preference_store.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_cards_repository.dart';
import 'package:vet_app_mobile/features/travel_guide/data/travel_trips_store.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_briefing.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_card.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_guide_data.dart';
import 'package:vet_app_mobile/features/travel_guide/domain/travel_trip.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/pages/travel_guide_page.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/pages/travel_trip_page.dart';
import 'package:vet_app_mobile/features/travel_guide/presentation/widgets/travel_point_row.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

import '../support/fields.dart';

class _NoCards implements TravelCardsRepository {
  @override
  Future<List<TravelCard>> fetchAll() async => const [];
}

const _luna = PetProfile(
  id: 'luna',
  name: 'Luna',
  species: 'Cane',
  breed: '',
  birthDateLabel: '',
  sex: 'Femmina',
  weightLabel: '',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'P',
  accentColor: Colors.white,
  identityColor: Colors.green,
);

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

Map<String, dynamic> _json() =>
    jsonDecode(File(TravelGuideData.asset).readAsStringSync()) as Map<String, dynamic>;

void main() {
  late TravelGuideData data;
  final store = TravelTripsStore.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store.debugReset();
    PetDemoStore.instance.reset();
    data = TravelGuideData.fromJson(_json());
    await LocationPreferenceStore.instance.update(const UserLocationPreference(
      home: Coordinates(latitude: 45.46, longitude: 9.19),
      homeCountryCode: 'IT',
    ));
  });

  const cat = TripTraveller(species: TravelSpecies.cat);
  const dog = TripTraveller(species: TravelSpecies.dog);

  const argo = TripTraveller(
      petId: 'argo', name: 'Argo', species: TravelSpecies.dog, birthDateLabel: '01 feb 2015');

  /// As a phone that starts the app again.
  Future<void> restart() async {
    store.debugReset();
    await store.ensureLoaded();
  }

  group('store', () {
    test('several trips, each with its own list, survive a restart', () async {
      final one = (await store.add(fromCode: 'IT', toCode: 'FR', travellers: [cat]))!;
      final two = (await store.add(fromCode: 'IT', toCode: 'MA', travellers: [dog, cat]))!;
      expect(one.id, isNot(two.id));
      await store.update(
          one.id,
          (trip) => trip.copyWith(
                name: 'Natale dai nonni',
                done: {'there:chip'},
                ownRows: [const TripOwnRow(id: 'a', text: 'Trasportino', done: true)],
              ));
      await restart();

      expect(store.trips.map((trip) => trip.toCode), ['MA', 'FR']);
      final kept = store.byId(one.id)!;
      expect(kept.name, 'Natale dai nonni');
      expect(kept.done, {'there:chip'});
      expect((kept.ownRows.single.text, kept.ownRows.single.done), ('Trasportino', true));
      expect(store.byId(two.id)!.done, isEmpty);
      expect(store.byId(two.id)!.travellers, [dog, cat]);
    });

    test('sign-out leaves nothing on the phone', () async {
      await store.add(fromCode: 'IT', toCode: 'FR', travellers: [cat]);
      // Also when this start of the app never opened the section.
      store.debugReset();
      await store.clear();
      expect(store.trips, isEmpty);
      expect((await SharedPreferences.getInstance()).containsKey(TravelTripsStore.storageKey),
          isFalse);
    });

    test('what cannot be read does not take the other trips with it', () async {
      await store.add(fromCode: 'IT', toCode: 'FR', travellers: [cat]);
      final preferences = await SharedPreferences.getInstance();
      final kept = jsonDecode(preferences.getString(TravelTripsStore.storageKey)!) as List<dynamic>;
      await preferences.setString(
          TravelTripsStore.storageKey,
          jsonEncode([
            {'id': 3},
            ...kept
          ]));
      await restart();
      expect(store.trips.single.toCode, 'FR');

      await preferences.setString(TravelTripsStore.storageKey, 'rotto');
      await restart();
      expect(store.trips, isEmpty);
    });

    test('there is a limit, and a deleted trip does not come back', () async {
      for (var i = 0; i < TravelTripsStore.maxTrips; i++) {
        expect(await store.add(fromCode: 'IT', toCode: 'FR', travellers: [cat]), isNotNull);
      }
      expect(await store.add(fromCode: 'IT', toCode: 'FR', travellers: [cat]), isNull);
      expect(store.trips.map((trip) => trip.id).toSet(), hasLength(TravelTripsStore.maxTrips));

      final gone = store.trips.first.id;
      await store.remove(gone);
      await store.update(gone, (trip) => trip.copyWith(name: 'x'));
      expect(store.byId(gone), isNull);
    });
  });

  group('rows', () {
    TripToday today(TravelTrip trip, [TravelGuideData? other]) =>
        TripToday.of(trip, data: other ?? data, pets: const [], today: data.rulesCheckedOn);
    TravelTrip trip(String to, {Set<String> seen = const {}, Set<String> done = const {}}) =>
        TravelTrip(
            id: 'x', fromCode: 'IT', toCode: to, travellers: const [dog], seen: seen, done: done);

    test('every point of the briefing is in the list once, but for what is only said', () {
      for (final to in ['FR', 'GB', 'MA', 'JP', 'SM', 'AL', 'IE']) {
        final now = today(trip(to));
        expect(
          {for (final row in now.rows) row.key},
          {
            for (final point in now.briefing.there)
              if (!travelNotesOnly.contains(point)) 'there:${point.name}',
            for (final point in now.briefing.back) 'back:${point.name}',
            'there:vetVisit',
            'there:transport',
            'there:lastCheck',
          },
          reason: to,
        );
        expect({for (final row in now.rows) row.key}, hasLength(now.rows.length), reason: to);
      }
    });

    test('the test for the way back is among the things to do months before', () {
      final row =
          today(trip('MA')).rows.firstWhere((r) => r.point == TravelPoint.returnAntibodyNeeded);
      expect(row.part, TripPart.prepare);
      expect(row.key, 'back:returnAntibodyNeeded');
    });

    test('what the country of arrival decides is asked at once, not in the last days', () {
      final asked = today(trip('AU')).rows.where((r) => r.point.name.startsWith('form'));
      expect(asked, isNotEmpty);
      for (final row in asked) {
        // Only the visit just before leaving belongs to the last days.
        expect(row.part, row.point == TravelPoint.formExam ? TripPart.leaving : TripPart.first,
            reason: row.key);
      }
    });

    test('a rule that is there since the last time is new, a tick of one gone counts no more', () {
      final before = today(trip('FR')).rows.map((row) => row.key).toSet();
      final now = today(trip('FR',
          seen: before.difference({'there:puppies'}), done: {'there:chip', 'there:gone'}));
      expect(now.newKeys, {'there:puppies'});
      expect(now.done, 1);
      expect(today(trip('FR')).newKeys, isEmpty, reason: 'never opened: nothing is news');
    });

    const fish = [
      TripTraveller(petId: 'f1', name: 'Uno'),
      TripTraveller(petId: 'f2', name: 'Due'),
      TripTraveller(petId: 'f3', name: 'Tre'),
    ];
    List<TravelPoint> thereFor(List<TripTraveller> who) => briefingFor(
          data: data,
          fromCode: 'IT',
          toCode: 'FR',
          travellers: who,
          today: data.rulesCheckedOn,
        ).there;

    test('animals without rules make nobody a puppy, nor many', () {
      final points = thereFor([argo, ...fish]);
      expect(points, isNot(contains(TravelPoint.puppies)));
      expect(points, isNot(contains(TravelPoint.manyAnimals)));
      expect(thereFor([argo, dog]), contains(TravelPoint.puppies), reason: 'age unknown');
      expect(thereFor([dog]), contains(TravelPoint.manyAnimals), reason: 'only the species');
    });

    test('a grown-up pet that is deleted does not turn into a puppy', () async {
      final saved = (await store.add(fromCode: 'IT', toCode: 'FR', travellers: [argo]))!;
      await restart();
      final now = today(store.byId(saved.id)!);
      expect(now.rows.map((row) => row.point), isNot(contains(TravelPoint.puppies)));
    });

    test('rules too old to be shown are not shown in a saved trip either', () {
      final json = _json();
      (json['rules'] as Map<String, dynamic>)['checked_on'] = '2020-01-01';
      final now = today(trip('FR', seen: {'there:chip'}), TravelGuideData.fromJson(json));
      expect(now.rows.map((row) => row.point),
          [TravelPoint.vetVisit, TravelPoint.transport, TravelPoint.lastCheck]);
      expect(now.newKeys, isEmpty);
    });
  });

  group('one list for each animal', () {
    const thor = TripTraveller(petId: 'thor', name: 'Thor', species: TravelSpecies.dog);
    const micio = TripTraveller(petId: 'micio', name: 'Micio', species: TravelSpecies.cat);
    const luna = TripTraveller(petId: 'luna', name: 'Luna', species: TravelSpecies.dog);

    TripToday today(TravelTrip trip) =>
        TripToday.of(trip, data: data, pets: const [], today: data.rulesCheckedOn);
    TravelTrip trip(List<TripTraveller> who, {Set<String> done = const {}, String to = 'AL'}) =>
        TravelTrip(id: 'x', fromCode: 'IT', toCode: to, travellers: who, done: done);

    test('one animal keeps the keys of the lists already saved', () {
      final rows = today(trip([thor])).rows;
      expect(rows.every((row) => row.traveller == null), isTrue);
      expect(rows.map((row) => row.key), contains('back:returnAntibodyNeeded'));
    });

    test('several animals: what is for all once, the rest for each of them', () {
      final rows = today(trip([thor, micio])).rows;
      final forAll = rows.where((row) => row.traveller == null).map((row) => row.point);
      expect(forAll, containsAll([TravelPoint.vetVisit, TravelPoint.countryDecides]));
      expect(forAll, isNot(contains(TravelPoint.chip)));
      Iterable<TravelPoint> of(TripTraveller one) =>
          rows.where((row) => row.traveller == one).map((row) => row.point);
      expect(of(thor), contains(TravelPoint.returnAntibodyNeeded));
      expect(of(micio), contains(TravelPoint.returnAntibodyNeeded));
      // Only the dog has a tapeworm row, if the country asks for it.
      expect(of(micio), isNot(contains(TravelPoint.tapeworm)));
      expect({for (final row in rows) row.key}, hasLength(rows.length));
    });

    test('a tick of the old list counts for each animal, and changing one keeps the others', () {
      final saved = trip([thor, luna], done: {'there:chip', 'there:vetVisit'});
      final now = today(saved);
      final chips = now.rows.where((row) => row.point == TravelPoint.chip).toList();
      expect(chips, hasLength(2));
      expect(chips.every(saved.isDone), isTrue);
      expect(saved.isDone(now.rows.firstWhere((row) => row.point == TravelPoint.vetVisit)), isTrue);

      final after = saved.copyWith(done: saved.doneAfterTick(now.rows, chips.first, on: false));
      expect(after.isDone(chips.first), isFalse);
      expect(after.isDone(chips.last), isTrue);
      expect(after.done, isNot(contains('there:chip')));
    });

    test('who is left keeps what was done for him, who joins has it all to do', () {
      final one = trip([thor], done: {'there:chip', 'there:vetVisit'});
      final both = one.copyWith(travellers: [thor, luna]);
      final next = one.doneWhenTravellersChange(today(one).rows, today(both).rows, [thor, luna]);
      expect(next, containsAll(['there:chip@thor', 'there:vetVisit']));
      expect(next, isNot(contains('there:chip@luna')));

      // Back to one: the animal that stays keeps its tick.
      final twoDone = both.copyWith(done: {'there:chip@thor', 'there:vetVisit'});
      final single = twoDone.copyWith(travellers: [luna]);
      final after =
          twoDone.doneWhenTravellersChange(today(twoDone).rows, today(single).rows, [luna]);
      expect(after, contains('there:vetVisit'));
      expect(after, isNot(contains('there:chip')));
    });

    test('a list of the older kind is not told to have new rows when it is opened', () {
      final saved = trip([thor, luna], done: const {}).copyWith(seen: {
        for (final row in today(trip([thor])).rows) row.key
      });
      expect(today(saved).newKeys, isEmpty);
    });

    test('the parts are in the order they are done, with their own words', () {
      final rows = today(trip([thor])).rows;
      final parts = rows.map((row) => row.part).toList();
      expect(parts, orderedEquals([...parts]..sort((a, b) => a.index.compareTo(b.index))));
      expect(rows.first.point, TravelPoint.vetVisit);
      expect(rows.last.part, TripPart.back);
    });
  });

  group('screen', () {
    Future<void> tall(WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> open(WidgetTester tester) async {
      await tall(tester);
      await tester.pumpWidget(
          _app(TravelGuidePage(repository: _NoCards(), data: data, today: data.rulesCheckedOn)));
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

    Finder row(String title) => find.widgetWithText(TravelPointRow, title);

    testWidgets('two trips are kept, and a tap opens the list of each', (tester) async {
      await open(tester);
      expect(find.text('I tuoi viaggi'), findsNothing);
      await tester.tap(find.text('Cane'));
      await goTo(tester, 'franc', 'Francia');
      await tester.tap(find.text('Crea la lista del viaggio'));
      await tester.pumpAndSettle();

      expect(find.byType(TravelTripPage), findsOneWidget);
      expect(find.text('Italia → Francia'), findsOneWidget);
      await tester.tap(find.text('Microchip, prima del vaccino'));
      await tester.pumpAndSettle();
      expect(tester.widget<TravelPointRow>(row('Microchip, prima del vaccino')).done, isTrue);

      await tester.enterText(find.byKey(const ValueKey('trip-new-row')), 'Trasportino');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TripCheckRow, 'Trasportino'), findsOneWidget);
      await tester.tap(find.byTooltip('Indietro'));
      await tester.pumpAndSettle();

      // The page is ready for another one, and says how far the first is.
      expect(find.text('I tuoi viaggi'), findsOneWidget);
      expect(find.textContaining('Manca ancora: dove vai.'), findsOneWidget);
      expect(find.textContaining('1 di '), findsOneWidget);
      await goTo(tester, 'maro', 'Marocco');
      await tester.tap(find.text('Crea la lista del viaggio'));
      await tester.pumpAndSettle();
      expect(find.text('Trasportino'), findsNothing);
      await tester.tap(find.byTooltip('Indietro'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Italia → Francia'));
      await tester.pumpAndSettle();
      expect(find.text('Trasportino'), findsOneWidget);
      expect(tester.widget<TravelPointRow>(row('Microchip, prima del vaccino')).done, isTrue);
    });

    testWidgets('the same trip is opened again, not saved twice by mistake', (tester) async {
      await store.add(fromCode: 'IT', toCode: 'FR', travellers: [dog]);
      await open(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Cane'));
      await goTo(tester, 'franc', 'Francia');
      expect(find.text('Crea la lista del viaggio'), findsNothing);
      await tester.tap(find.text('Apri la lista di questo viaggio'));
      await tester.pumpAndSettle();
      expect(find.byType(TravelTripPage), findsOneWidget);
      expect(store.trips, hasLength(1));
    });

    Future<TravelTrip> openTrip(WidgetTester tester) async {
      await tall(tester);
      final trip = (await store.add(fromCode: 'IT', toCode: 'FR', travellers: [dog]))!;
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) =>
                  TravelTripPage(tripId: trip.id, data: data, today: data.rulesCheckedOn))),
          child: const Text('apri'),
        ),
      )));
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();
      return trip;
    }

    testWidgets('an own row is edited, deleted and taken back', (tester) async {
      final trip = await openTrip(tester);
      Future<void> add(String text) async {
        await tester.enterText(find.byKey(const ValueKey('trip-new-row')), text);
        await tester.tap(find.byTooltip('Aggiungi'));
        await tester.pumpAndSettle();
      }

      await add('  Ciotola ');
      await add('   ');
      await add('Coperta');
      expect(store.byId(trip.id)!.ownRows.map((r) => r.text), ['Ciotola', 'Coperta']);

      await tester.tap(find.byTooltip('Modifica la riga: Ciotola'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifica'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Ciotola grande');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Modifica la riga: Ciotola grande'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();
      expect(store.byId(trip.id)!.ownRows.map((r) => r.text), ['Coperta']);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(store.byId(trip.id)!.ownRows.map((r) => r.text), ['Ciotola grande', 'Coperta']);
    });

    testWidgets('a trip is named, and deleted only after a yes', (tester) async {
      final trip = await openTrip(tester);
      Future<void> choose(String action) async {
        await tester.tap(find.byTooltip('Opzioni del viaggio'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
      }

      await choose('Dai un nome al viaggio');
      await tester.enterText(find.byType(TextField).last, 'Dai nonni');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(find.text('Dai nonni'), findsOneWidget);

      await choose('Elimina il viaggio');
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(store.byId(trip.id), isNotNull);
      await choose('Elimina il viaggio');
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();
      expect(store.trips, isEmpty);
      expect(find.text('apri'), findsOneWidget);
    });

    testWidgets('who joins later has everything still to do, who left the pets can stay',
        (tester) async {
      await tall(tester);
      await PetDemoStore.instance.upsert(_luna);
      final trip = (await store.add(fromCode: 'IT', toCode: 'FR', travellers: [argo]))!;
      await store.update(
          trip.id, (trip) => trip.copyWith(done: {'there:chip', 'there:rabies', 'there:gone'}));
      await tester.pumpWidget(
          _app(TravelTripPage(tripId: trip.id, data: data, today: data.rulesCheckedOn)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Opzioni del viaggio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cambia chi parte'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(CheckboxListTile, 'Argo'), findsOneWidget);
      await tester.tap(find.widgetWithText(CheckboxListTile, _luna.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(store.byId(trip.id)!.travellers.map((one) => one.name),
          containsAll(['Argo', _luna.name]));
      // Argo keeps what was done for him, Luna has all still to do.
      expect(store.byId(trip.id)!.done, {'there:gone', 'there:chip@argo', 'there:rabies@argo'});
      expect(find.textContaining('di nuovo da fare'), findsOneWidget);
    });

    testWidgets('two animals: a list for all and one for each, ticked apart', (tester) async {
      await tall(tester);
      const thor = TripTraveller(petId: 'thor', name: 'Thor', species: TravelSpecies.dog);
      const micio = TripTraveller(petId: 'micio', name: 'Micio', species: TravelSpecies.cat);
      final trip = (await store.add(fromCode: 'IT', toCode: 'AL', travellers: [thor, micio]))!;
      // A list of build 60: one tick for everybody.
      await store.update(trip.id, (trip) => trip.copyWith(done: {'there:chip'}));
      await tester.pumpWidget(
          _app(TravelTripPage(tripId: trip.id, data: data, today: data.rulesCheckedOn)));
      await tester.pumpAndSettle();

      expect(find.text('Per tutti, una volta sola'), findsOneWidget);
      expect(find.text('Thor'), findsWidgets);
      expect(find.text('Micio'), findsWidgets);
      expect(find.textContaining('Per tempo'), findsNothing);
      expect(find.text('Microchip, prima del vaccino'), findsNWidgets(2));
      // Both start as done, from the old list.
      expect(
          tester
              .widgetList<TravelPointRow>(row('Microchip, prima del vaccino'))
              .every((r) => r.done),
          isTrue);

      await tester.tap(find.text('Microchip, prima del vaccino').first);
      await tester.pumpAndSettle();
      final done = store.byId(trip.id)!.done;
      expect(done, contains('there:chip@micio'));
      expect(done, isNot(contains('there:chip@thor')));
      expect(done, isNot(contains('there:chip')));
      await tester.scrollUntilVisible(find.textContaining('Ambasciata o consolato'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.textContaining('Servizio veterinario della tua ASL'), findsOneWidget);
    });

    testWidgets('a trip outlives a pet that is deleted', (tester) async {
      await tall(tester);
      final trip = (await store.add(fromCode: 'IT', toCode: 'FR', travellers: [
        const TripTraveller(petId: 'gone', name: 'Moka', species: TravelSpecies.dog),
      ]))!;
      await tester.pumpWidget(
          _app(TravelTripPage(tripId: trip.id, data: data, today: data.rulesCheckedOn)));
      await tester.pumpAndSettle();
      expect(find.text('Moka'), findsOneWidget);
      expect(row('Vaccino antirabbico valido'), findsOneWidget);
    });
  });
}
