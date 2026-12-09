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

  testWidgets('the animal changes after one full turn', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    final first = _currentAnimal(tester);
    expect(first, PetLoader.animals.first);

    // One full turn in frame-sized steps — the turn is counted when the
    // value wraps, which needs a frame sampled on each side of the wrap.
    // The swap happens at the edge-on quarter, so one turn is enough.
    for (var elapsed = 0;
        elapsed < PetLoader.turnDuration.inMilliseconds + 50;
        elapsed += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(_currentAnimal(tester), isNot(first));
    expect(_currentAnimal(tester), PetLoader.animals[1]);
  });

  testWidgets('the label is shown under the animal when given', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(label: 'Carico le News...')));

    expect(find.text('Carico le News...'), findsOneWidget);
  });

  testWidgets('no label text when none is given', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('reduced motion shows the static first animal and runs no animation', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(), disableAnimations: true));

    expect(_currentAnimal(tester), PetLoader.animals.first);
    await tester.pump(PetLoader.turnDuration * 2);
    expect(_currentAnimal(tester), PetLoader.animals.first);
    expect(tester.hasRunningAnimations, isFalse);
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

  testWidgets('the ring changes colour with the animal, after one full turn', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader()));
    Color ringColour() => (_ring(tester).border! as Border).top.color;
    expect(ringColour(), AppIdentityColors.palette.first);

    for (var elapsed = 0;
        elapsed < PetLoader.turnDuration.inMilliseconds + 50;
        elapsed += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(ringColour(), AppIdentityColors.palette[1]);
    expect(_currentAnimal(tester), PetLoader.animals[1]);
  });

  testWidgets('reduced motion: the first ring colour, still', (tester) async {
    await tester.pumpWidget(_harness(const PetLoader(), disableAnimations: true));

    expect((_ring(tester).border! as Border).top.color, AppIdentityColors.palette.first);
    await tester.pump(PetLoader.turnDuration * 2);
    expect((_ring(tester).border! as Border).top.color, AppIdentityColors.palette.first);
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
