import 'dart:math' as math;
import 'dart:ui';

import '../tokens/avatar_inks.dart';
import 'avatar_coat.dart';
import 'avatar_face.dart';
import 'avatar_figure.dart';
import 'avatar_motion.dart';
import 'avatar_outlines.dart';
import 'avatar_scene.dart';
import 'avatar_spec.dart';

const _mix = avatarMix;
const _wave = avatarWave;
const _ramp = avatarRamp;

/// The height of the floor.
const _ground = 401.0;

const _bodies = <String, ({double rise, double hip, double paw, double length})>{
  'athletic': (rise: 316, hip: 102, paw: 26, length: 166),
  'low': (rise: 218, hip: 124, paw: 34, length: 171),
  'powerful': (rise: 284, hip: 138, paw: 36, length: 159),
  'slender': (rise: 303, hip: 93, paw: 23, length: 163),
  'compact': (rise: 248, hip: 116, paw: 28, length: 150),
  'stocky': (rise: 266, hip: 139, paw: 33, length: 157),
};

/// The measures of one animal. The forequarters and the hindquarters settle apart.
class _Build {
  _Build(AvatarSpec spec) : this._(spec, _bodies[spec.body]!);

  _Build._(AvatarSpec spec, ({double rise, double hip, double paw, double length}) body)
      : dog = spec.species == AvatarSpecies.dog,
        long = spec.longFur,
        length = body.length,
        paw = body.paw,
        hip = body.hip * spec.width / 100,
        rise = body.rise * spec.height / 100,
        faceScale = spec.headSize / 100 * (spec.species == AvatarSpecies.dog ? .76 : .79),
        mouth = spec.species == AvatarSpecies.dog ? avatarNoseHeight(spec) + 30 : 41;

  final bool dog, long;
  final double length, paw, hip, rise, faceScale, mouth;

  double get height => rise * .56;
  double get stride => rise * .54;
  double get radius => hip * .36 + 17 + (long ? 4 : 0);

  /// Of a paw.
  double get size => paw / 29;
}

class _Limb {
  const _Limb(this.points, this.angle);

  /// From the body to the paw.
  final List<Offset> points;

  /// Of the paw.
  final double angle;
}

typedef _Ball = ({Offset at, double angle});

/// Where everything is in a pose.
class _Skeleton {
  _Skeleton(this.build, this.p) {
    final _Build(:height, :radius, :length, :faceScale, :dog) = build;
    final phase = p.phase ?? 0;
    altitude = p.flight * (dog ? 88 : 100);
    final cycle = _wave(phase - .09);
    final extension = p.run * _wave(phase + .25);
    chest = Offset(
      184 + 29 * p.sit - 6 * p.fore - 10 * extension - 8 * p.flight,
      _ground -
          _mix(height, radius + 4, p.fore) -
          4 * p.breath +
          p.walk * 6 * _wave(phase * 2 - .19) -
          p.roll * 4 +
          p.vibration +
          p.run * (8 + 13 * cycle) -
          altitude -
          19 * p.spring +
          8 * p.land,
    );
    pelvis = Offset(
      184 + length - 37 * p.sit + 8 * extension + 8 * p.flight,
      _ground -
          _mix(height + 5, radius + 3, p.rear + p.sit) -
          6 * p.bow +
          p.walk * 5 * _wave(phase * 2 + .24) -
          p.roll * 3 +
          p.run * (6 - 12 * cycle) -
          altitude +
          7 * p.spring -
          16 * p.land,
    );
    final sway = _wave(phase - .11);
    // The head follows the chest before the leap and the stride stretch it.
    final hx = chest.dx -
        49 -
        12 * p.fore +
        23 * p.sit -
        14 * p.walk -
        23 * p.roll +
        6 * p.roll * p.kick +
        4 * sway * p.walk;
    final hy = _mix(chest.dy - 65, _ground - 119, p.fore) +
        p.sleep * 41 +
        p.bow * 24 +
        5 * _wave(2 * phase) * p.walk +
        p.purr * (14 + 6 * p.breath) +
        p.vibration * 1.7;
    // Never with the chin under the floor.
    final clearance = math.max(_ground - hy, faceScale * (dog ? 102 : 90));
    head = Offset(
      hx - 22 * p.run - 9 * p.flight - 13 * p.groom,
      _ground -
          _mix(clearance, faceScale * (dog ? 141 : 151) + 3, p.roll) -
          5 * math.sin(math.pi * p.roll) +
          p.run * 24 +
          p.flight * 23 +
          p.groom * 47 +
          p.lick * 8 +
          p.wipe * 9,
    );
    headAngle = p.tilt * 13 +
        3 -
        18 * p.sleep -
        3 * p.bow -
        4 * p.sit -
        159 * p.roll +
        6 * p.walk +
        9 * p.run -
        12 * p.groom;
    tailAngle = _mix(dog ? 26 : -18, 7, p.rear + p.sit) -
        19 * p.bow -
        13 * p.roll +
        p.walk * 7 * sway +
        p.run * (dog ? 5 : 42) +
        25 * p.flight +
        18 * p.spring;
    ball = p.ball == null ? null : _ballAt(p.ball!, build.size);
  }

