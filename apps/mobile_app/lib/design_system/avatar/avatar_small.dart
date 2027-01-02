import 'dart:math' as math;
import 'dart:ui';

import '../tokens/avatar_inks.dart';
import 'avatar_coat.dart';
import 'avatar_figure.dart';
import 'avatar_motion.dart';
import 'avatar_outlines.dart';
import 'avatar_scene.dart';
import 'avatar_spec.dart';

const _mix = avatarMix;
const _wave = avatarWave;
const _ramp = avatarRamp;

/// The measures of a rabbit or a rodent.
class _Build {
  _Build(AvatarSpec spec)
      : rabbit = spec.species == AvatarSpecies.rabbit,
        mouse = spec.body == 'mouse',
        cavy = spec.body == 'cavy',
        sx = _width[spec.body]! * spec.width / 100,
        sy = _height[spec.body]! * spec.height / 100,
        head = spec.headSize /
            100 *
            switch (spec.body) { 'mouse' => .84, 'cavy' => .91, 'dwarf' => 1.04, _ => 1 },
        chin = spec.head == 'mane' ? 90 : 68 {
    final shapes = {for (final ear in spec.ears.values) ear.shape};
    final tall = shapes.contains('lance');
    if (rabbit && (tall || shapes.contains('spoon'))) {
      pad = math.max(0, 153 * sy + (tall ? 210 : 173) * head + 69 + 15 - y);
    }
  }

  static const _width = {
    'dwarf': .9, 'lop': 1.04, 'lion': 1.0, 'hamster': .74, 'cavy': 1.06, 'mouse': .82, //
  };
  static const _height = {
    'dwarf': 1.0, 'lop': .91, 'lion': 1.03, 'hamster': .88, 'cavy': .87, 'mouse': .73, //
  };

  final bool rabbit, mouse, cavy;

  /// How wide and how tall the body is, and how large the head.
  final double sx, sy, head;
  final double chin;

  /// Where it stands.
  double get x => mouse ? 218 : 270;
  double get y => rabbit ? 424 : 365;

  /// Room over the head for the ears of a leaping rabbit.
  double pad = 0;

  double get hx => -77 * sx;
  double get hy => -(rabbit ? 153 : (mouse ? 132 : 126)) * sy;
  double get foot => rabbit ? 1 : (mouse ? .55 : .68);

  /// Where a leg leaves the body.
  Offset joint({required bool front, required bool near}) =>
      Offset((front ? (near ? -53 : -100) : (near ? 74 : 49)) * sx, (front ? -79 : -60) * sy);
}

AvatarNode _patch(AvatarMark mark, Color color) => avatarPatch(
      mark,
      switch (mark.shape) {
        'eye_patch' => (x: 42, y: 0, w: 86, h: 110),
        'half_muzzle' => (x: 36, y: 33, w: 86, h: 90),
        'flank_oval' => (x: 65, y: -14, w: 102, h: 160 * .54),
        // On both paws towards the toes, which point the same way.
        _ => (x: -4.0 * mark.side.sign, y: -3, w: 50, h: 86),
      },
      color,
    );

class _Face {
  _Face(this.spec, this.build, {this.few = false, this.portrait = false}) {
    final pointed = build.mouse || spec.head == 'fine';
    final accent = spec.markColor;
    final base = spec.base;
    final outline = build.cavy && !pointed
        ? 'M-87 -4 C-68 -38 -57 -74 -8 -74 C55 -82 91 -43 88 8 Q81 70 17 70 C-65 75 -117 52 -87 -4Z'
        : build.mouse && pointed
            ? 'M-72 -5 Q-66 -58 -6 -62 C59 -72 85 -24 72 8 Q58 38 -14 62 Q-27 68 -42 55 '
                'C-56 44 -82 27 -72 -5Z'
            : avatarSmallSkulls[spec.head]!;
    final ears = {for (final side in AvatarSide.values) side: _ear(side)};
    bool hanging(AvatarSide side) => const {'pendant', 'petal'}.contains(spec.ears[side]!.shape);
    muzzleRest = AvatarMatrix.at(portrait ? 0 : (pointed ? -23 : -16), pointed ? 35 : 27);
    muzzle = AvatarNode(at: muzzleRest, children: _muzzle());
    node = AvatarNode(children: [
      for (final side in AvatarSide.values)
        if (!hanging(side)) ears[side]!,
      ...AvatarSkin(outline, base, edge: few ? AvatarSkin.fewEdge : 1.5, [
        if (avatarCatBlazes[spec.blaze] case final blaze?) AvatarNode.path(blaze, accent),
        for (final mark in spec.marks)
          if (mark.shape == 'eye_patch' || mark.shape == 'half_muzzle') _patch(mark, accent),
      ]).nodes,
      for (final side in AvatarSide.values)
        if (hanging(side)) ears[side]!,
      for (final side in AvatarSide.values) _eye(side, pointed ? 38 : 43),
      muzzle,
    ]);
  }

