// The shapes are the designer's, one per line.
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter/widgets.dart';

import '../island/svg_path.dart';
import '../tokens/app_colors.dart';
import '../tokens/portrait_inks.dart';

/// The animals of the island: what stands in for a missing photo.
enum AnimalPortrait { cat, dog, bird }

/// A drawn animal on its coloured disc, [size] wide, cut by the disc as a photo is.
class AnimalPortraitDisc extends StatelessWidget {
  const AnimalPortraitDisc(this.portrait, {super.key, required this.size});

  final AnimalPortrait portrait;
  final double size;

  static Color groundOf(AnimalPortrait portrait) => AppBandColors.shown(switch (portrait) {
        AnimalPortrait.cat => AppBandColors.coral,
        AnimalPortrait.dog => AppBandColors.lagoon,
        AnimalPortrait.bird => AppBandColors.leaf,
      });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(
          child: ColoredBox(
            color: groundOf(portrait),
            child: CustomPaint(size: Size.square(size), painter: _PortraitPainter(portrait)),
          ),
        ),
      );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.portrait);

  final AnimalPortrait portrait;

  @override
  void paint(Canvas canvas, Size size) {
    // A little smaller than the disc, on its lower edge, so that the ears stay whole.
    canvas.translate(size.width * 0.06, size.height * 0.12);
    canvas.scale(size.width * 0.88 / 200);
    for (final shape in _shapes[portrait]!) {
      final paint = Paint()
        ..isAntiAlias = true
        ..color = shape.ink.color;
      if (shape.stroke > 0) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = shape.stroke
          ..strokeCap = StrokeCap.round;
      }
      final path = svgPath(shape.path);
      canvas.drawPath(shape.dy == 0 ? path : path.shift(Offset(0, shape.dy)), paint);
    }
  }

  @override
  bool shouldRepaint(_PortraitPainter old) => old.portrait != portrait;
}

class _Shape {
  const _Shape(this.path, this.ink, {this.stroke = 0, this.dy = 0});

  final String path;
  final PortraitInk ink;

  /// Width of the line; 0 = filled.
  final double stroke;
  final double dy;
}