  final _Build build;
  final AvatarPose p;
  late final Offset chest, pelvis, head;
  late final double headAngle, tailAngle, altitude;
  late final _Ball? ball;

  /// Incoming bounces decay. The paw sends the ball back at 1.80 s.
  static _Ball _ballAt(double t, double size) {
    final contact = 106 - 29 * size - 19;
    final since = t - 1.8;
    final x = contact + (since < 0 ? 98 : -217) * since;
    const impacts = [0, .86, 1.43, 1.8, 2.33, 2.68];
    var height = 0.0;
    for (var i = 1; i < impacts.length; i++) {
      final a = impacts[i - 1], b = impacts[i];
      if (t >= a && t < b) height = 400 * (t - a) * (b - t);
    }
    return (at: Offset(x, _ground - 19 - height), angle: x / 19 * 180 / math.pi);
  }

  /// A paw moves with the ground for 62% of a stride; the swing leaves and meets it at
  /// the same speed.
  static ({double advance, double lift}) _step(double phase, bool front, bool near) {
    final cycle = (phase + (near ? 0 : .5) + (front ? .75 : 0)) % 1;
    final swing = _ramp(cycle, .62, 1);
    return (advance: cycle - .31 - swing, lift: math.pow(math.sin(math.pi * swing), 2) as double);
  }

  /// Short, staggered contacts leave two moments in the air.
  static ({double advance, double lift}) _gallop(double phase, bool front, bool near) {
    final cycle = (phase + (front ? 0 : .5) + (near ? 0 : .105)) % 1;
    final swing = _ramp(cycle, .29, 1);
    final lift = math.sin(math.pi * swing);
    return (advance: 2 * (cycle - .145 - swing), lift: lift * (1.15 - .15 * lift));
  }

