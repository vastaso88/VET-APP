import 'package:flutter/widgets.dart';

import '../island/svg_path.dart';
import '../tokens/icon_inks.dart';

part 'island_icon_shapes.dart';

/// One of the drawn icons, [size] wide, in the colours of the island. It says
/// nothing to a screen reader: the words are beside it.
class IslandIconPicture extends StatelessWidget {
  const IslandIconPicture(this.icon, {super.key, required this.size});

  final IslandIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size.square(size), painter: _IconPainter(icon)),
      );
}

/// A drawn icon on its disc, [size] wide. Without a [color] the disc is paper.
class IslandIconDisc extends StatelessWidget {
  const IslandIconDisc(this.icon, {super.key, required this.size, this.color});

  final IslandIcon icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? IconInk.paper.color),
        child: IslandIconPicture(icon, size: size * 0.66),
      );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon);

  final IslandIcon icon;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    for (final (path, ink, stroke) in icon._shapes) {
      final paint = Paint()..color = ink.color;
      if (stroke > 0) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.drawPath(svgPath(path), paint);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon;
}
