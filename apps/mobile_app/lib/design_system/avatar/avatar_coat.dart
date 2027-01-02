import 'dart:math' as math;
import 'dart:ui';

import '../tokens/avatar_inks.dart';
import 'avatar_scene.dart';
import 'avatar_spec.dart';

/// The pieces that the drawings of all the species are made of.

/// Up to this side a portrait is drawn with the few strokes that are still seen.
const avatarSmallSide = 52.0;

/// A piece of coat: the fill, what is painted on it (cut by its outline) and the edge.
class AvatarSkin {
  AvatarSkin(
    String d,
    String tone,
    List<AvatarNode> decoration, {
    double edge = 1.5,
    double darkEdge = .22,
  }) : shape = AvatarShape(d) {
    final dark = AvatarInks.isDark(tone);
    nodes = [
      AvatarNode.shape(shape, fill: AvatarInks.coat(tone)),
      AvatarNode(clip: shape, children: decoration),
      AvatarNode.shape(
        shape,
        stroke: dark ? AvatarInks.sage : AvatarInks.inside,
        width: edge,
        join: StrokeJoin.round,
        opacity: dark ? darkEdge : .74,
      ),
    ];
  }

  /// The edge of a small portrait.
  static const fewEdge = 4.0;

  final AvatarShape shape;
  late final List<AvatarNode> nodes;
}

/// Where a patch goes: its place on the animal's left, and the size of the region it
/// is moved in.
typedef AvatarRegion = ({double x, double y, double w, double h});

const _patches = {
  'eye_patch': 'M-23 -87 C-43 -52 -32 -23 -29 4 C-26 44 31 44 43 15 Q65 -21 44 -82Z',
  'half_muzzle': 'M-32 59 Q-42 11 -24 -2 C-9 -16 22 -6 33 -33 Q41 -48 88 -45 L86 62Z',
  'flank_oval': 'M-28 -29 C-15 -69 52 -74 59 -17 C69 38 32 70 -4 51 Q-46 28 -28 -29Z',
  'sock': 'M-54 -12 C-12 -7 -10 -27 13 -18 Q33 -10 54 -25 V46 H-54Z',
};

/// The patch in its place. [onLimb]: painted on a leg, that is not mirrored.
AvatarNode avatarPatch(
  AvatarMark mark,
  AvatarRegion region,
  Color color, {
  bool onLimb = false,
}) {
  final side = mark.side.sign;
  final mirror = onLimb ? side : 1;
  final scale = mark.scale / 100;
  return AvatarNode(
    at: AvatarMatrix.at(
      (side * region.x + mark.x * region.w / 100) * mirror,
      region.y + mark.y * region.h / 100,
    ).scale(scale * side * mirror, scale),
    children: [AvatarNode.path(_patches[mark.shape]!, color)],
  );
}

/// The base of a tail stays where it is and the rest bends more and more: every point
/// of the outline follows how far along the tail it is.
class AvatarTailCurve {
  AvatarTailCurve(this.path) {
    var x = 0.0, y = 0.0;
    for (final match in _command.allMatches(path)) {
      final letter = match[1]!;
      final numbers = [
        for (final text in match[2]!.trim().split(_space))
          if (text.isNotEmpty) double.parse(text),
      ];
      if (letter == 'H') numbers.add(y);
      if (letter == 'V') numbers.insert(0, x);
      _parts.add(letter == 'H' || letter == 'V' ? 'L' : letter);
      for (var i = 0; i < numbers.length; i += 2) {
        x = numbers[i];
        y = numbers[i + 1];
        _parts.add(Offset(x, y));
      }
    }
  }

  static final _command = RegExp('([A-Za-z])([^A-Za-z]*)');
  static final _space = RegExp(r'\s+');

  final String path;

  /// The letters and the points, in order.
  final _parts = <Object>[];

  String at(double sweep, double tip) {
    if (sweep == 0 && tip == 0) return path;
    return [
      for (final part in _parts)
        if (part is Offset) _bent(part, sweep, tip) else part,
    ].join(' ');
  }

  static String _bent(Offset point, double sweep, double tip) {
    double smooth(double t) => t <= 0 ? 0 : (t >= 1 ? 1 : t * t * (3 - 2 * t));
    final base = smooth((point.dx - 5) / 95);
    final end = smooth((point.dx - 5) / 45) * smooth((-point.dy - 8) / 65);
    final bent = _pivot(
      _pivot(point, -.33 * end * tip, const Offset(129, -38)),
      -.265 * base * sweep,
      Offset.zero,
    );
    return '${bent.dx.toStringAsFixed(2)} ${bent.dy.toStringAsFixed(2)}';
  }

  static Offset _pivot(Offset point, double angle, Offset around) {
    final cos = math.cos(angle), sin = math.sin(angle);
    final d = point - around;
    return around + Offset(d.dx * cos - d.dy * sin, d.dx * sin + d.dy * cos);
  }
}
