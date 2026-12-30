import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_models.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_motion.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_widgets.dart';
import 'package:vet_app_mobile/features/pets/data/pet_avatar_remote.dart';
import 'package:vet_app_mobile/features/pets/data/pet_avatar_store.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_avatar_rules.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_avatar_editor_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_data_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/species_figure.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';

final _dog = samplePets.firstWhere((pet) => pet.species == 'Cane');
final _store = PetAvatarStore.instance;
final _model = avatarModels[AvatarSpecies.dog]![2];

class _Server implements PetAvatarRemote {
  final rows = <String, Map<String, dynamic>>{};
  Object? error;

  /// Holds the answer to [fetch] back until it completes.
  Completer<void>? slow;

  @override
  Future<List<Map<String, dynamic>>> fetch() async {
    final answer = [...rows.values];
    await slow?.future;
    if (error case final error?) throw error;
    return answer;
  }

  @override
  Future<void> save(String petId, {required Object recipe, required bool shown}) async {
    if (error case final error?) throw error;
    rows[petId] = {
      'pet_id': petId,
      'recipe': jsonDecode(jsonEncode(recipe)),
      'shown': shown,
    };
  }

  @override
  Future<void> delete(String petId) async {
    if (error case final error?) throw error;
    rows.remove(petId);
  }
}

Widget _app(Widget home, {bool calm = false}) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: calm),
        child: child!,
      ),
      home: home,
    );

