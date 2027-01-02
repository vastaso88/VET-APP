import 'dart:math' as math;
import 'dart:ui' show Color;


import '../tokens/avatar_inks.dart';
import 'avatar_coat.dart';
import 'avatar_motion.dart';
import 'avatar_outlines.dart';
import 'avatar_scene.dart';
import 'avatar_spec.dart';

/// Half width of the head, and where the eyes, the ears and the nose are on it.
const _skulls = <String, ({double width, double eye, double ear, double nose})>{
  'tapered': (width: 76, eye: 33, ear: 57, nose: 47),
  'broad': (width: 96, eye: 42, ear: 66, nose: 28),
  'shepherd': (width: 93, eye: 39, ear: 64, nose: 42),
  'wedge': (width: 80, eye: 34, ear: 51, nose: 28),
  'round': (width: 98, eye: 40, ear: 62, nose: 28),
  'tufted': (width: 112, eye: 43, ear: 67, nose: 28),
};

double avatarNoseHeight(AvatarSpec spec) => _skulls[spec.head]!.nose;

/// The face of a dog or a cat, seen from the front. Still in a portrait, moved by
/// [pose] on the whole figure.
class AvatarFace {
  AvatarFace(this.spec, {bool few = false, bool moving = false}) {
    final skull = _skulls[spec.head]!;
    final accent = spec.markColor;
    final blazes = _dog ? avatarDogBlazes : avatarCatBlazes;
    final ears = {for (final side in AvatarSide.values) side: _ear(side, skull.ear, few)};
    bool inFront(AvatarSide side) => spec.ears[side]!.shape == 'folded';
    final outline =
        (spec.longFur ? avatarLongSkulls[spec.head] : null) ?? avatarSkulls[spec.head]!;
    muzzle = AvatarNode(
      at: AvatarMatrix.at(moving ? -14 : 0, skull.nose),
      children: _dog ? _dogMuzzle(few) : _catMuzzle(few),
    );
    node = AvatarNode(children: [
      for (final side in AvatarSide.values)
        if (!inFront(side)) ears[side]!,
      ...AvatarSkin(outline, spec.base, edge: few ? AvatarSkin.fewEdge : 1.5, [
        if (blazes[spec.blaze] case final blaze?) AvatarNode.path(blaze, accent),
        for (final mark in spec.marks)
          if (_region(mark.shape, skull) case final region?) avatarPatch(mark, region, accent),
      ]).nodes,
      for (final side in AvatarSide.values)
        if (inFront(side)) ears[side]!,
      for (final side in AvatarSide.values) _eye(side, skull.eye, few: few, moving: moving),
      muzzle,
    ]);
  }

  final AvatarSpec spec;
  late final AvatarNode node;
  late final AvatarNode muzzle;
  final _moves = <void Function(AvatarPose pose)>[];

  bool get _dog => spec.species == AvatarSpecies.dog;

  void pose(AvatarPose pose) {
    for (final move in _moves) {
      move(pose);
    }
  }

  AvatarRegion? _region(String shape, ({double width, double eye, double ear, double nose}) skull) =>
      switch (shape) {
        'eye_patch' => (x: skull.eye, y: _dog ? -4 : 1, w: skull.width, h: 110),
        'half_muzzle' => (
            x: skull.eye * .83,
            y: _dog ? skull.nose + 4 : 35,
            w: skull.width,
            h: 90,
          ),
        _ => null,
      };

  // --- ears -------------------------------------------------------------------

  AvatarNode _ear(AvatarSide side, double x, bool few) {
    final ear = spec.ears[side]!;
    final tone = ear.tone ?? spec.base;
    final (:outer, :inner, :crease) = _earShape(ear);
    final rest = AvatarMatrix.at(
      side.sign * x,
      !_dog ? -34 : (ear.shape == 'upright' ? -31 : -40),
    );
    final node = AvatarNode(at: rest, children: [
      AvatarNode(
        at: AvatarMatrix.identity.scale(side.sign, 1),
        children: AvatarSkin(outer, tone, edge: few ? AvatarSkin.fewEdge : 1.5, [
          if (!few)
            if (crease != null)
              AvatarNode.line(crease, AvatarInks.inside, 2.4)
            else
              AvatarNode.path(
                inner!,
                AvatarInks.isDark(tone) ? AvatarInks.inside : AvatarInks.sage,
              ),
        ]).nodes,
      ),
    ]);
    final amplitude = switch (ear.shape) {
      'drop' => -12,
      'folded' => 9,
      'upright' => 14,
      'high' => 16,
      'round' => 17,
      _ => 15,
    };
    _moves.add((pose) {
      final hanging = ear.shape == 'drop' ? pose.tilt * 13 * .52 : 0;
      node.at = rest.turn(amplitude * side.sign * pose.ear(side) - hanging);
    });
    return node;
  }

