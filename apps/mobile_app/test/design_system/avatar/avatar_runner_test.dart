import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_models.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_motion.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_widgets.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';

void main() {
  final dog = avatarModels[AvatarSpecies.dog]!.first;

  Widget box({bool moving = true, AvatarSpec? spec}) =>
      SizedBox(height: 200, child: AvatarRunner(spec ?? dog, moving: moving));

  bool ticking(WidgetTester tester) => tester.binding.transientCallbackCount > 0;

  testWidgets('it goes on by itself for minutes, and changes coat meanwhile', (tester) async {
    await tester.pumpWidget(MaterialApp(home: box()));
    for (var i = 0; i < 1500; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pumpWidget(MaterialApp(home: box(spec: dog.withBase('#c56e37'))));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(
      MaterialApp(home: box(spec: avatarModels[AvatarSpecies.rabbit]!.first)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(ticking(tester), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no clock runs when it must stay still', (tester) async {
    await tester.pumpWidget(MaterialApp(home: box(moving: false)));
    await tester.pumpAndSettle();
    expect(ticking(tester), isFalse);
    await tester.pumpWidget(MaterialApp(home: box()));
    await tester.pump();
    expect(ticking(tester), isTrue);
    await tester.pumpWidget(MaterialApp(home: box(moving: false)));
    await tester.pump();
    expect(ticking(tester), isFalse);
  });

  testWidgets('no clock runs once it is scrolled out of sight', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SingleChildScrollView(child: Column(children: [box(), const SizedBox(height: 3000)])),
    ));
    await tester.pump();
    expect(ticking(tester), isTrue);
    final page = tester.state<ScrollableState>(find.byType(Scrollable)).position;
    page.jumpTo(1000);
    await tester.pump();
    expect(ticking(tester), isFalse);
    page.jumpTo(0);
    await tester.pump();
    expect(ticking(tester), isTrue);
  });

  testWidgets('no clock runs under another page', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: box())));
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    expect(ticking(tester), isFalse);
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(ticking(tester), isTrue);
  });

  testWidgets('no clock runs in a tab behind another one', (tester) async {
    Widget tabs(int index) => MaterialApp(
          home: IndexedStack(index: index, children: [box(), const SizedBox()]),
        );
    await tester.pumpWidget(tabs(1));
    await tester.pump();
    expect(ticking(tester), isFalse);
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(ticking(tester), isTrue);
    await tester.pumpWidget(tabs(1));
    await tester.pump();
    expect(ticking(tester), isFalse);
  });

  test('in a page it goes nowhere and no ball comes, and it never runs out of ideas', () {
    for (final among in [AvatarDirector.inPlace, AvatarDirector.cheerful]) {
      final director = AvatarDirector(math.Random(2), among);
      final done = {
        for (var i = 0; i < 300; i++)
          director.next(AvatarSpecies.dog, AvatarTemperament.lively).action,
      };
      expect(done, among);
    }
  });

  testWidgets('standing, with a border, whatever the animal', (tester) async {
    for (final model in [for (final models in avatarModels.values) ...models]) {
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 108,
            child: AvatarRunner(
              model,
              moving: true,
              standing: true,
              border: AppColors.brandPaper,
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
  });
}