const _shapes = <AnimalPortrait, List<_Shape>>{
  AnimalPortrait.cat: [
    _Shape('M38 200 C38 168 62 150 100 150 C138 150 162 168 162 200 Z', PortraitInk.catCoat),
    _Shape('M76 200 C76 176 86 160 100 160 C114 160 124 176 124 200 Z', PortraitInk.white),
    _Shape('M40 92 L46 26 Q48 18 56 23 L98 56 Z', PortraitInk.catEar, dy: -6),
    _Shape('M160 92 L154 26 Q152 18 144 23 L102 56 Z', PortraitInk.catEar, dy: -6),
    _Shape('M52 76 L55 40 L80 60 Z', PortraitInk.catInnerEar, dy: -6),
    _Shape('M148 76 L145 40 L120 60 Z', PortraitInk.catInnerEar, dy: -6),
    _Shape('M100 44 C146 44 172 70 172 104 C172 142 140 164 100 164 C60 164 28 142 28 104 C28 70 54 44 100 44 Z', PortraitInk.catCoat, dy: -6),
    _Shape('M100 46 L100 74', PortraitInk.catStripe, stroke: 7, dy: -6),
    _Shape('M82 50 L86 70', PortraitInk.catStripe, stroke: 6, dy: -6),
    _Shape('M118 50 L114 70', PortraitInk.catStripe, stroke: 6, dy: -6),
    _Shape('M31 104 L48 107 M34 122 L50 120', PortraitInk.catStripe, stroke: 6, dy: -6),
    _Shape('M169 104 L152 107 M166 122 L150 120', PortraitInk.catStripe, stroke: 6, dy: -6),
    _Shape('M100 100 C112 100 132 116 132 136 C132 152 118 162 100 162 C82 162 68 152 68 136 C68 116 88 100 100 100 Z', PortraitInk.white, dy: -6),
    _Shape('M52 102 a16 16 0 1 0 32 0 a16 16 0 1 0 -32 0 Z', PortraitInk.catEye, dy: -6),
    _Shape('M116 102 a16 16 0 1 0 32 0 a16 16 0 1 0 -32 0 Z', PortraitInk.catEye, dy: -6),
    _Shape('M60 102 a9 13 0 1 0 18 0 a9 13 0 1 0 -18 0 Z', PortraitInk.ink, dy: -6),
    _Shape('M122 102 a9 13 0 1 0 18 0 a9 13 0 1 0 -18 0 Z', PortraitInk.ink, dy: -6),
    _Shape('M68.8 96 a4.2 4.2 0 1 0 8.4 0 a4.2 4.2 0 1 0 -8.4 0 Z', PortraitInk.white, dy: -6),
    _Shape('M130.8 96 a4.2 4.2 0 1 0 8.4 0 a4.2 4.2 0 1 0 -8.4 0 Z', PortraitInk.white, dy: -6),
    _Shape('M91 123 Q100 119 109 123 Q106 132 100 133 Q94 132 91 123 Z', PortraitInk.catNose, dy: -6),
    _Shape('M100 133 L100 140 M100 140 Q93 149 85 143 M100 140 Q107 149 115 143', PortraitInk.ink, stroke: 3, dy: -6),
    _Shape('M74 136 L40 130 M74 142 L42 148 M126 136 L160 130 M126 142 L158 148', PortraitInk.white, stroke: 2.4, dy: -6),
  ],
  AnimalPortrait.dog: [
    _Shape('M44 184 a26 26 0 1 0 52 0 a26 26 0 1 0 -52 0 Z', PortraitInk.dogCurl),
    _Shape('M72 190 a28 28 0 1 0 56 0 a28 28 0 1 0 -56 0 Z', PortraitInk.dogCurl),
    _Shape('M104 184 a26 26 0 1 0 52 0 a26 26 0 1 0 -52 0 Z', PortraitInk.dogCurl),
    _Shape('M30 200 a22 22 0 1 0 44 0 a22 22 0 1 0 -44 0 Z', PortraitInk.dogCurl),
    _Shape('M126 200 a22 22 0 1 0 44 0 a22 22 0 1 0 -44 0 Z', PortraitInk.dogCurl),
    _Shape('M15 88 a21 21 0 1 0 42 0 a21 21 0 1 0 -42 0 Z', PortraitInk.dogEar),
    _Shape('M7 114 a23 23 0 1 0 46 0 a23 23 0 1 0 -46 0 Z', PortraitInk.dogEar),
    _Shape('M17 140 a21 21 0 1 0 42 0 a21 21 0 1 0 -42 0 Z', PortraitInk.dogEar),
    _Shape('M32 104 a18 18 0 1 0 36 0 a18 18 0 1 0 -36 0 Z', PortraitInk.dogEar),
    _Shape('M143 88 a21 21 0 1 0 42 0 a21 21 0 1 0 -42 0 Z', PortraitInk.dogEar),
    _Shape('M147 114 a23 23 0 1 0 46 0 a23 23 0 1 0 -46 0 Z', PortraitInk.dogEar),
    _Shape('M141 140 a21 21 0 1 0 42 0 a21 21 0 1 0 -42 0 Z', PortraitInk.dogEar),
    _Shape('M132 104 a18 18 0 1 0 36 0 a18 18 0 1 0 -36 0 Z', PortraitInk.dogEar),
    _Shape('M100 58 C134 58 152 82 152 110 C152 144 130 166 100 166 C70 166 48 144 48 110 C48 82 66 58 100 58 Z', PortraitInk.dogCoat),
    _Shape('M50 54 a22 22 0 1 0 44 0 a22 22 0 1 0 -44 0 Z', PortraitInk.dogCurl),
    _Shape('M74 42 a26 26 0 1 0 52 0 a26 26 0 1 0 -52 0 Z', PortraitInk.dogCurl),
    _Shape('M106 54 a22 22 0 1 0 44 0 a22 22 0 1 0 -44 0 Z', PortraitInk.dogCurl),
    _Shape('M67 70 a17 17 0 1 0 34 0 a17 17 0 1 0 -34 0 Z', PortraitInk.dogCurl),
    _Shape('M99 70 a17 17 0 1 0 34 0 a17 17 0 1 0 -34 0 Z', PortraitInk.dogCurl),
    _Shape('M84 66 a16 16 0 1 0 32 0 a16 16 0 1 0 -32 0 Z', PortraitInk.dogCurl),
    _Shape('M83 34 a9 9 0 1 0 18 0 a9 9 0 1 0 -18 0 Z', PortraitInk.dogCurlLight),
    _Shape('M113 46 a7 7 0 1 0 14 0 a7 7 0 1 0 -14 0 Z', PortraitInk.dogCurlLight),
    _Shape('M64 50 a6 6 0 1 0 12 0 a6 6 0 1 0 -12 0 Z', PortraitInk.dogCurlLight),
    _Shape('M100 104 C118 104 130 118 130 136 C130 154 117 164 100 164 C83 164 70 154 70 136 C70 118 82 104 100 104 Z', PortraitInk.dogMuzzle),
    _Shape('M66.5 100 a9.5 9.5 0 1 0 19 0 a9.5 9.5 0 1 0 -19 0 Z', PortraitInk.ink),
    _Shape('M114.5 100 a9.5 9.5 0 1 0 19 0 a9.5 9.5 0 1 0 -19 0 Z', PortraitInk.ink),
    _Shape('M75.8 96.5 a3.2 3.2 0 1 0 6.4 0 a3.2 3.2 0 1 0 -6.4 0 Z', PortraitInk.white),
    _Shape('M123.8 96.5 a3.2 3.2 0 1 0 6.4 0 a3.2 3.2 0 1 0 -6.4 0 Z', PortraitInk.white),
    _Shape('M64 86 Q75 78 87 85', PortraitInk.dogBrow, stroke: 3.5),
    _Shape('M136 86 Q125 78 113 85', PortraitInk.dogBrow, stroke: 3.5),
    _Shape('M86 120 Q100 110 114 120 Q112 133 100 134 Q88 133 86 120 Z', PortraitInk.ink),
    _Shape('M91 119.5 a4 2.2 0 1 0 8 0 a4 2.2 0 1 0 -8 0 Z', PortraitInk.dogNoseLight),
    _Shape('M90 143 Q100 152 110 143 L110 150 Q110 160 100 160 Q90 160 90 150 Z', PortraitInk.dogTongue),
    _Shape('M100 134 L100 141 M100 141 Q91 150 82 143 M100 141 Q109 150 118 143', PortraitInk.ink, stroke: 3),
  ],
  AnimalPortrait.bird: [
    _Shape('M112 108 L176 112 Q194 118 189 136 L170 204 L104 204 Z', PortraitInk.birdTail),
    _Shape('M150 138 L178 134 M148 160 L174 160 M146 182 L168 184', PortraitInk.birdTailLine, stroke: 4),
    _Shape('M112 96 C130 104 136 150 128 204 L52 204 C46 160 60 110 112 96 Z', PortraitInk.birdBody),
    _Shape('M74 150 q9 9 18 0 M96 150 q9 9 18 0', PortraitInk.birdScale, stroke: 3.2),
    _Shape('M64 172 q9 9 18 0 M86 172 q9 9 18 0 M106 172 q9 9 18 0', PortraitInk.birdScale, stroke: 3.2),
    _Shape('M70 194 q9 9 18 0 M92 194 q9 9 18 0', PortraitInk.birdScale, stroke: 3.2),
    _Shape('M42 80 a56 56 0 1 0 112 0 a56 56 0 1 0 -112 0 Z', PortraitInk.birdHead),
    _Shape('M98 34 q8 8 16 0 M118 44 q8 8 16 0 M130 62 q8 8 16 0 M108 54 q8 8 16 0 M132 84 q8 8 16 0', PortraitInk.birdHeadScale, stroke: 3),
    _Shape('M58 52 C84 44 112 60 112 86 C112 108 94 122 72 120 C58 118 48 108 46 96 Z', PortraitInk.birdMask),
    _Shape('M70 82 a14 14 0 1 0 28 0 a14 14 0 1 0 -28 0 Z', PortraitInk.birdEye),
    _Shape('M70 82 a14 14 0 1 0 28 0 a14 14 0 1 0 -28 0 Z', PortraitInk.ink, stroke: 2.6),
    _Shape('M76.5 82 a6.5 6.5 0 1 0 13 0 a6.5 6.5 0 1 0 -13 0 Z', PortraitInk.ink),
    _Shape('M83.6 78.5 a2.4 2.4 0 1 0 4.8 0 a2.4 2.4 0 1 0 -4.8 0 Z', PortraitInk.white),
    _Shape('M60 60 C34 62 18 84 24 112 C27 126 34 134 40 138 C38 122 44 112 58 108 C66 96 66 74 60 60 Z', PortraitInk.birdBeak),
    _Shape('M52 110 C56 122 50 134 40 138 C40 126 44 116 52 110 Z', PortraitInk.birdBeakLow),
    _Shape('M40 74 Q32 84 32 98', PortraitInk.birdBeakLight, stroke: 3.5),
    _Shape('M51 72 a3 3 0 1 0 6 0 a3 3 0 1 0 -6 0 Z', PortraitInk.birdBeakLight),
  ],
};