  _Limb limb({required bool front, required bool near}) {
    final _Build(:size, :height, :stride) = build;
    final phase = p.phase ?? 0;
    final anchor = front ? chest : pelvis;
    final bend = front ? p.fore : p.rear + p.sit;
    final depth = near ? 1 : -1;
    final x = anchor.dx + depth * (front ? 14 : 12);
    final y = anchor.dy + depth * 4;
    var footX = x + (front ? -8 - p.fore * 56 - p.bow * 37 : 6 - 49 * bend);
    var footY = _ground - (near ? 0 : 6) - 13 * size;
    final (:advance, :lift) = _step(phase, front, near);
    final press = front ? math.max(0.0, p.knead * depth) : 0.0;
    footX += advance * stride * p.walk + 16 * press;
    // Tuck before rotating the toes, so that the leading edge clears the floor.
    footY -= lift * height * .23 * p.walk +
        21 * press +
        19 * size * math.sin(math.pi * math.min(2 * p.roll, 1));
    if (near && front && p.track != 0) {
      footX = _mix(footX, 106, p.reach) + 16 * p.lift;
      footY = _mix(footY, _ground - 19 - 4 * size, p.reach) - 59 * p.lift;
    }
    final running = _gallop(phase, front, near);
    final fold = p.run * running.lift;
    // Cancel the stretch of the trunk while the floor carries the foot.
    footX += stride * p.run * running.advance + (front ? 10 : -8) * p.run * _wave(phase + .25);
    footY -= fold * (height * .34 + 14);
    final tuck = front ? p.spring : p.land;
    final extend = front ? p.land : p.spring;
    footX += (front ? -1 : 1) * (p.flight * 36 + extend * 28 + p.flight * depth * 17);
    footY -= altitude + p.flight * 31 + tuck * (height * .27 + 18);

    var ankle = Offset(footX, footY);
    var elbow = Offset(
      _mix(x, footX, .44) + 15 + 18 * bend + lift * p.walk * 23 + 28 * (fold + p.flight),
      _mix(y, footY, .5) + 8 * bend - fold * 11,
    );
    final knee = Offset(
      _mix(x, footX, .39) - 30 + 18 * bend - lift * p.walk * 18 - 18 * (fold + p.flight),
      _mix(y, footY, .34) + 5 * bend,
    );
    final hock = Offset(
      _mix(x, footX, .78) + 18 - 17 * bend + 12 * fold,
      _mix(y, footY, .72),
    );
    final wash = near && front ? p.groom : 0.0;
    if (wash != 0) {
      final paw = _washing();
      ankle = Offset(
        _mix(ankle.dx, paw.dx + 13 * size, wash) - 24 * math.sin(math.pi * wash),
        _mix(ankle.dy, paw.dy + 12 * size, wash),
      );
      elbow = Offset(
        _mix(elbow.dx, chest.dx + 37, wash),
        _mix(elbow.dy, chest.dy + 55 - 19 * p.wipe, wash),
      );
    }
    final points = [Offset(x, y), if (front) elbow else ...[knee, hock], ankle];
    if (p.roll != 0) {
      // Tuck, lift, then paddle on the back. The two sides reach the floor at slightly
      // different times as the chest turns over.
      final u = _ramp(p.roll, near ? .09 : 0, near ? 1 : .88);
      final pedal = depth * p.kick * (front ? 1 : -1);
      final up = (front ? 110 : 117) * (near ? .94 : 1.13);
      final goal = front
          ? [Offset(x + 27, y - 49), Offset(x + 29 + 18 * pedal, y - up + 25 * pedal)]
          : [
              Offset(x - 42, y - 50),
              Offset(x + 6, y - 78 + 13 * pedal),
              Offset(x - 11 + 26 * pedal, y - up + 29 * pedal),
            ];
      for (var i = 1; i < points.length; i++) {
        points[i] = Offset.lerp(points[i], goal[i - 1], u)! +
            Offset(math.sin(math.pi * u) * (front ? 39 : -35), 0);
      }
    }
    return _Limb(
      points,
      p.roll * (-145 + depth * p.kick * 22) -
          lift * p.walk * 27 -
          press * 14 -
          27 * fold -
          24 * p.flight +
          wash * (47 + 26 * p.wipe),
    );
  }

  /// The near paw at the tongue, then along the cheek and the ear.
  Offset _washing() {
    final _Build(:faceScale, :mouth) = build;
    final angle = headAngle * math.pi / 180;
    final u = _mix(-14, 38, p.wipe) * faceScale;
    final v = _mix(mouth + 16 + 6 * p.lick, -22, p.wipe) * faceScale;
    return head +
        Offset(
          u * math.cos(angle) - v * math.sin(angle),
          u * math.sin(angle) + v * math.cos(angle),
        );
  }
}

/// The outline of a leg that narrows from [radii] to [radii] around its joints.
String _limbPath(List<Offset> points, List<double> radii) {
  final outside = <Offset>[], inside = <Offset>[];
  for (var i = 0; i < points.length; i++) {
    final d = points[math.min(i + 1, points.length - 1)] - points[math.max(0, i - 1)];
    final r = radii[i] / math.max(1, d.distance);
    outside.add(points[i] + Offset(-d.dy * r, d.dx * r));
    inside.insert(0, points[i] + Offset(d.dy * r, -d.dx * r));
  }
  String at(Offset p) => '${p.dx} ${p.dy}';
  String curve(List<Offset> points) => [
        for (var i = 1; i < points.length - 1; i++)
          ' Q${at(points[i])} '
              '${at(i == points.length - 2 ? points[i + 1] : (points[i] + points[i + 1]) / 2)}',
      ].join();
  return 'M${at(outside.first)}${curve(outside)} L${at(inside.first)}${curve(inside)} '
      'A${radii[0]} ${radii[0]} 0 0 0 ${at(outside.first)}Z';
}