  final AvatarSpec spec;
  final _Build build;
  final bool few, portrait;
  late final AvatarNode node;
  late final AvatarNode muzzle;
  late final AvatarMatrix muzzleRest;

  /// The leaf it nibbles.
  final sprig = AvatarNode(children: [
    AvatarNode.path('M0 0 Q-16 32 -55 35 Q-58 5 -10 -1Z', AvatarInks.inside),
    AvatarNode.path('M-11 3 Q-45 19 -77 3 Q-57 -21 -11 3Z', AvatarInks.ground),
    AvatarNode.line('M-5 0 Q-25 2 -49 22 M-16 4 L-56 2', AvatarInks.sage, 2),
  ])
    ..opacity = 0;
  final _moves = <void Function(AvatarPose pose, double angle)>[];

  void pose(AvatarPose pose, double angle) {
    muzzle.at = muzzleRest.move(-1.5 * pose.nose, 1.8 * pose.nose + pose.chew * 2);
    sprig
      ..opacity = pose.leaf != 0 ? 1 : 0
      ..at = AvatarMatrix.at(0, 12).turn(4 * pose.chew).scale(pose.leaf);
    for (final move in _moves) {
      move(pose, angle);
    }
  }

  AvatarNode _ear(AvatarSide side) {
    final AvatarEar(:shape, :notch, :tone) = spec.ears[side]!;
    final sign = side.sign;
    final hanging = shape == 'pendant' || shape == 'petal';
    final cut = notch ? 'l-9 5 9 5' : 'v10';
    final (outline, inside) = switch (shape) {
      'spoon' => (
          'M-17 13 C-27 -30 -35 -117 6 -119 Q40 -119 32 -58 $cut Q29 -19 17 10Z',
          'M-7 0 C-14 -54 -18 -99 5 -103 C25 -100 19 -36 6 0Z',
        ),
      'lance' => (
          'M-17 11 C-34 -40 -19 -148 17 -157 Q50 -163 39 -84 $cut Q34 -31 14 12Z',
          'M-6 2 C-16 -46 1 -136 16 -138 Q39 -127 5 4Z',
        ),
      'pendant' => (
          'M-16 -1 C8 -45 63 -21 71 45 $cut C78 124 30 136 21 86 Q7 16 -16 -1Z',
          'M23 15 Q57 42 46 99 Q37 109 34 71Z',
        ),
      'disc' => (
          'M-24 13 C-51 -21 -34 -57 5 -56 Q48 -54 43 -13 $cut C41 30 7 45 -24 13Z',
          'M-16 7 C-40 -24 -15 -50 12 -42 C43 -34 37 19 6 22Z',
        ),
      'petal' => (
          'M-15 -5 C1 -35 39 -30 47 -5 $cut Q52 38 25 33 Q-2 34 -15 -5Z',
          'M-4 -5 Q9 -21 37 -6 Q30 18 11 14Z',
        ),
      _ => (
          'M-22 8 Q-31 -28 -7 -31 Q23 -40 26 -15 $cut Q25 26 -10 25Z',
          'M-15 0 C-18 -25 13 -30 16 -7 Q15 11 -9 14Z',
        ),
    };
    final dark = AvatarInks.isDark(tone!);
    final lining = shape == 'pendant'
        ? (dark ? AvatarInks.pendantLiningDark : AvatarInks.pendantLining)
        : build.mouse
            ? AvatarInks.mouseLining
            : (dark ? AvatarInks.sage : AvatarInks.lining);
    final rest = AvatarMatrix.at(
      sign * (hanging ? 52 : (build.rabbit ? 32 : 55)),
      hanging ? -38 : (build.rabbit ? -43 : -39),
    );
    final node = AvatarNode(at: rest, children: [
      AvatarNode(
        at: AvatarMatrix.identity
            .scale(sign, 1)
            .turn(switch (shape) { 'spoon' => 11, 'lance' => 6, _ => 0 }),
        children: AvatarSkin(outline, tone, edge: few ? AvatarSkin.fewEdge : 1.5, [
          AvatarNode.path(inside, lining, opacity: .78),
        ]).nodes,
      ),
    ]);
    _moves.add((pose, angle) {
      final pendant = shape == 'pendant';
      final flick = (pendant ? -12 : 14) * pose.ear(side);
      final wind = build.rabbit && !pendant
          ? 22 * pose.pace + 6 * pose.pace * _wave((pose.cycle ?? 0) - .32) + 14 * pose.flight
          : 0;
      node.at = rest.turn(sign * flick + wind - angle * .32);
    });
    return node;
  }

