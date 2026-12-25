// Draws the island for the parts of the phone where Flutter does not draw: the
// home-screen widgets and the opened notifications. Run by hand after a scene is
// added or changed, from apps/mobile_app:
//
//   flutter test tool/android_island/make_pictures_test.dart
//
// then add the new scene to `pictureScenes` (lib/features/phone_surfaces/domain/
// island_pictures.dart) and commit the files. Every scene of the enum is drawn;
// nothing here names one.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/island/island_landscape.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/species_figure.dart';
import 'package:vet_app_mobile/features/phone_surfaces/domain/island_pictures.dart';

const _res = 'android/app/src/main/res';

/// A stored species for each figure.
const _species = {
  AnimalFigure.dog: ('Cane', null),
  AnimalFigure.cat: ('Gatto', null),
  AnimalFigure.rabbit: ('Piccoli mammiferi', 'Coniglio'),
  AnimalFigure.smallMammal: ('Piccoli mammiferi', null),
  AnimalFigure.bird: ('Uccello', null),
  AnimalFigure.reptile: ('Rettili e anfibi', null),
  AnimalFigure.fish: ('Pesce', null),
  AnimalFigure.turtle: ('Rettili e anfibi', 'Testuggine di terra'),
  AnimalFigure.frog: ('Rettili e anfibi', 'Rana'),
  AnimalFigure.horse: ('Altro', 'Cavallo'),
  AnimalFigure.snail: ('Altro', 'Lumaca'),
  AnimalFigure.guineaPig: ('Piccoli mammiferi', 'Cavia'),
  AnimalFigure.ferret: ('Piccoli mammiferi', 'Furetto'),
  AnimalFigure.hen: ('Altro', 'Gallina ornamentale'),
  AnimalFigure.snake: ('Rettili e anfibi', 'Pitone reale'),
  AnimalFigure.pig: ('Altro', 'Maiale nano'),
  AnimalFigure.goat: ('Altro', 'Capra nana'),
  AnimalFigure.sheep: ('Altro', 'Pecora'),
  AnimalFigure.parrot: ('Uccello', 'Pappagallo cenerino'),
  AnimalFigure.waterfowl: ('Altro', 'Oca domestica'),
  AnimalFigure.mouse: ('Piccoli mammiferi', 'Topo domestico'),
  AnimalFigure.gerbil: ('Piccoli mammiferi', 'Gerbillo'),
  AnimalFigure.hedgehog: ('Piccoli mammiferi', 'Riccio africano'),
  AnimalFigure.chinchilla: ('Piccoli mammiferi', 'Chinchilla'),
  AnimalFigure.degu: ('Piccoli mammiferi', 'Degu'),
  AnimalFigure.squirrel: ('Piccoli mammiferi', 'Scoiattolo striato siberiano'),
  AnimalFigure.salamander: ('Rettili e anfibi', 'Tritone'),
  AnimalFigure.axolotl: ('Rettili e anfibi', 'Axolotl'),
  AnimalFigure.tarantula: ('Altro', 'Tarantola'),
  AnimalFigure.hermitCrab: ('Altro', 'Granchio eremita'),
  AnimalFigure.porcupine: ('Piccoli mammiferi', 'Istrice africano'),
  AnimalFigure.sugarGlider: ('Piccoli mammiferi', 'Petauro dello zucchero'),
  AnimalFigure.alpaca: ('Altro', 'Alpaca'),
  AnimalFigure.scorpion: ('Altro', 'Scorpione imperatore'),
  AnimalFigure.mantis: ('Altro', 'Mantide religiosa'),
  AnimalFigure.paw: ('', null),
};