/// A piece of coat of the figure in profile.
AvatarSkin _skin(String d, String tone, [List<AvatarNode> decoration = const []]) =>
    AvatarSkin(d, tone, decoration, edge: 1.4, darkEdge: .24);

/// A leg with its paw.
class _Leg {
  _Leg(AvatarSpec spec, this.build, {required this.front, required this.near})
      : radii = [
          for (final radius in front ? const [23, 17, 12] : const [36, 31, 16, 12])
            radius * build.size,
        ] {
    final tone = near ? spec.base : AvatarInks.farTone(spec.base);
    _coat = _skin('M0 0', tone);
    final side = near ? AvatarSide.left : AvatarSide.right;
    final sock = front ? spec.markOf('sock:${side.name}') : null;
    _pads = AvatarNode(children: [
      for (final (x, y, r) in const [(-2, 0, 6), (-15, -6, 3), (-18, 0, 3), (-15, 6, 3)])
        AvatarNode.shape(
          AvatarShape.oval(x, y, r),
          fill: near ? AvatarInks.nose : AvatarInks.inside,
        ),
    ]);
    final foot = _skin(
      'M-16 -9 Q-9 -16 5 -15 Q16 -13 17 2 Q18 13 7 13 H-21 C-33 13 -33 1 -24 -5Z',
      tone,
      [
        if (sock != null)
          AvatarNode(at: AvatarMatrix.at(0, 13), children: [
            avatarPatch(
              sock,
              (x: 0, y: -16, w: build.paw * 2, h: 86),
              spec.markColor,
              onLimb: true,
            ),
          ]),
      ],
    );
    _paw = AvatarNode(children: [
      ...foot.nodes,
      AvatarNode.line('M-16 12 Q-20 8 -17 5 M-8 12 Q-11 8 -9 5', AvatarInks.inside, 1.6),
      _pads,
    ]);
    node = AvatarNode(children: [..._coat.nodes, _paw]);
  }

  final _Build build;
  final bool front, near;
  final List<double> radii;
  late final AvatarNode node;
  late final AvatarSkin _coat;
  late final AvatarNode _paw, _pads;

  void draw(_Limb limb, double roll) {
    _pads.opacity = math.max(0, roll * 2 - 1);
    final from = limb.points.first;
    final local = [for (final point in limb.points) point - from];
    node.at = AvatarMatrix.at(from.dx, from.dy);
    _coat.shape.d = _limbPath(local, radii);
    _paw.at =
        AvatarMatrix.at(local.last.dx, local.last.dy).turn(limb.angle).scale(build.size);
  }
}

/// The trunk with the chest and the flanks painted on it.
class _Trunk {
  _Trunk(AvatarSpec spec, this.build) {
    final color = spec.markColor;
    _chest = AvatarNode(children: [
      if (spec.bib != 'none')
        AvatarNode.path(
          spec.bib == 'ruff'
              ? 'M-94 -96 L31 -89 Q36 -36 8 -4 L21 -9 L-1 27 L8 24 L-24 72 L-150 83Z'
              : 'M-100 -96 L29 -81 Q36 -21 -27 73 L-170 99Z',
          color,
        ),
    ]);
    _flanks = {
      for (final side in [AvatarSide.left, AvatarSide.right])
        if (spec.markOf('flank_oval:${side.name}') case final mark?)
          side: AvatarNode(children: [
            avatarPatch(
              mark,
              (x: build.hip * .83, y: -build.rise * .34, w: build.hip, h: build.rise * .54),
              color,
            ),
          ]),
    };
    _coat = _skin('M0 0', spec.base, [_chest, ..._flanks.values]);
    node = AvatarNode(children: _coat.nodes);
  }

  final _Build build;
  late final AvatarNode node;
  late final AvatarNode _chest;
  late final Map<AvatarSide, AvatarNode> _flanks;
  late final AvatarSkin _coat;