  AvatarNode _eye(AvatarSide side, double x) {
    final radius = few ? 15.0 : (build.rabbit ? 12.0 : 11.0);
    final pupil = AvatarNode.shape(
      AvatarShape.oval(-1, 0, radius - 1.6),
      fill: AvatarInks.ink,
    );
    final open = AvatarNode(children: [
      AvatarNode.shape(
        AvatarShape.oval(0, 0, radius, radius + 2),
        fill: AvatarInks.iris(spec.eyes[side]!),
        stroke: AvatarInks.ink,
        width: 2.5,
      ),
      pupil,
      AvatarNode.shape(AvatarShape.oval(-4, -5, few ? 4 : 3), fill: AvatarInks.paper),
    ]);
    final closed = AvatarNode.line(
      'M-13 0 Q0 11 13 0',
      AvatarInks.isDark(spec.base) ? AvatarInks.sage : AvatarInks.ink,
      3.8,
      opacity: 0,
    );
    _moves.add((pose, _) {
      open.at = AvatarMatrix.identity.scale(1, math.max(0, 1 - pose.blink));
      pupil.at = AvatarMatrix.at(pose.gazeX * 2, pose.gazeY * 1.7);
      closed.opacity = math.max(0, 2 * pose.blink - 1);
    });
    return AvatarNode(
      at: AvatarMatrix.at(side.sign * x - (portrait ? 0 : 10), build.rabbit ? -3 : -6),
      children: [open, closed],
    );
  }

  List<AvatarNode> _muzzle() => [
        sprig,
        AvatarNode.line('M0 4V12 Q-7 20 -17 13 M0 12 Q6 20 17 13', AvatarInks.ink, 2.4,
            opacity: .85),
        AvatarNode.path(
          build.rabbit
              ? 'M-10 -3 Q-4 -8 0 -4 Q6 -8 10 -3 Q5 5 0 6 Q-5 5 -10 -3Z'
              : 'M-10 -1 Q-10 -7 0 -6 Q10 -7 10 -1 Q9 5 0 7 Q-9 5 -10 -1Z',
          AvatarInks.nose,
          stroke: AvatarInks.ink,
          width: 1.6,
        ),
        if (!few)
          for (final side in AvatarSide.values)
            AvatarNode(at: AvatarMatrix.identity.scale(side.sign, 1), children: [
              AvatarNode.line(
                build.rabbit
                    ? 'M23 1 Q50 -5 83 1 M22 8 Q57 9 77 19'
                    : 'M24 1 Q55 -11 97 -6 M26 7 Q64 3 102 13 M26 13 Q54 19 83 35',
                AvatarInks.line,
                1.8,
                opacity: .72,
              ),
            ]),
      ];
}

AvatarDrawing smallAvatarPortrait(AvatarSpec spec, {required bool few}) {
  final build = _Build(spec);
  final shapes = {for (final ear in spec.ears.values) ear.shape};
  final Rect box;
  if (build.rabbit && !(shapes.length == 1 && shapes.first == 'pendant')) {
    box = shapes.contains('lance')
        ? const Rect.fromLTWH(-158, -228, 316, 316)
        : const Rect.fromLTWH(-135, -186, 270, 270);
  } else if (build.rabbit) {
    box = const Rect.fromLTWH(-133, -126, 266, 266);
  } else if (build.mouse || shapes.contains('disc')) {
    box = const Rect.fromLTWH(-122, -139, 244, 244);
  } else {
    box = const Rect.fromLTWH(-110, -118, 220, 220);
  }
  return AvatarDrawing(_Face(spec, build, few: few, portrait: true).node, box);
}

