import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/atoms/island_icon.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/design_system/tokens/icon_inks.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  testWidgets('every drawn icon is painted, and is silent for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      home: Wrap(children: [
        for (final icon in IslandIcon.values) IslandIconDisc(icon, size: 56),
      ]),
    ));
    expect(tester.takeException(), isNull);
    expect(find.byType(IslandIconPicture), findsNWidgets(IslandIcon.values.length));
    expect(find.semantics.byPredicate((node) => node.label.isNotEmpty), findsNothing);
    semantics.dispose();
  });

  test('the petrol that carries the shape is seen on every disc (3 to 1)', () {
    for (final disc in [IconInk.paper.color, AppPalette.light.secondarySoft, ...AppBandColors.animals]) {
      expect(_contrast(IconInk.petrol.color, disc), greaterThanOrEqualTo(3), reason: '$disc');
    }
  });
}
