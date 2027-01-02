import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_models.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_widgets.dart';
import 'package:vet_app_mobile/features/home/presentation/widgets/home_pets_yard.dart';
import 'package:vet_app_mobile/features/pets/data/pet_avatar_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';

final _dog = samplePets.firstWhere((pet) => pet.species == 'Cane');
final _pets = [for (var i = 0; i < 6; i++) _dog.copyWith(id: 'dog-$i', name: 'Dog $i')];
final _store = PetAvatarStore.instance;
final _avatar = PetAvatar(avatarModels[AvatarSpecies.dog]!.first);
final _today = DateTime(2026, 12, 31);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _store.debugReset();
  });

  Future<void> pump(
    WidgetTester tester,
    List<PetProfile> pets, {
    ValueChanged<PetProfile>? onOpen,
    double width = 390,
  }) {
    tester.view.physicalSize = Size(width, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Column(
        children: [
          HomePetsYard(
            pets: pets,
            today: _today,
            gap: const SizedBox(height: 24),
            onOpen: onOpen ?? (_) {},
          ),
        ],
      ),
    ));
  }

  testWidgets('nobody has an avatar: no yard and no gap', (tester) async {
    await pump(tester, _pets);
    expect(tester.getSize(find.byType(HomePetsYard)).height, 0);
    // It opens as soon as one is drawn, and closes when the photo is preferred.
    await _store.save('dog-0', _avatar);
    await tester.pump();
    expect(find.byKey(const ValueKey('home-yard')), findsOneWidget);
    await _store.save('dog-0', PetAvatar(_avatar.spec, shown: false));
    await tester.pump();
    expect(tester.getSize(find.byType(HomePetsYard)).height, 0);
  });

  testWidgets('only who has an avatar, never one in Ricordi, and a touch opens its page',
      (tester) async {
    for (final id in ['dog-0', 'dog-1', 'dog-2']) {
      await _store.save(id, _avatar);
    }
    PetProfile? opened;
    await pump(
      tester,
      [_pets[0], _pets[1].copyWith(isMemorial: true), _pets[2], _pets[3]],
      onOpen: (pet) => opened = pet,
    );
    expect(find.byType(AvatarRunner), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('home-yard-dog-2')));
    expect(opened?.id, 'dog-2');
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Dog 0')),
      matchesSemantics(label: 'Dog 0', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('from one to six, on narrow and wide screens', (tester) async {
    for (final pet in _pets) {
      await _store.save(pet.id, _avatar);
    }
    for (final width in [320.0, 390.0, 800.0]) {
      for (var count = 1; count <= _pets.length; count++) {
        await pump(tester, _pets.take(count).toList(), width: width);
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byType(AvatarRunner),
          findsNWidgets(count > HomePetsYard.atMost ? HomePetsYard.atMost : count),
        );
        expect(tester.takeException(), isNull, reason: '$count at $width');
      }
    }
  });

  test('too many take turns, and nobody is left out', () {
    final seen = <String>{};
    for (var day = 0; day < _pets.length; day++) {
      final present = HomePetsYard.presentOn(_today.add(Duration(days: day)), _pets);
      expect(present, hasLength(HomePetsYard.atMost));
      seen.addAll(present.map((pet) => pet.id));
    }
    expect(seen, {for (final pet in _pets) pet.id});
    expect(HomePetsYard.presentOn(_today, _pets.take(3).toList()), hasLength(3));
  });
}