/// Where a leg is: its paw at ([u], [v]) from the joint, [flex] of a stride in the air.
typedef _Step = ({double u, double v, double offset, double clean, double flex});

class _Leg {
  _Leg(AvatarSpec spec, _Build build, {required this.front, required this.near})
      : joint = build.joint(front: front, near: near) {
    final side = near ? AvatarSide.left : AvatarSide.right;
    final color = spec.markColor;
    final tone = near ? spec.base : AvatarInks.farTone(spec.base);
    final sock = front ? spec.markOf('sock:${side.name}') : null;
    // The patch of the flank goes on over the thigh.
    final patch = !front && near ? spec.markOf('flank_oval:left') : null;
    if (patch != null) {
      flank = AvatarNode(children: [_patch(patch, color)]);
    }
    limb = AvatarNode(
      children: AvatarSkin(
        front
            ? 'M-22 -8 Q-1 -33 21 -6 C26 18 13 40 14 67 Q-4 75 -17 67 Q-11 38 -22 -8Z'
            : 'M-48 18 C-89 -38 11 -98 52 -39 Q77 -6 22 49 L-17 48Z',
        tone,
        [if (flank case final flank?) flank],
      ).nodes,
    );
    paw = AvatarNode(children: [
      ...AvatarSkin(
        front
            ? 'M-16 -12 Q-40 -9 -34 -1 Q-32 1 11 0 Q28 -2 14 -21 L-10 -25Z'
            : build.rabbit
                ? 'M-18 -23 Q-72 -23 -76 -7 Q-79 0 -66 0 H23 Q44 0 24 -26Z'
                : 'M-17 -20 Q-55 -13 -50 -3 Q-47 1 15 0 Q29 -2 16 -22Z',
        tone,
        [if (sock != null) _patch(sock, color)],
      ).nodes,
      AvatarNode.line(
        front
            ? 'M-23 -1 Q-26 -7 -20 -10 M-13 0 Q-16 -7 -10 -11'
            : build.rabbit
                ? 'M-61 -1 Q-65 -6 -58 -12 M-49 -1 Q-52 -7 -46 -13'
                : 'M-36 0 Q-40 -7 -31 -11',
        AvatarInks.line,
        2,
      ),
    ]);
    node = AvatarNode(children: [limb, paw]);
  }

  final bool front, near;
  final Offset joint;
  late final AvatarNode node, limb, paw;
  AvatarNode? flank;

  void draw(_Build build, _Step step, double flight, AvatarMatrix torso) {
    final (:u, :v, :offset, :clean, :flex) = step;
    node.at = AvatarMatrix.at(joint.dx, joint.dy + offset);
    final dy = v - offset;
    final length = math.sqrt(u * u + dy * dy);
    final rotation = -math.atan2(u, dy) * 180 / math.pi;
    final dx = front ? 0.0 : u * .38;
    final lift = front ? 0.0 : math.min(0.0, (dy - 60 * build.sy) * .44);
    final bend = front ? rotation : rotation * .22;
    final stretch = front
        ? math.max(.26, (length - 10 * build.foot) / 67)
        : build.sy * (1 - .15 * flex - .12 * flight);
    limb.at = AvatarMatrix.at(dx, lift).turn(bend).scale(build.sx, stretch);
    // Out of the thigh that moves and into the trunk, where the patch belongs.
    flank?.at = AvatarMatrix.identity
        .scale(1 / build.sx, 1 / stretch)
        .turn(-bend)
        .move(-dx - joint.dx, -lift - joint.dy - offset)
        .then(torso);
    paw.at = AvatarMatrix.at(u, dy)
        .turn(clean * 42 - 13 * flex + (front ? -12 : 15) * flight)
        .scale(build.foot);
  }
}