  void draw(_Skeleton body, AvatarPose pose) {
    final r = build.radius;
    final along = body.pelvis - body.chest;
    final w = along.distance;
    node.at = AvatarMatrix.at(body.chest.dx, body.chest.dy)
        .turn(math.atan2(along.dy, along.dx) * 180 / math.pi);
    final roll = pose.roll;
    final h = r + 2 * pose.breath;
    // The narrow waist goes from the belly to the back as the animal turns over.
    final tuck = roll * r * .65;
    final fringe = build.long ? 'l9 -3 -12 23 10 -3 -8 19' : 'q3 17 -1 36';
    _coat.shape.d = 'M0 ${-h} C${w * .34} ${-h + 6 + tuck} ${w * .64} ${-r - 6 + tuck} $w ${-r} '
        'Q${w + r * .87} ${-r} ${w + r * .88} -18 $fringe '
        'C${w + r * .7} $r ${w + .1 * r} ${r + 2} ${w - r * .65} ${r * .75} '
        'Q${w * .52} ${r * .48 + tuck * .97} ${w * .32} ${h * .89} '
        'C${-h * .65} ${h * 1.35} ${-h * .99} ${h * .32} ${-h * .91} -12 '
        'Q${-h * .79} ${-h} 0 ${-h}Z';
    _chest.at =
        AvatarMatrix.at(-10 * pose.fore, 30 * pose.fore - r * roll * 1.6).scale(1, 1 - .35 * roll);
    for (final MapEntry(key: side, value: flank) in _flanks.entries) {
      final y = side == AvatarSide.left ? -r * roll * 1.75 : r * (1.9 - 1.6 * roll);
      flank.at = AvatarMatrix.at(w * .76 - side.sign * build.hip * .83, y + build.rise * .34);
    }
  }
}

/// A dog or a cat from the side, with its face turned to who looks.
class ProfileAvatarFigure implements AvatarFigure {
  ProfileAvatarFigure(this.spec) : _build = _Build(spec) {
    final stride = _build.stride;
    _trail = AvatarNode.line(
      [
        for (var x = -stride * 8; x < 1440; x += stride)
          'M$x 410h27m8 0h4 M${x + 64} 393h13 M${x + 85} 419h8',
      ].join(),
      AvatarInks.inside,
      3,
    );
    _toy = AvatarNode(children: [
      AvatarNode.shape(AvatarShape.oval(0, 0, 19), fill: AvatarInks.nose),
      AvatarNode.path(
        'M-16 -10 Q2 -7 4 -18 M-4 18 Q-2 7 16 10',
        null,
        stroke: AvatarInks.paper,
        width: 3,
      ),
    ]);
    _ball = AvatarNode(children: [
      AvatarNode.shape(_ballShadow, fill: AvatarInks.ground, opacity: .23),
      _toy,
    ]);
    _tongue = AvatarNode(children: [
      AvatarNode.path(
        'M-16 30 Q0 35 16 30 L14 49 Q11 62 0 62 Q-12 62 -14 49Z',
        AvatarInks.nose,
        stroke: AvatarInks.ink,
        width: 2.2,
      ),
      AvatarNode.path('M0 33v15', null, stroke: AvatarInks.ink, width: 2, opacity: .38),
    ]);
    _lick = AvatarNode(children: [
      AvatarNode.path(
        'M-8 0 Q0 -3 8 0 L6 18 Q2 25 -6 20Z',
        AvatarInks.nose,
        stroke: AvatarInks.ink,
        width: 1.4,
      ),
    ]);
    _face.muzzle.children.addAll([_tongue, _lick]);

    final tail = AvatarSkin(avatarTails[spec.tail]!, spec.tailTone, [
      if (spec.contrastTip) AvatarNode.shape(_tip, fill: AvatarInks.inverse(spec.tailTone)),
    ]);
    _tailShape = tail.shape;
    _tail = AvatarNode(children: tail.nodes);
    _head = AvatarNode(children: [_face.node]);
    final [farHind, farFore, nearHind, nearFore] = _legs;
    _nearFore = nearFore.node;
    _body = AvatarNode(children: [
      _tail, farHind.node, farFore.node, _trunk.node, nearHind.node, _nearFore, _head, //
    ]);
    // Room for a tall animal with its ears up.
    final extra = math.max(0.0, _build.height + _build.faceScale * 145 - 245);
    drawing = AvatarDrawing(
      AvatarNode(children: [
        _trail,
        _shadow = AvatarNode.shape(_shadowShape, fill: AvatarInks.ground),
        _ball,
        _body,
      ]),
      Rect.fromLTWH(-44, -26 - extra, 600, 510 + extra),
      stage: AvatarStage(tracks: _trail, body: _body, feet: const Offset(265, _ground)),
    );
    pose(AvatarPose());
  }