  static ({String outer, String? inner, String? crease}) _earShape(AvatarEar ear) {
    String notch(String cut, [String whole = '']) => ear.notch ? cut : whole;
    final cat = notch('L31 -36 L20 -31 L31 -26', 'L31 -26');
    return switch (ear.shape) {
      'high' => (
          outer: 'M-39 -16 Q-14 -59 17 -83 Q26 -90 28 -78 Q33 -56 31 -38 $cat Q31 4 25 31Z',
          inner: 'M-21 -20 Q-4 -46 17 -65 Q24 -29 17 2Z',
          crease: null,
        ),
      'round' => (
          outer: 'M-40 -17 Q-9 -64 16 -62 Q31 -60 31 -39 $cat Q31 9 26 31Z',
          inner: 'M-22 -21 Q-4 -45 11 -46 Q22 -42 15 1Z',
          crease: null,
        ),
      'short' => (
          outer: 'M-42 -14 Q-12 -54 23 -65 Q31 -66 31 -39 $cat L29 28Z',
          inner: 'M-20 -21 Q-1 -40 18 -48 L15 0Z',
          crease: null,
        ),
      'drop' => (
          outer: 'M-28 -18 Q9 -33 27 -9 C49 18 61 26 65 54 ${notch('l-10 4 11 5 ')}'
              'Q70 97 43 112 Q25 123 16 104 C-4 60 17 20 -28 -18Z',
          inner: null,
          crease: 'M0 -8 C33 12 16 79 35 89',
        ),
      'folded' => (
          outer: 'M-36 -14 Q-11 -64 9 -58 Q27 -53 53 -11 ${notch('l-10 0 6 9 ')}'
              'Q49 12 27 33 Q14 39 13 21 Q10 -9 -6 -21Z',
          inner: null,
          crease: 'M-6 -21 Q12 -43 34 -29',
        ),
      _ => (
          outer: 'M-35 -7 C-12 -67 29 -85 40 -60 Q46 -48 45 -37 ${notch('L34 -31 L45 -25 ')}'
              'Q42 1 17 43Z',
          inner: 'M-12 -11 Q6 -48 26 -50 Q35 -24 14 12Z',
          crease: null,
        ),
    };
  }

  // --- eyes -------------------------------------------------------------------