/// A rabbit or a rodent from the side.
class SmallAvatarFigure implements AvatarFigure {
  SmallAvatarFigure(this.spec) : _build = _Build(spec) {
    final _Build(:rabbit, :mouse, :cavy, :sx, :sy, :x, :y, :pad) = _build;
    final accent = spec.markColor;
    final back = rabbit
        ? 'M-132 -29 Q-137 -83 -63 -82 C-14 -75 31 -137 111 -87 Q159 -51 134 27'
        : cavy
            ? 'M-137 -21 Q-121 -99 -38 -89 C66 -109 148 -89 138 33'
            : 'M-135 -7 Q-131 -86 -51 -92 C54 -119 135 -85 135 29';
    final belly = spec.longFur
        ? ' L144 40 L130 38 L134 52 L111 51 Q83 73 35 63 L43 71 L18 65 Q-51 81 -88 57 L-86 67 '
            'L-114 42 L-115 53 Q-136 30 -132 0Z'
        : ' C121 67 39 61 4 59 Q-141 78 -132 -12Z';
    _trunk = AvatarNode(
      children: AvatarSkin('$back$belly', spec.base, [
        for (final mark in spec.marks)
          if (mark.shape == 'flank_oval') _patch(mark, accent),
        if (spec.bib != 'none')
          AvatarNode.path(
            spec.bib == 'slim'
                ? 'M-145 -68 Q-73 -42 -43 -3 Q-60 61 -101 72 L-156 51Z'
                : 'M-151 -64 Q-31 -57 -5 -16 L-20 -17 L-7 3 L-31 -1 Q-50 37 -98 68 L-145 44Z',
            accent,
          ),
      ]).nodes,
    );
    _tailRest = AvatarMatrix.at(121 * sx, (mouse ? -43 : (rabbit ? -84 : -49)) * sy);
    _tail = AvatarNode(
      children: AvatarSkin(
        rabbit
            ? 'M-15 11 C-22 -23 12 -52 35 -37 Q60 -17 39 9 Q17 38 -15 11Z'
            : mouse
                ? 'M0 -10 C46 -7 56 41 117 15 C179 -11 180 -82 117 -76 C170 -76 168 -23 115 4 '
                    'C64 28 51 -18 0 -24Z'
                : 'M-12 8 Q-10 -20 11 -14 Q31 -4 13 10 Q0 17 -12 8Z',
        spec.tailTone,
        [
          if (spec.contrastTip)
            AvatarNode.path(
              mouse ? 'M104 -120H195V31H104Z' : 'M0 -7L61 -23V-60H0Z',
              AvatarInks.inverse(spec.tailTone),
            ),
        ],
      ).nodes,
    )..visible = !cavy;
    _head = AvatarNode(children: [_face.node]);
    final [farHind, farFore, nearHind, nearFore] = _legs;
    _atRest = [
      _tail, farHind.node, farFore.node, _trunk, nearHind.node, nearFore.node, _head, //
    ];
    _washing = [
      _tail, farHind.node, _trunk, nearHind.node, _head, farFore.node, nearFore.node, //
    ];
    _body = AvatarNode(children: [..._atRest]);
    _tracks = AvatarNode(children: [
      AvatarNode.line(
        [for (var i = 0; i < 13; i++) 'M${i * 64 - 200} ${y + 5}h13m19 4h6'].join(' '),
        AvatarInks.inside,
        2.4,
      ),
    ]);
    drawing = AvatarDrawing(
      AvatarNode(children: [
        _tracks,
        _shadow = AvatarNode.shape(_shadowShape, fill: AvatarInks.ground),
        _body,
      ]),
      Rect.fromLTWH(-pad / 2, -pad, 512 + pad, 512 + pad),
      stage: AvatarStage(tracks: _tracks, body: _body, feet: Offset(x, y)),
    );
    pose(AvatarPose());
  }

  final AvatarSpec spec;
  final _Build _build;
  @override
  late final AvatarDrawing drawing;

  late final _Face _face = _Face(spec, _build);
  late final List<_Leg> _legs = [
    for (final near in const [false, true])
      for (final front in const [false, true]) _Leg(spec, _build, front: front, near: near),
  ];
  final _shadowShape = AvatarShape.oval(0, 0, 1);
  late final AvatarMatrix _tailRest;
  late final AvatarNode _tracks, _shadow, _trunk, _tail, _head, _body;

  /// What is in front of what: the paws that wash pass in front of the face.
  late final List<AvatarNode> _atRest, _washing;

