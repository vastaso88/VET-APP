import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/atoms/animal_figure.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/shared/widgets/pet_loader.dart';

Widget _harness(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

/// Pumps [time] in frame-sized steps.
Future<void> _pumpFor(WidgetTester tester, Duration time) async {
  for (var elapsed = 0; elapsed < time.inMilliseconds; elapsed += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// How much of the animal shows (it fades at the end of each swing).
double _shown(WidgetTester tester) => tester
    .widget<Opacity>(find.ancestor(of: find.byType(AnimalFigureIcon), matching: find.byType(Opacity)))
    .opacity;

/// The disc's present angle, in degrees.
double _angleDegrees(WidgetTester tester) {
  final transform = tester.widget<Transform>(find.descendant(
    of: find.byType(PetLoader),
    matching: find.byType(Transform),
  ));
  final m = transform.transform.storage;
  return math.atan2(m[1], m[0]) * 180 / math.pi;
}

AnimalFigure _currentAnimal(WidgetTester tester) =>
    tester.widget<AnimalFigureIcon>(find.byType(AnimalFigureIcon)).figure;

void main() {
  final shuffledOrder = PetLoader.orderOf;
  // The real order is random: the tests below keep the listed one.
  setUp(() => PetLoader.orderOf = (animals) => animals);
  tearDown(() => PetLoader.orderOf = shuffledOrder);

  test('the real order is a shuffle of the same animals', () {
    final orders = {
      for (var i = 0; i < 30; i++) shuffledOrder(PetLoader.animals),
    };
    for (final order in orders) {
      expect(order, unorderedEquals(PetLoader.animals));
    }
    expect({for (final order in orders) order.join()}.length, greaterThan(1));
  });

  testWidgets('the animal changes at the end of the first swing, after fading', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    final first = _currentAnimal(tester);
    expect(first, PetLoader.animals.first);
    expect(_shown(tester), 1, reason: 'upright and fully shown at the start');

    // From the middle to one side: half a swing. Frame-sized steps, so the
    // turn of direction is sampled.
    await _pumpFor(tester, PetLoader.swingDuration ~/ 2 - const Duration(milliseconds: 40));
    expect(_shown(tester), lessThan(1), reason: 'fading as the swing ends');
    expect(_currentAnimal(tester), first);

    await _pumpFor(tester, const Duration(milliseconds: 400));
    expect(_currentAnimal(tester), PetLoader.animals[1]);
    expect(_shown(tester), 1);
  });

  testWidgets('it rocks from side to side, never more than the swing angle', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    var widest = 0.0;
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      widest = math.max(widest, _angleDegrees(tester).abs());
    }
    expect(widest, greaterThan(PetLoader.swingDegrees - 0.5));
    expect(widest, lessThanOrEqualTo(PetLoader.swingDegrees + 0.01));
  });

  testWidgets('the label is shown under the animal when given', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(label: 'Carico le News...')));

    expect(find.text('Carico le News...'), findsOneWidget);
  });

  testWidgets('no label text when none is given', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('reduced motion: a smaller, slower swing, still showing the wait', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(), disableAnimations: true));

    expect(_currentAnimal(tester), PetLoader.animals.first);
    var widest = 0.0;
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      widest = math.max(widest, _angleDegrees(tester).abs());
    }
    expect(widest, greaterThan(PetLoader.calmSwingDegrees - 0.5));
    expect(widest, lessThanOrEqualTo(PetLoader.calmSwingDegrees + 0.01));
  });

  testWidgets('disposing stops the animation so nothing keeps ticking', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(_harness(const SizedBox()));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the small variant renders without a label: only the animal, no ring', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader.small(color: AppColors.onMedia)));

    expect(_currentAnimal(tester), PetLoader.animals.first);
    expect(tester.widget<AnimalFigureIcon>(find.byType(AnimalFigureIcon)).color, AppColors.onMedia);
    expect(find.byKey(const ValueKey('pet-loader-ring')), findsNothing);
    expect(find.byKey(const ValueKey('pet-loader-disc')), findsNothing);
  });

  testWidgets('on a light page: a solid accent disc with a paper animal', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));

    expect(_disc(tester).color, AppColors.primary);
    expect(_disc(tester).color!.a, 1, reason: 'solid, never the animal\'s colour faded');
    expect(tester.widget<AnimalFigureIcon>(find.byType(AnimalFigureIcon)).color, AppColors.surface);
  });

  testWidgets('on a dark ground: a disc of the colour asked for, a deep petrol animal',
      (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(color: AppColors.brandPaper)));

    expect(_disc(tester).color, AppColors.brandPaper);
    expect(tester.widget<AnimalFigureIcon>(find.byType(AnimalFigureIcon)).color, AppColors.brandDeep);
  });

  testWidgets('the ring around the disc: 7% of the side, outside the turning coin', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(size: 100)));

    final ring = find.byKey(const ValueKey('pet-loader-ring'));
    final side = tester.getSize(ring).width;
    expect((_ring(tester).border! as Border).top.width, closeTo(side * 0.07, 0.01));
    // The ring stays still: what turns is inside it.
    final turning = find.descendant(of: ring, matching: find.byType(Transform));
    expect(turning, findsOneWidget);
    expect(
      find.descendant(of: turning, matching: find.byKey(const ValueKey('pet-loader-disc'))),
      findsOneWidget,
    );
  });

  testWidgets('the ring blends into the next colour with the animal', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    Color ringColour() => (_ring(tester).border! as Border).top.color;
    expect(ringColour(), AppIdentityColors.palette.first);

    await _pumpFor(tester, PetLoader.swingDuration ~/ 2 + const Duration(milliseconds: 100));
    // Half way through the blend: neither colour yet.
    expect(ringColour(), isNot(AppIdentityColors.palette.first));
    expect(ringColour(), isNot(AppIdentityColors.palette[1]));

    await _pumpFor(tester, PetLoader.ringBlend);
    expect(ringColour(), AppIdentityColors.palette[1]);
    expect(_currentAnimal(tester), PetLoader.animals[1]);
  });

  test('in the dark theme the ring takes the colours as drawn there', () {
    AppColors.use(AppPalette.dark);
    addTearDown(() => AppColors.use(AppPalette.light));
    expect(PetLoader.ringColourAt(2), AppIdentityColors.shown(AppIdentityColors.blue));
    expect(PetLoader.ringColourAt(2), isNot(AppIdentityColors.blue));
    expect(PetLoader.coloursOf(null).disc, AppPalette.dark.primary);
    expect(PetLoader.coloursOf(null).animal, AppPalette.dark.surface);
  });
}

BoxDecoration _disc(WidgetTester tester) =>
    tester.widget<Container>(find.byKey(const ValueKey('pet-loader-disc'))).decoration!
        as BoxDecoration;

BoxDecoration _ring(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(const ValueKey('pet-loader-ring'))).decoration
        as BoxDecoration;
