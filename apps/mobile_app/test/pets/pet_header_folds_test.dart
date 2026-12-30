import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/features/medical_records/presentation/pet_medical_records_tab.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_detail_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_collapsing_header.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_tab_bar.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';

import '../support/large_text.dart';

/// Owner, 25 Dec 2026: «molto rimane fisso e lascia poco spazio allo scorrimento».
void main() {
  setUpAll(loadRealFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PetDemoStore.instance.reset();
  });

  final dog = samplePets.firstWhere((pet) => pet.species == 'Cane');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Size size, {PetProfile? pet, int tab = 2}) async {
    setPhone(tester, size);
    await tester.pumpWidget(phoneApp(PetDetailPage(pet: pet ?? dog, initialTab: tab)));
    await settle(tester);
  }

  // The ring of the header, not the one of a tab with nothing in it.
  Rect animal(WidgetTester tester) => tester.getRect(find
      .descendant(of: find.byType(PetCollapsingHeader), matching: find.byType(PetRingAvatar)));
  double tabsTop(WidgetTester tester) => tester.getTopLeft(find.byType(PetTabBar)).dy;
  double bar(WidgetTester tester) =>
      PetCollapsingHeader.barHeight(tester.element(find.byType(PetCollapsingHeader)));

  testWidgets('going down the header folds into the bar; going back up it opens again',
      (tester) async {
    await open(tester, const Size(411, 890));
    final atStart = animal(tester);
    final tabsAtStart = tabsTop(tester);
    expect(atStart.width, greaterThan(100));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await settle(tester);
    expect(animal(tester).width, closeTo(40, 1));
    expect(animal(tester).center.dy, closeTo(bar(tester) - 14 - 24, 1));
    expect(tabsTop(tester), closeTo(bar(tester), 0.5));
    expect(find.text(dog.name), findsOneWidget);
    // The name stands after the animal, before the commands.
    expect(tester.getRect(find.text(dog.name)).left, greaterThan(animal(tester).right));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await settle(tester);
    expect(animal(tester), atStart);
    expect(tabsTop(tester), tabsAtStart);
    expect(find.textContaining('Dati animale'), findsNothing);
  });

  testWidgets('halfway the name is never under the animal', (tester) async {
    await open(tester, const Size(411, 890));
    final finger = await tester.startGesture(const Offset(200, 700));
    await finger.moveBy(const Offset(0, -20));
    for (var i = 0; i < 14; i++) {
      await finger.moveBy(const Offset(0, -10));
      await tester.pump();
      final name = find.text(dog.name);
      final opacity = tester
          .widget<Opacity>(find.ancestor(of: name, matching: find.byType(Opacity)).first)
          .opacity;
      if (opacity > 0.1) {
        expect(tester.getRect(name).deflate(2).overlaps(animal(tester)), isFalse, reason: 'step $i');
      }
    }
    await finger.up();
    await settle(tester);
  });

  testWidgets('no tab loads its things again while the page scrolls', (tester) async {
    for (var tab = 0; tab < 5; tab++) {
      await open(tester, const Size(411, 890), tab: tab);
      expect(find.byType(PetLoader), findsNothing, reason: 'tab $tab, loaded');
      final finger = await tester.startGesture(const Offset(200, 700));
      await finger.moveBy(const Offset(0, -20));
      for (var i = 0; i < 12; i++) {
        await finger.moveBy(Offset(0, i < 8 ? -15 : 15));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(PetLoader), findsNothing, reason: 'tab $tab, step $i');
      }
      await finger.up();
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('another tab keeps the header folded and starts from its top', (tester) async {
    await open(tester, const Size(411, 890));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await settle(tester);

    // Reminders: nothing in it, shorter than the page.
    await tester.tap(find.byType(Tab).first);
    await settle(tester);
    expect(find.byType(PetMedicalRecordsTab), findsNothing);
    expect(tabsTop(tester), closeTo(bar(tester), 0.5));
    expect(animal(tester).width, closeTo(40, 1));
    final button = tester.getRect(find.byType(FilledButton).first);
    expect(button.top, greaterThan(tester.getRect(find.byType(PetTabBar)).bottom));

    // And from an empty tab too it opens again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
    await settle(tester);
    expect(animal(tester).width, greaterThan(100));
  });

  testWidgets('a swipe to the side opens the next tab', (tester) async {
    await open(tester, const Size(411, 890), tab: 1);
    await tester.fling(find.byType(CustomScrollView), const Offset(-300, 0), 1200);
    await settle(tester);
    expect(find.byType(PetMedicalRecordsTab), findsOneWidget);
    await tester.fling(find.byType(CustomScrollView), const Offset(300, 0), 1200);
    await settle(tester);
    expect(find.byType(PetMedicalRecordsTab), findsNothing);
  });

  testWidgets('on a small phone, or a low one, the words fold and the page is for the cards',
      (tester) async {
    for (final size in const [Size(320, 568), Size(360, 640), Size(740, 360)]) {
      await open(tester, size);
      expect(animal(tester).width, closeTo(40, 1), reason: '$size');
      await tester.drag(find.byType(CustomScrollView), Offset(0, -size.height));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(dog.name), findsOneWidget);
      final fixed = tester.getRect(find.byType(PetTabBar)).bottom;
      expect(fixed, lessThan(size.height / 3), reason: '$size');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