  @override
  void pose(AvatarPose p) {
    final _Build(:rabbit, :mouse, :sx, :sy, :head) = _build;
    final cycle = p.cycle ?? 0;
    final hop = math.pow(math.max(0.0, _wave(cycle - .18)), 2) * p.pace;
    final lift = p.flight * (rabbit ? 69 : (mouse ? 55 : 36)) +
        (rabbit
            ? hop * (19 + p.speed * 27)
            : p.pace * (3 + p.speed * 6) * (.5 + .5 * _wave(2 * cycle)));
    final load =
        (p.fore * 21 + p.rear * 13 + p.search * 12 + p.pace * 6 * _wave(cycle + .32)) * sy;
    final rise = p.sit * (rabbit ? 27 : (mouse ? 44 : 23));
    final height = sy * (1 + .033 * p.breath) - load / 132 + rise / 245;
    final pitch = p.spring * 9 - p.land * 6 + rise * .24 - p.bow * 8 - p.search * 7;
    final hx = _build.hx + rise * .59 - 18 * p.search - 14 * p.bow - 10 * p.flight;
    // Never with the chin under the floor.
    final hy = math.min(
      -(_build.chin + 8) * head,
      _build.hy +
          load +
          p.search * 31 +
          p.wash * 20 +
          7 * p.wipe +
          10 * p.sleep +
          p.chew * 2 -
          3 * p.breath -
          rise -
          14 * p.spring +
          8 * p.land,
    );
    final angle = 8 * p.tilt - 12 * p.search - 9 * p.wash + 6 * rise / 30 + 4 * p.flight;

    _tracks
      ..opacity = p.pace * .53
      ..at = AvatarMatrix.at((cycle * (rabbit ? 128 : 64)) % 64, 0);
    _shadowShape.setOval(Rect.fromCenter(
      center: Offset(_build.x, _build.y - 3),
      width: 2 * (160 * sx - lift * .64),
      height: 24,
    ));
    _shadow.opacity = .16 - lift * .0012;
    _body
      ..at = AvatarMatrix.at(_build.x, _build.y - lift)
      ..children.setAll(0, p.wash > .28 ? _washing : _atRest);
    final torso = AvatarMatrix.at(0, -90 * height).turn(pitch).scale(sx, height);
    _trunk.at = torso;
    _head.at = AvatarMatrix.at(hx, hy).turn(angle).scale(head);
    _tail.at = _tailRest.turn(-(mouse ? 8 : 17) * p.sweep - 5 * p.tip);
    _face.pose(p, angle);
    for (final leg in _legs) {
      leg.draw(_build, _step(leg, p, hx: hx, hy: hy, load: load, rise: rise), p.flight, torso);
    }
  }

  _Step _step(
    _Leg leg,
    AvatarPose p, {
    required double hx,
    required double hy,
    required double load,
    required double rise,
  }) {
    final _Leg(:front, :near, :joint) = leg;
    final rabbit = _build.rabbit;
    final side = near ? 1 : -1;
    // A rabbit pushes with both hind feet; a rodent trots on the diagonals.
    final phase = ((p.cycle ?? 0) +
            (rabbit ? (front ? .5 : 0) + (near ? 0 : .045) : (front == near ? 0 : .5))) %
        1;
    final contact = rabbit ? .4 : .57;
    final swing = _ramp(phase, contact, 1);
    final flex = math.sin(math.pi * swing) * p.pace;
    var u = (phase - contact / 2 - swing) *
            p.pace *
            (rabbit ? 96 + p.speed * 54 : 48 + p.speed * 30) +
        (front ? -29 * p.bow - 14 * p.fore : 0) +
        p.flight * (front ? -1 : 1) * (18 + 7 * side);
    var v = -joint.dy -
        (near ? 0 : 6) -
        flex * (rabbit ? 29 : 16) -
        p.flight * 18 -
        (front ? p.spring : p.land) * 29;
    final clean = front ? p.wash : 0.0;
    if (front) {
      final head = _build.head;
      u = _mix(u, hx - joint.dx + (-13 + side * (17 + p.wipe * 22)) * head, clean) + rise * .52;
      v = _mix(v, hy - joint.dy + (49 - 43 * p.wipe) * head, clean) - rise * .84;
    }
    return (
      u: u,
      v: v,
      offset: front ? load * .68 - rise * .7 : math.min(5, load * .16),
      clean: clean,
      flex: flex,
    );
  }
}
