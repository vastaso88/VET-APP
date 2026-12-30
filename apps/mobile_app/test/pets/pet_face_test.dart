import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_portrait.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_species_breeds.dart';
import 'package:vet_app_mobile/features/pets/presentation/pages/pet_gallery_page.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_avatar.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/species_figure.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

/// One face for an animal, on every page (cards G1-D01 and G1-H02).

final _pet = samplePets.first;

Uint8List _jpeg(int width, int height) =>
    Uint8List.fromList(img.encodeJpg(img.Image(width: width, height: height)));

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

void main() {
  group('the photo chosen as face', () {
    test('a photo chosen in the gallery becomes the face (it used to erase it)', () {
      final pet = _pet.copyWith(photoPath: 'owner/pet/old.jpg', photoBytes: Uint8List(1));
      final chosen = pet.copyWith(photoPath: 'owner/pet/new.jpg', clearPhoto: true);
      expect(chosen.photoPath, 'owner/pet/new.jpg');
      expect(chosen.photoBytes, isNull);
      final removed = chosen.copyWith(clearPhoto: true);
      expect(removed.photoPath, isNull);
    });

    test('the store shows it on every page at once', () async {
      final store = PetDemoStore.instance..reset();
      addTearDown(store.reset);
      await store.upsert(_pet.copyWith(photoBytes: Uint8List(1)));
      final before = PetDemoStore.changes.value;
      store.setPhotoLocal(_pet.id, 'owner/pet/new.jpg');
      expect(store.byId(_pet.id)!.photoPath, 'owner/pet/new.jpg');
      expect(store.byId(_pet.id)!.photoBytes, isNull);
      expect(PetDemoStore.changes.value, greaterThan(before));
    });
  });

  group('the avatar', () {
    Future<void> pump(WidgetTester tester, PetProfile pet, {double size = 48}) =>
        tester.pumpWidget(_app(Center(child: PetRingAvatar(pet: pet, size: size))));

    BoxDecoration ringOf(WidgetTester tester) => tester
        .widget<Container>(
          find.descendant(of: find.byType(PetRingAvatar), matching: find.byType(Container)).first,
        )
        .decoration! as BoxDecoration;

    testWidgets('without a photo: the figure of the species in a ring of its colour',
        (tester) async {
      await pump(tester, _pet);
      expect(ringOf(tester).border, Border.all(color: _pet.identityColor, width: 3));
      expect(
        tester.widget<AnimalPortraitDisc>(find.byType(AnimalPortraitDisc)).figure,
        AnimalFigure.dog,
      );
      expect(find.byType(Text), findsNothing, reason: 'no initial, let alone two');
    });

    testWidgets('every animal has its portrait in colour, the paw too', (tester) async {
      for (final (species, breed, figure) in [
        ('Piccoli mammiferi', 'Coniglio nano', AnimalFigure.rabbit),
        ('Altro', 'Cavallo', AnimalFigure.horse),
        ('Altro', '', AnimalFigure.paw),
      ]) {
        await tester.pumpWidget(
            MaterialApp(home: SpeciesFigure(species: species, breed: breed, size: 60)));
        expect(
          tester.widget<AnimalPortraitDisc>(find.byType(AnimalPortraitDisc)).figure,
          figure,
        );
        expect(find.byType(AnimalFigureIcon), findsNothing);
      }
    });

    testWidgets('with a photo: the photo, decoded at the size shown', (tester) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      for (final (width, height) in [(1600, 1200), (1200, 1600)]) {
        await tester.pumpWidget(const SizedBox());
        final bytes = _jpeg(width, height);
        await pump(tester, _pet.copyWith(photoBytes: bytes));
        final image = tester.widget<Image>(find.byType(Image));
        expect(image.fit, BoxFit.cover);
        await tester.runAsync(
          () => precacheImage(image.image, tester.element(find.byType(Image))),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(SpeciesFigure), findsNothing);

        final side = tester.getSize(find.byType(Image)).width;
        final decoded = tester.renderObject<RenderBox>(find.byType(RawImage));
        expect(decoded.size, Size.square(side), reason: 'it fills the ring');
        final pixels = tester.widget<RawImage>(find.byType(RawImage)).image!;
        // Not its own 1600 px, and not stretched; sharp on its short side too.
        expect(pixels.width / pixels.height, closeTo(width / height, 0.02));
        expect(pixels.width, lessThan(400));
        expect(pixels.height, lessThan(400));
        expect(
          pixels.width < pixels.height ? pixels.width : pixels.height,
          greaterThanOrEqualTo((side * 2).floor()),
        );
      }
    });

    testWidgets('bytes that are no picture: the figure', (tester) async {
      await pump(tester, _pet.copyWith(photoBytes: Uint8List.fromList([1, 2, 3])));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
      tester.takeException();
      expect(find.byType(SpeciesFigure), findsOneWidget);
    });

    testWidgets('a saved photo that is not there yet: the figure meanwhile', (tester) async {
      await pump(tester, _pet.copyWith(photoPath: 'owner/pet/face.jpg'));
      expect(find.byType(StoredPetPhoto), findsOneWidget);
      expect(find.byType(SpeciesFigure), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('the figures', () {
    test('every species the app offers has its own drawing, never that of another animal', () {
      // The first name that starts the offered one, in this order; the paw = no drawing yet.
      final expected = {
        'Piccoli mammiferi': {
          'Coniglio': AnimalFigure.rabbit,
          'Criceto': AnimalFigure.smallMammal,
          'Cavia': AnimalFigure.guineaPig,
          'Furetto': AnimalFigure.ferret,
          for (final name in ['Ratto', 'Topo']) name: AnimalFigure.mouse,
          'Gerbillo': AnimalFigure.gerbil,
          'Riccio': AnimalFigure.hedgehog,
          'Istrice': AnimalFigure.porcupine,
          'Chinchilla': AnimalFigure.chinchilla,
          'Degu': AnimalFigure.degu,
          'Scoiattolo': AnimalFigure.squirrel,
          'Petauro': AnimalFigure.sugarGlider,
          for (final name in [
            'Altro', 'Altra', 'Cane della prateria', 'Opossum', //
          ])
            name: AnimalFigure.paw,
        },
        'Uccello': {
          for (final name in [
            'Agapornis', 'Amazzone', 'Ara', 'Cacatua', 'Calopsite', 'Cocorita', 'Conuro', //
            'Eclectus', 'Inseparabile', 'Lorichetto', 'Pappagallo', 'Parrocchetto', //
          ])
            name: AnimalFigure.parrot,
          for (final name in [
            'Altro', 'Altra', 'Bengalino', 'Canarino', 'Cardellino', 'Diamante', 'Fringuello', //
            'Lucherino', 'Merlo', 'Passero', 'Piccione', 'Quaglia', 'Tortora', 'Usignolo', //
          ])
            name: AnimalFigure.bird,
        },
        'Rettili e anfibi': {
          for (final name in ['Testuggine', 'Tartaruga']) name: AnimalFigure.turtle,
          for (final name in [
            'Anolis', 'Camaleonte', 'Drago barbuto', 'Gecko', 'Iguana', 'Scinco', 'Uromastyx', //
            'Varano', //
          ])
            name: AnimalFigure.reptile,
          for (final name in ['Boa', 'Pitone', 'Serpente']) name: AnimalFigure.snake,
          'Rana': AnimalFigure.frog,
          for (final name in ['Salamandra', 'Tritone']) name: AnimalFigure.salamander,
          'Axolotl': AnimalFigure.axolotl,
          for (final name in ['Altro', 'Altra']) name: AnimalFigure.paw,
        },
        'Pesce': {
          '': AnimalFigure.fish,
        },
        'Altro': {
          for (final name in ['Asino', 'Cavallo', 'Pony']) name: AnimalFigure.horse,
          for (final name in ['Alpaca', 'Lama']) name: AnimalFigure.alpaca,
          'Capra': AnimalFigure.goat,
          'Pecora': AnimalFigure.sheep,
          'Maiale': AnimalFigure.pig,
          'Gallina': AnimalFigure.hen,
          for (final name in ['Anatra', 'Oca']) name: AnimalFigure.waterfowl,
          'Lumaca': AnimalFigure.snail,
          'Tarantola': AnimalFigure.tarantula,
          'Scorpione': AnimalFigure.scorpion,
          'Granchio': AnimalFigure.hermitCrab,
          'Mantide': AnimalFigure.mantis,
          for (final name in ['Altro', 'Altra', 'Insetto']) name: AnimalFigure.paw,
        },
      };
      expect(expected.keys, unorderedEquals(speciesPinnedBreeds.keys.map(
          (key) => '${key[0].toUpperCase()}${key.substring(1)}')));
      for (final MapEntry(key: species, value: figures) in expected.entries) {
        final offered = otherSpeciesBreedOptions(species)!;
        for (final breed in offered) {
          final known = figures.keys.where(breed.startsWith);
          expect(known, isNotEmpty, reason: '$species, $breed: say here which drawing it has');
          expect(SpeciesFigure.figureFor(species, breed), figures[known.first],
              reason: '$species, $breed');
        }
        for (final name in figures.keys) {
          expect(offered.any((breed) => breed.startsWith(name)), isTrue, reason: '$name: not offered');
        }
      }
      expect(SpeciesFigure.figureFor('Cane', 'Barboncino'), AnimalFigure.dog);
      expect(SpeciesFigure.figureFor('Gatto', 'Europeo'), AnimalFigure.cat);
    });

    test('a category alone has the drawing that stands for it', () {
      AnimalFigure of(String species) => SpeciesFigure.figureFor(species);
      expect(of('Piccoli mammiferi'), AnimalFigure.smallMammal);
      expect(of('Rettili e anfibi'), AnimalFigure.reptile);
      expect(of('Uccello'), AnimalFigure.bird);
      expect(of('Altro'), AnimalFigure.paw);
      expect(of('Generale'), AnimalFigure.paw);
    });

    test('an animal saved without saying which has the paw, not the face of its category', () {
      for (final species in ['Piccoli mammiferi', 'Rettili e anfibi', 'Altro']) {
        for (final breed in ['', ' ', 'Altro']) {
          expect(SpeciesFigure.figureFor(species, breed), AnimalFigure.paw, reason: '$species «$breed»');
        }
      }
    });

    testWidgets('every drawing fits its box and is not empty', (tester) async {
      for (final figure in AnimalFigure.values) {
        await tester.pumpWidget(
          Center(
            child: RepaintBoundary(
              child: AnimalFigureIcon(figure, size: 32, color: const Color(0xFF000000)),
            ),
          ),
        );
        await expectLater(
          find.byType(CustomPaint),
          paints..path(color: const Color(0xFF000000)),
          reason: figure.name,
        );
      }
    });

    testWidgets('every portrait is drawn, light and dark', (tester) async {
      addTearDown(() => AppColors.use(AppPalette.light));
      for (final palette in [AppPalette.light, AppPalette.dark]) {
        AppColors.use(palette);
        for (final figure in AnimalFigure.values) {
          await tester.pumpWidget(Center(child: AnimalPortraitDisc(figure, size: 48)));
          expect(tester.takeException(), isNull, reason: figure.name);
          expect(find.byType(CustomPaint), paints..path(), reason: figure.name);
        }
      }
    });

    testWidgets('inside a pill: only the figure, in the colour of the text', (tester) async {
      await tester.pumpWidget(const Center(
        child: SpeciesFigure.glyph(species: 'Gatto', size: 20, color: Color(0xFF123456)),
      ));
      final icon = tester.widget<AnimalFigureIcon>(find.byType(AnimalFigureIcon));
      expect(icon.color, const Color(0xFF123456));
      expect(tester.getSize(find.byType(AnimalFigureIcon)), const Size.square(20));
    });

    test('no page shows an animal emoji of its own', () {
      // The strip is not on any page; the texts of the app are the translators'.
      const allowed = ['lib/app/splash/', 'lib/l10n/'];
      final animals = RegExp('[\u{1F400}-\u{1F43F}\u{1F980}-\u{1F9AE}]', unicode: true);
      final offenders = [
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart'))
            if (entity.path.replaceAll(r'\', '/') case final path
                when !allowed.any(path.startsWith) && animals.hasMatch(entity.readAsStringSync()))
              path,
      ];
      expect(offenders, isEmpty, reason: 'use SpeciesFigure');
    });
  });

  group('the gallery of one animal', () {
    testWidgets('empty: its face, one command to add the first photo', (tester) async {
      await tester.pumpWidget(_app(PetGalleryPage(pet: _pet)));
      await tester.pumpAndSettle();
      expect(find.byType(PetRingAvatar), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Aggiungi'));
      await tester.pumpAndSettle();
      expect(find.text('Scatta foto'), findsOneWidget);
    });

    testWidgets('in Ricordi: nothing is asked', (tester) async {
      await tester.pumpWidget(_app(PetGalleryPage(pet: _pet.copyWith(isMemorial: true))));
      await tester.pumpAndSettle();
      expect(find.text('Non ci sono ancora foto.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });
}