/// As a phone started again, with what was written on it.
Future<void> _restart() async {
  _store.debugReset();
  await _store.ensureLoaded();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _store.debugReset();
  });

  group('from the profile', () {
    test('only the animals that have a drawing', () {
      expect(avatarKindOf('Cane', 'Beagle')?.species, AvatarSpecies.dog);
      expect(avatarKindOf('Gatto', '')?.species, AvatarSpecies.cat);
      expect(avatarKindOf('Piccoli mammiferi', 'Coniglio nano')?.species, AvatarSpecies.rabbit);
      expect(avatarKindOf('Piccoli mammiferi', 'Criceto')?.body, 'hamster');
      expect(avatarKindOf('Piccoli mammiferi', 'Cavia')?.body, 'cavy');
      expect(avatarKindOf('Piccoli mammiferi', 'Topo')?.body, 'mouse');
      for (final (species, breed) in [
        ('Pesce', ''),
        ('Uccello', 'Canarino'),
        ('Rettili e anfibi', 'Geco'),
        ('Piccoli mammiferi', 'Furetto'),
        ('Piccoli mammiferi', ''),
        ('Altro', 'Capra'),
      ]) {
        expect(avatarKindOf(species, breed), isNull, reason: '$species $breed');
      }
    });

    test('the size when it was given, and nothing guessed', () {
      final toy = startingAvatarOf(_dog.copyWith(dogSizeCategory: 'Toy'))!;
      final giant = startingAvatarOf(_dog.copyWith(dogSizeCategory: 'Gigante'))!;
      expect(toy.height, lessThan(giant.height));
      expect(toy.headSize, greaterThan(giant.headSize));
      expect(
        startingAvatarOf(_dog.copyWith(clearDogSizeCategory: true)),
        AvatarSpec.plain(AvatarSpecies.dog),
      );
    });

    test('the activity level sets how lively it is', () {
      expect(avatarTemperamentOf(_dog.copyWith(activityLevel: 'sedentary')),
          AvatarTemperament.tranquil);
      expect(avatarTemperamentOf(_dog.copyWith(activityLevel: 'active')),
          AvatarTemperament.lively);
      expect(avatarTemperamentOf(_dog.copyWith(clearActivityLevel: true)),
          AvatarTemperament.curious);
    });
  });

  group('on the phone', () {
    test('an avatar is there again the next time', () async {
      expect(await _store.save('a', PetAvatar(_model, shown: false)), isTrue);
      await _restart();
      expect(_store.of('a')!.spec, _model);
      expect(_store.of('a')!.shown, isFalse);
      expect(_store.of('b'), isNull);
    });

    test('one of a later version is not drawn nor lost', () async {
      final later = {
        'a': {
          'spec': {..._model.toJson(), 'schemaVersion': 9, 'wings': true},
          'shown': true,
        },
      };
      SharedPreferences.setMockInitialValues({PetAvatarStore.storageKey: jsonEncode(later)});
      await _restart();
      expect(_store.of('a'), isNull);
      expect(_store.isUnreadable('a'), isTrue);
      await _store.save('b', PetAvatar(_model));
      final written = (await SharedPreferences.getInstance()).getString(PetAvatarStore.storageKey)!;
      expect((jsonDecode(written) as Map)['a'], later['a']);
    });

    test('damaged data leave the photos', () async {
      SharedPreferences.setMockInitialValues({PetAvatarStore.storageKey: '[1'});
      await _restart();
      expect(_store.of('a'), isNull);
    });

    test('it goes with the animal, and all of them at sign-out', () async {
      final pets = PetDemoStore.instance..reset();
      addTearDown(pets.reset);
      await pets.upsert(_dog);
      await _store.save(_dog.id, PetAvatar(_model));
      await _store.save('other', PetAvatar(_model));
      await pets.delete(_dog.id);
      expect(_store.of(_dog.id), isNull);
      expect(_store.of('other'), isNotNull);
      await _store.setStill(true);
      await _store.clear();
      await _restart();
      expect(_store.of('other'), isNull);
      expect(_store.still, isFalse);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    });
  });

  group('with the account', () {
    late _Server server;
    final other = avatarModels[AvatarSpecies.dog]!.first;
    setUp(() => _store.debugRemote = server = _Server());

    /// The phone signed out and in again, or another phone.
    Future<void> signInAgain() async {
      await _store.clear();
      expect(_store.of('a'), isNull);
      await _store.sync();
    }

    test('an avatar is found again after signing out', () async {
      expect(await _store.save('a', PetAvatar(_model, shown: false)), isTrue);
      await signInAgain();
      expect(_store.of('a')!.spec, _model);
      expect(_store.of('a')!.shown, isFalse);
      expect(await _store.remove('a'), isTrue);
      expect(server.rows, isEmpty);
      await _store.sync();
      expect(_store.of('a'), isNull);
    });

    test('without a connection it waits on the phone, and goes later', () async {
      await _store.save('gone', PetAvatar(_model));
      server.error = TimeoutException('offline');
      expect(await _store.save('a', PetAvatar(_model)), isTrue);
      expect(await _store.remove('gone'), isTrue);
      await _store.sync();
      _store.debugReset();
      _store.debugRemote = server..error = null;
      await _store.ensureLoaded();
      expect(_store.of('a')!.spec, _model);
      expect(_store.of('gone'), isNull);
      expect(_store.isUnreadable('gone'), isFalse);
      await _store.sync();
      expect(server.rows.keys, ['a']);
      expect(_store.of('gone'), isNull);
    });

    test('the table still to be created: as without a connection', () async {
      server.error = const PostgrestException(message: 'no table', code: 'PGRST205');
      expect(await _store.save('a', PetAvatar(_model)), isTrue);
      expect(_store.of('a'), isNotNull);
    });

    test('refused by the server, the one before comes back', () async {
      await _store.save('a', PetAvatar(other));
      for (final (message, code) in [('pet_in_memories', 'PT409'), ('row-level', '42501')]) {
        server.error = PostgrestException(message: message, code: code);
        expect(await _store.save('a', PetAvatar(_model)), isFalse, reason: code);
        expect(_store.of('a')!.spec, other);
      }
    });

    test('what another phone changed or deleted wins over the copy', () async {
      await _store.save('a', PetAvatar(_model));
      await _store.save('b', PetAvatar(_model));
      server.rows['a']!['recipe'] = other.toJson();
      server.rows.remove('b');
      await _store.sync();
      expect(_store.of('a')!.spec, other);
      expect(_store.of('b'), isNull);
    });

    test('an answer already old does not undo what is saved meanwhile', () async {
      await _store.save('a', PetAvatar(other));
      server.slow = Completer();
      final sync = _store.sync();
      await pumpEventQueue();
      await _store.save('a', PetAvatar(_model));
      server.slow!.complete();
      await sync;
      expect(_store.of('a')!.spec, _model);
    });

    test('an answer for the account before never fills the next one', () async {
      await _store.save('a', PetAvatar(_model));
      server.slow = Completer();
      final sync = _store.sync();
      await pumpEventQueue();
      await _store.clear();
      server.slow!.complete();
      await sync;
      expect(_store.of('a'), isNull);
    });

    test('two choices in a row arrive in their order', () async {
      await Future.wait([
        _store.save('a', PetAvatar(other)),
        _store.save('a', PetAvatar(_model)),
      ]);
      expect(server.rows['a']!['recipe'], _model.toJson());
    });
  });

  group('the face of the animal', () {
    testWidgets('the avatar while it is shown, then the photo or the figure', (tester) async {
      await tester.pumpWidget(_app(Center(child: PetRingAvatar(pet: _dog))));
      expect(find.byType(SpeciesFigure), findsOneWidget);
      await _store.save(_dog.id, PetAvatar(_model));
      await tester.pump();
      expect(find.byType(AvatarPortraitDisc), findsOneWidget);
      await _store.save(_dog.id, PetAvatar(_model, shown: false));
      await tester.pump();
      expect(find.byType(AvatarPortraitDisc), findsNothing);
    });

    testWidgets('never the avatar of another species, which is kept', (tester) async {
      await _store.save(_dog.id, PetAvatar(_model));
      await tester.pumpWidget(
        _app(Center(child: PetRingAvatar(pet: _dog.copyWith(species: 'Gatto')))),
      );
      expect(find.byType(AvatarPortraitDisc), findsNothing);
      expect(_store.of(_dog.id), isNotNull);
    });
  });

  group('the editor', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(500, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    /// Lets the movement of a page end, with the avatar that never stops.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    testWidgets('from «Dati animale»: draw, save, open again, put the photo back, delete',
        (tester) async {
      tall(tester);
      await tester.pumpWidget(_app(PetDataPage(petId: _dog.id, initialPet: _dog)));
      await tester.tap(find.text('Crea avatar'));
      await settle(tester);
      await tester.tap(find.text('Esempio 3'));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await settle(tester);

      expect(find.byType(PetAvatarEditorPage), findsNothing);
      await _restart();
      expect(_store.of(_dog.id)!.spec, _model);
      expect(find.byType(AvatarRunner), findsOneWidget);
      expect(find.byType(AvatarPortraitDisc), findsOneWidget);

      await tester.tap(find.text('Mostralo al posto della foto'));
      await settle(tester);
      expect(find.byType(AvatarPortraitDisc), findsNothing);

      await tester.tap(find.text('Modifica avatar'));
      await settle(tester);
      await tester.tap(find.text('Lungo'));
      await tester.tap(find.text('Corto'));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await settle(tester);
      expect(_store.of(_dog.id)!.spec.longFur, isFalse);
      expect(_store.of(_dog.id)!.shown, isFalse, reason: 'editing does not hide the photo');

      await tester.tap(find.text('Elimina avatar'));
      await settle(tester);
      await tester.tap(find.text('Elimina'));
      await settle(tester);
      expect(_store.of(_dog.id), isNull);
      expect(find.text('Crea avatar'), findsOneWidget);
    });

    testWidgets('undo and redo, and leaving without saving asks first', (tester) async {
      tall(tester);
      await tester.pumpWidget(_app(const Scaffold()));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => PetAvatarEditorPage(pet: _dog, random: math.Random(1)),
      ));
      await settle(tester);
      AvatarSpec shown() => tester.widget<AvatarRunner>(find.byType(AvatarRunner)).spec;
      final start = shown();

      await tester.tap(find.byTooltip('Prova una combinazione a caso'));
      await tester.pump();
      final random = shown();
      expect(random, isNot(start));
      // The whole slide is one step back.
      await tester.drag(find.byType(Slider).first, const Offset(120, 0));
      await tester.pump();
      expect(shown().height, greaterThan(100));
      await tester.tap(find.byTooltip("Annulla l'ultima modifica"));
      await tester.pump();
      expect(shown(), random);
      await tester.tap(find.byTooltip("Annulla l'ultima modifica"));
      await tester.pump();
      expect(shown(), start);
      await tester.tap(find.byTooltip('Ripeti la modifica'));
      await tester.pump();
      expect(shown(), random);

      navigator.maybePop();
      await settle(tester);
      expect(find.byKey(const ValueKey('unsaved-leave')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('unsaved-leave')));
      await settle(tester);
      expect(find.byType(PetAvatarEditorPage), findsNothing);
      expect(_store.of(_dog.id), isNull);
    });

    testWidgets('a patch on the side of the animal, moved and taken off', (tester) async {
      tall(tester);
      await tester.pumpWidget(_app(PetAvatarEditorPage(pet: _dog)));
      AvatarSpec shown() => tester.widget<AvatarRunner>(find.byType(AvatarRunner)).spec;
      final tab = find.byKey(const ValueKey('avatar-tab-marks'));
      await tester.ensureVisible(tab);
      await tester.tap(tab);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('avatar-mark-eye_patch:right')));
      await tester.pump();
      expect(shown().marks.single.key, 'eye_patch:right');
      await tester.drag(find.byType(Slider).last, const Offset(150, 0));
      await tester.pump();
      expect(shown().marks.single.scale, greaterThan(100));
      await tester.tap(find.text('Togli la macchia'));
      await tester.pump();
      expect(shown().marks, isEmpty);
    });

    testWidgets('stopped, it stays so; with less movement it starts still', (tester) async {
      tall(tester);
      bool moving() => tester.widget<AvatarRunner>(find.byType(AvatarRunner)).moving;
      await tester.pumpWidget(_app(PetAvatarEditorPage(pet: _dog)));
      expect(moving(), isTrue);
      await tester.tap(find.byTooltip("Ferma l'animazione"));
      await tester.pump();
      expect(moving(), isFalse);
      await _restart();
      expect(_store.still, isTrue);

      await _store.setStill(false);
      await tester.pumpWidget(_app(PetAvatarEditorPage(key: UniqueKey(), pet: _dog), calm: true));
      expect(moving(), isFalse);
      await tester.tap(find.byTooltip("Avvia l'animazione"));
      await tester.pump();
      expect(moving(), isTrue);
    });

    testWidgets('no avatar for a fish nor for an animal in Ricordi', (tester) async {
      tall(tester);
      for (final pet in [
        _dog.copyWith(species: 'Pesce', breed: 'Guppy'),
        _dog.copyWith(isMemorial: true),
      ]) {
        await tester.pumpWidget(_app(PetDataPage(key: UniqueKey(), petId: pet.id, initialPet: pet)));
        expect(find.text('Crea avatar'), findsNothing);
      }
    });
  });
}
