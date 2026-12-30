import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_figure.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_models.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_motion.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_spec.dart';
import 'package:vet_app_mobile/design_system/avatar/avatar_widgets.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';
import 'package:vet_app_mobile/design_system/tokens/avatar_inks.dart';

Map<String, dynamic> _copy(AvatarSpec spec) =>
    jsonDecode(jsonEncode(spec.toJson())) as Map<String, dynamic>;

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  final cat = avatarModels[AvatarSpecies.cat]![1];

  test('a recipe comes back the same, whatever it is', () {
    final random = math.Random(3);
    for (final species in AvatarSpecies.values) {
      for (final spec in [
        AvatarSpec.plain(species),
        ...avatarModels[species]!,
        for (var i = 0; i < 50; i++) randomAvatar(species, random),
      ]) {
        expect(AvatarSpec.fromJson(_copy(spec)), spec);
      }
    }
  });

  test('the first version of the laboratory is read as the same animal', () {
    final old = _copy(cat)
      ..['schemaVersion'] = 1
      ..remove('proportions');
    (old['coat'] as Map).remove('accent');
    expect(AvatarSpec.fromJson(old), cat);
  });

  group('what is not a recipe is refused whole', () {
    final broken = <String, void Function(Map<String, dynamic> json)>{
      'a later version': (json) => json['schemaVersion'] = 4,
      'another catalogue': (json) => json['catalogVersion'] = 'cat.2',
      'an unknown animal': (json) => json['species'] = 'fish',
      'a head of another species': (json) => json['head'] = 'tapered',
      'a field too many': (json) => json['message'] = 'x',
      'a field missing': (json) => json.remove('tail'),
      'a colour that is not one': (json) => (json['coat'] as Map)['base'] = 'url(#x)',
      'a size out of range': (json) => (json['proportions'] as Map)['head'] = 111,
      'a patch too far': (json) => ((json['coat'] as Map)['marks'] as List).first['x'] = 11,
      'the same patch twice': (json) {
        final marks = (json['coat'] as Map)['marks'] as List;
        marks.add({...marks.first as Map, 'x': 3});
      },
      'a ruff on a short coat': (json) {
        json['fur'] = 'short';
        (json['coat'] as Map)['bib'] = 'ruff';
      },
    };
    broken.forEach((name, damage) {
      test(name, () {
        final json = _copy(cat);
        damage(json);
        expect(() => AvatarSpec.fromJson(json), throwsFormatException);
      });
    });
    test('not even an object', () {
      expect(() => AvatarSpec.fromJson('cat'), throwsFormatException);
      expect(() => AvatarSpec.fromJson(null), throwsFormatException);
    });
    test('the tail of another rodent', () {
      final json = _copy(AvatarSpec.plain(AvatarSpecies.rodent, body: 'cavy'));
      (json['tail'] as Map)['shape'] = 'thread';
      expect(() => AvatarSpec.fromJson(json), throwsFormatException);
    });
  });

  test('every change leaves a valid recipe', () {
    for (final species in AvatarSpecies.values) {
      final plain = AvatarSpec.plain(species);
      for (final next in [
        for (final body in species.bodies) plain.withBody(body),
        for (final head in species.heads) ...[
          plain.withHead(head),
          plain.withHead(head).withFur(long: false),
        ],
        for (final bib in AvatarSpec.bibs) ...[
          plain.withBib(bib),
          plain.withBib(bib).withFur(long: false),
        ],
      ]) {
        expect(AvatarSpec.fromJson(_copy(next)), next);
      }
    }
  });

  test('the ears and the tail follow the coat only while they had its colour', () {
    final dog = AvatarSpec.plain(AvatarSpecies.dog);
    final dark = dog.withEar(AvatarSide.left, const AvatarEar('drop', tone: 'ink'));
    final honey = dark.withBase('#dba569');
    expect(honey.tailTone, '#dba569');
    expect(honey.ears[AvatarSide.right]!.tone, '#dba569');
    expect(honey.ears[AvatarSide.left]!.tone, 'ink');
  });

  test('the starting drawing has no mark of its own', () {
    for (final species in AvatarSpecies.values) {
      final plain = AvatarSpec.plain(species);
      expect(plain.marks, isEmpty);
      expect((plain.bib, plain.blaze), ('none', 'none'));
    }
  });

  test('every animal takes every pose, also a passage between two', () {
    final random = math.Random(5);
    for (final species in AvatarSpecies.values) {
      final figure = AvatarFigure(randomAvatar(species, random));
      var previous = AvatarPose();
      for (final action in AvatarAction.values) {
        for (var i = 0; i <= 10; i++) {
          final pose = avatarPoseAt(species, action, action.seconds * i / 10);
          figure
            ..pose(pose)
            ..pose(pose.blendedFrom(previous, .5));
          previous = pose;
        }
      }
    }
  });

  test('an avatar does not repeat itself nor run out of breath', () {
    for (final temperament in AvatarTemperament.values) {
      final director = AvatarDirector(math.Random(1));
      final done = [
        for (var i = 0; i < 300; i++) director.next(AvatarSpecies.dog, temperament).action,
      ];
      for (var i = 1; i < done.length; i++) {
        expect(done.sublist(math.max(0, i - 3), i), isNot(contains(done[i])));
        expect(done[i].isIntense && done[i - 1].isIntense, isFalse);
      }
      expect(done.toSet(), AvatarAction.values.toSet());
    }
  });

  test('a dark coat stands out on its ground in both themes', () {
    addTearDown(() => AppColors.use(AppPalette.light));
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      AppColors.use(palette);
      for (final species in AvatarSpecies.values) {
        for (final body in species.bodies) {
          final ground = avatarGroundOf(AvatarSpec.plain(species, body: body));
          expect(_contrast(ground, AvatarInks.ink), greaterThanOrEqualTo(3),
              reason: '$body, ${palette.brightness}');
        }
      }
    }
  });
}