  final AvatarSpec spec;
  final _Build _build;
  @override
  late final AvatarDrawing drawing;

  late final AvatarFace _face = AvatarFace(spec, moving: true);
  late final _Trunk _trunk = _Trunk(spec, _build);
  late final List<_Leg> _legs = [
    for (final near in const [false, true])
      for (final front in const [false, true]) _Leg(spec, _build, front: front, near: near),
  ];
  late final AvatarTailCurve _tailCurve = AvatarTailCurve(avatarTails[spec.tail]!);
  late final AvatarTailCurve _tipCurve = AvatarTailCurve(avatarTailTips[spec.tail]!);
  late final AvatarShape _tip = AvatarShape(avatarTailTips[spec.tail]!);
  late final AvatarShape _tailShape;
  final _shadowShape = AvatarShape.oval(0, 0, 1);
  final _ballShadow = AvatarShape.oval(0, 0, 1);
  late final AvatarNode _trail, _shadow, _ball, _toy, _tongue, _lick, _tail, _head, _body;
  late final AvatarNode _nearFore;

  static void _oval(AvatarShape shape, double x, double y, double rx, double ry) =>
      shape.setOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2));

  @override
  void pose(AvatarPose pose) {
    final body = _Skeleton(_build, pose);
    final _Skeleton(:chest, :pelvis, :head, :ball) = body;

    _ball.visible = ball != null;
    if (ball != null) {
      _oval(_ballShadow, ball.at.dx, _ground, 22, 4);
      _toy.at = AvatarMatrix.at(ball.at.dx, ball.at.dy).turn(ball.angle);
    }
    // The paw that washes passes in front of the face.
    final last = pose.groom > .15 ? _nearFore : _head;
    if (!identical(_body.children.last, last)) {
      _body.children
        ..remove(last)
        ..add(last);
    }
    _lick
      ..visible = pose.lick != 0
      ..at = AvatarMatrix.at(0, _build.dog ? 30 : 14).scale(1, pose.lick);
    _tongue
      ..visible = pose.pant > 0
      ..at = AvatarMatrix.at(0, 30).scale(1, pose.pant).move(0, -30);

    // The ground runs as fast as the paws on it.
    final going = pose.walk + pose.run;
    _trail.opacity = going * .46;
    if (going != 0) {
      final phase = (pose.phase ?? 0) * (pose.run != 0 ? 2 : 1);
      _trail.at = AvatarMatrix.at(phase % 1 * _build.stride, 0);
    }
    _oval(
      _shadowShape,
      (chest.dx + pelvis.dx) / 2 - 8,
      _ground - 3,
      (pelvis.dx - chest.dx).abs() * .5 + 81 + pose.fore * 33 - body.altitude * .48,
      12,
    );
    _shadow.opacity = .16 - body.altitude * .00085;

    _tail.at = AvatarMatrix.at(pelvis.dx + 8, pelvis.dy - 12)
        .turn(body.tailAngle)
        .scale(_build.dog ? .8 : .93);
    _tailShape.d = _tailCurve.at(pose.sweep, pose.tip);
    if (spec.contrastTip) _tip.d = _tipCurve.at(pose.sweep, pose.tip);
    _head.at = AvatarMatrix.at(head.dx, head.dy)
        .turn(body.headAngle)
        .scale(_build.faceScale * .97, _build.faceScale);
    _trunk.draw(body, pose);
    for (final leg in _legs) {
      leg.draw(body.limb(front: leg.front, near: leg.near), pose.roll);
    }
    _face.pose(pose);
  }
}