void main() {
  testWidgets('pictures of the island for Android', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => AppColors.use(AppPalette.light));

    Future<void> draw(String name, Size size, double scale, Widget child,
        {required bool dark}) async {
      tester.view.physicalSize = size;
      final key = GlobalKey();
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: scale);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_res/drawable-${dark ? 'night-' : ''}nodpi/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    for (final dark in [false, true]) {
      final colors = StringBuffer();
      for (final value in IslandScene.values) {
        final name = resourceName(value);
        final scene = ScenePalette.of(value, dark: dark);
        AppColors.use(dark ? AppPalette.dark : AppPalette.light, scene: scene);

        IslandLandscape landscape(Size size, double horizon, double shores,
                {(double, double)? sun,
                double sunRadius = 0,
                bool left = true,
                IslandLayers layers = IslandLayers.all}) =>
            IslandLandscape(
              height: size.height,
              horizon: horizon,
              shoreScale: shores,
              // Given in the width of the drawing, as the landscape wants it.
              sun: sun == null ? null : Offset(sun.$1 * islandDesignWidth / size.width, sun.$2),
              sunRadius: sunRadius,
              leftShore: left,
              scene: scene,
              layers: layers,
            );

        // Head of the «Passeggiate» list: laid from its right end, so that it
        // is cut on the left where the widget is narrower.
        const head = Size(640, 66);
        await draw('isola_head_$name', head, 2,
            landscape(head, 53, .5, sun: (head.width - 122, 32), sunRadius: 12, left: false),
            dark: dark);
        // Its 4x1 strip: water with nothing on it, the «+1» goes there.
        const side = Size(52, 88);
        await draw(
            'isola_side_$name',
            side,
            4,
            Stack(children: [
              landscape(side, 50, .44, sun: (34, 26), sunRadius: 9),
              Positioned(
                  left: 0, right: 0, top: 51, bottom: 0, child: ColoredBox(color: scene[SceneInk.water])),
            ]),
            dark: dark);
        // «Oggi»: the way of the sun goes between the two.
        const today = Size(172, 92);
        await draw('isola_today_back_$name', today, 3,
            landscape(today, 76, .4, layers: IslandLayers.behind), dark: dark);
        await draw('isola_today_front_$name', today, 3,
            landscape(today, 76, .36, layers: IslandLayers.front), dark: dark);
        // The opened notification.
        const strip = Size(326, 132);
        await draw('isola_strip_$name', strip, 3,
            landscape(strip, 96, .7, sun: (150, 52), sunRadius: 20), dark: dark);

        String hex(Color color) =>
            '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
        for (final (what, color) in [
          ('accent', scene.accent),
          ('quiet', scene.quiet),
          ('on_sky', scene.onSky),
          ('sun', scene[SceneInk.sun]),
          ('halo', scene[SceneInk.halo]),
          // Only the moon has craters: by day the name must exist, its colour is never used.
          ('crater', scene[scene.night ? SceneInk.crater : SceneInk.halo]),
        ]) {
          colors.writeln('    <color name="isola_${what}_$name">${hex(color)}</color>');
        }
        colors.writeln('    <bool name="isola_night_$name">${scene.night}</bool>');
        if (dark) continue;
        for (final what in ['accent', 'quiet']) {
          File('$_res/drawable/isola_button_${what}_$name.xml').writeAsStringSync(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<!-- Made by tool/android_island/make_pictures_test.dart. -->\n'
            '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">\n'
            '    <size android:width="44dp" android:height="44dp" />\n'
            '    <solid android:color="@color/isola_${what}_$name" />\n'
            '</shape>\n',
          );
        }
      }
      File('$_res/values${dark ? '-night' : ''}/isola_scenes.xml').writeAsStringSync(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Made by tool/android_island/make_pictures_test.dart: the colours of each scene. -->\n'
        '<resources>\n$colors</resources>\n',
      );

      // The seasons do not touch the figures: neutral scene.
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      for (final MapEntry(key: figure, value: (species, breed)) in _species.entries) {
        expect(SpeciesFigure.figureFor(species, breed), figure);
        await draw(facePictureOf(figure), const Size.square(48), 4,
            SpeciesFigure(species: species, breed: breed, size: 48), dark: dark);
      }
    }
  });
}