  AvatarNode _eye(AvatarSide side, double x, {required bool few, required bool moving}) {
    final d = side.sign;
    final color = AvatarInks.iris(spec.eyes[side]!);
    final outline = AvatarShape(
      !_dog
          ? 'M-19 2 Q-6 -17 20 -7 Q7 16 -14 8Z'
          : few
              ? 'M-19 4 Q-14 -22 13 -13 Q20 -9 20 2 Q7 19 -14 11Z'
              : 'M-15 3 Q-9 -17 11 -9 Q16 -6 18 0 Q7 13 -10 8Z',
    );
    final iris = AvatarNode.shape(
      outline,
      fill: color,
      stroke: AvatarInks.ink,
      width: few && !_dog ? 5 : 3,
    );
    AvatarNode dot(double x, double y, double rx, Color color, [double? ry]) =>
        AvatarNode.shape(AvatarShape.oval(x, y, rx, ry), fill: color);
    final focus = [
      if (_dog)
        dot(-1, 0, few ? 8 : 8.6, AvatarInks.ink)
      else
        dot(-1, 0, few ? 6 : 4.7, AvatarInks.ink, 9),
      if (_dog)
        dot(-1 - 3.0 * d, -4, few ? 4 : 3.2, AvatarInks.paper)
      else if (!few)
        dot(-1 - 3.0 * d, -4, 2.1, AvatarInks.paper),
    ];
    final brow = [
      if (_dog && !few) AvatarNode.line('M-14 -20 Q-2 -28 13 -21', AvatarInks.inside, 4),
    ];
    final place = AvatarMatrix.at(moving ? -9 : 0, 0).move(d * x, _dog ? -3 : 4).scale(d, 1);
    if (!moving) return AvatarNode(at: place, children: [...brow, iris, ...focus]);

    final aperture = AvatarShape('M0 0');
    final gaze = AvatarNode(children: focus);
    final patched = spec.markOf('eye_patch:${side.name}') != null;
    final around = patched && spec.accent != 'auto' ? spec.accent : spec.base;
    // On a patch of the automatic colour, that is the opposite of the coat.
    final dark = AvatarInks.isDark(around) != (patched && spec.accent == 'auto');
    final crease = AvatarNode.line(
      _dog ? 'M-14 2 Q1 9 17 0' : 'M-17 2 Q0 9 18 -4',
      dark ? AvatarInks.sage : AvatarInks.ink,
      3.5,
    );
    _moves.add((pose) {
      gaze.at = AvatarMatrix.at(pose.gazeX * (_dog ? 4.8 : 7) * d, pose.gazeY * 3);
      final gap = 23 * (1 - pose.blink);
      aperture.d = 'M-25 ${-gap} Q0 ${9 - gap} 25 ${-gap - 3} L25 ${gap - 3} '
          'Q0 ${9 + gap} -25 ${gap}Z';
      crease.opacity = math.max(0, pose.blink * 2 - 1);
    });
    return AvatarNode(at: place, children: [
      ...brow,
      AvatarNode(clip: aperture, children: [
        iris,
        AvatarNode(clip: outline, children: [gaze]),
      ]),
      crease,
    ]);
  }

  // --- muzzle -----------------------------------------------------------------

  List<AvatarNode> _catMuzzle(bool few) => [
        if (!few)
          AvatarNode.line('M0 5 V11 Q-6 18 -15 14 M0 11 Q6 18 15 14', AvatarInks.inside, 2.4),
        AvatarNode.path(
          'M-9 -2 Q0 -5 9 -2 Q10 0 2 6 Q0 8 -2 6 Q-10 0 -9 -2Z',
          AvatarInks.nose,
          stroke: AvatarInks.ink,
          width: few ? 3 : 1.6,
        ),
        if (!few)
          for (final side in AvatarSide.values)
            AvatarNode(at: AvatarMatrix.identity.scale(side.sign, 1), children: [
              AvatarNode.line(
                'M32 1 Q68 -7 104 0 M34 7 Q73 7 96 20 M35 13 Q60 17 75 29',
                AvatarInks.inside,
                1.6,
              ),
              AvatarNode.line('M16 3 h.2 M24 1 h.2 M21 9 h.2', AvatarInks.deepSage, 3),
            ]),
      ];

  List<AvatarNode> _dogMuzzle(bool few) {
    final broad = spec.head == 'broad';
    return [
      if (!few) ...[
        AvatarNode.line(
          broad
              ? 'M-31 -13 Q-61 -3 -48 24 Q-33 38 0 25 Q33 38 48 24 Q61 -3 31 -13'
              : 'M-22 -18 Q-45 -1 -34 18 Q-24 30 0 19 Q24 30 34 18 Q45 -1 22 -18',
          AvatarInks.inside,
          2.2,
        ),
        AvatarNode.line(
          broad ? 'M0 10 V25 M-21 34 Q0 39 21 34' : 'M0 10 V19 M-16 29 Q0 33 16 29',
          AvatarInks.inside,
          2.6,
        ),
      ],
      AvatarNode.path(
        'M-21 -6 C-20 -15 20 -15 21 -6 Q21 6 5 12 Q0 14 -5 12 Q-21 6 -21 -6Z',
        AvatarInks.ink,
        stroke: AvatarInks.sage,
        width: few ? 5 : 2,
      ),
      if (!few) ...[
        AvatarNode.line('M-12 -5 Q-5 -9 6 -7', AvatarInks.inside, 3),
        AvatarNode.line('M-17 1 l5 2 M17 1 l-5 2', AvatarInks.line, 4),
      ],
    ];
  }
}
