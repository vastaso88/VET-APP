import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_figure.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_motion.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_scene.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';

final _number = RegExp(r'-?\d*\.?\d+(?:e[-+]?\d+)?');

/// Every shape drawn, in order: its transform, its opacity and the sum of its numbers.
List<List<double>> _shapes(AvatarNode root) {
  final out = <List<double>>[];
  void visit(AvatarNode node, AvatarMatrix parent, double inherited) {
    final opacity = inherited * node.opacity;
    if (!node.visible || opacity <= 0) return;
    final at = parent.then(node.at);
    if (node.shape case final shape?) {
      final oval = shape.oval;
      final sum = oval == null
          ? _number.allMatches(shape.d!).fold(0.0, (sum, m) => sum + double.parse(m[0]!))
          : oval.center.dx + oval.center.dy + (oval.width + oval.height) / 2;
      out.add([at.a, at.b, at.c, at.d, at.e, at.f, opacity, sum]);
    }
    for (final child in node.children) {
      visit(child, at, opacity);
    }
  }

  visit(root, AvatarMatrix.identity, 1);
  return out;
}

void _expectSame(AvatarNode root, List<dynamic> reference, String reason) {
  final shapes = _shapes(root);
  expect(shapes.length, reference.length, reason: reason);
  for (final (i, shape) in shapes.indexed) {
    for (final (j, value) in shape.indexed) {
      final expected = ((reference[i] as List)[j] as num).toDouble();
      expect(value, closeTo(expected, j == 7 ? .3 : .03), reason: '$reason, shape $i, value $j');
    }
  }
}

/// avatar_reference.json was read from the drawings of the laboratory in a browser
/// (apps/avatar_lab at 64e26ee9 on `feature/pet-avatars`): the app draws the same.
void main() {
  final animals = (jsonDecode(
    File('test/design_system/avatar/avatar_reference.json').readAsStringSync(),
  ) as List)
      .cast<Map<String, dynamic>>();

  for (final animal in animals) {
    final spec = AvatarSpec.fromJson(animal['pet']);
    test('${spec.species.name}: the portrait and every action as in the laboratory', () {
      _expectSame(avatarPortrait(spec, 112).root, animal['portrait'] as List, 'portrait');
      // One figure for all: no pose leaves anything behind for the next.
      final figure = AvatarFigure(spec);
      for (final pose in (animal['poses'] as List).cast<Map<String, dynamic>>()) {
        final action = AvatarAction.values.byName(pose['action'] as String);
        figure.pose(avatarPoseAt(spec.species, action, (pose['t'] as num).toDouble()));
        _expectSame(figure.drawing.root, pose['items'] as List, action.name);
      }
    });
  }
}
