// The shapes are the designer's, one per line.
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter/widgets.dart';

import '../island/svg_path.dart';
import '../tokens/app_colors.dart';
import '../tokens/portrait_inks.dart';
import 'animal_figure.dart';

/// The portrait of an [AnimalFigure] in colour, on its disc, [size] wide, cut by
/// the disc as a photo is: what stands in for a missing photo. No breed or species
/// of its own (owner, 25 Dec): anybody's dog, anybody's bird.
class AnimalPortraitDisc extends StatelessWidget {
  const AnimalPortraitDisc(this.figure, {super.key, required this.size});

  final AnimalFigure figure;
  final double size;

  static Color groundOf(AnimalFigure figure) => AppBandColors.shown(switch (figure) {
        AnimalFigure.cat || AnimalFigure.rabbit || AnimalFigure.reptile => AppBandColors.coral,
        AnimalFigure.dog ||
        AnimalFigure.fish ||
        AnimalFigure.turtle ||
        AnimalFigure.largeMammal =>
          AppBandColors.lagoon,
        AnimalFigure.smallMammal || AnimalFigure.invertebrate => AppBandColors.leaf,
        AnimalFigure.bird || AnimalFigure.amphibian || AnimalFigure.paw => AppBandColors.sunny,
      });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(
          child: ColoredBox(
            color: groundOf(figure),
            child: CustomPaint(size: Size.square(size), painter: _PortraitPainter(figure)),
          ),
        ),
      );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.figure);

  final AnimalFigure figure;

  @override
  void paint(Canvas canvas, Size size) {
    // A little smaller than the disc, on its lower edge, so that the ears stay whole.
    canvas.translate(size.width * 0.06, size.height * 0.12);
    canvas.scale(size.width * 0.88 / 200);
    for (final shape in _shapes[figure]!) {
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
      if (shape.pair) {
        canvas
          ..save()
          ..translate(200, 0)
          ..scale(-1, 1)
          ..drawPath(path, paint)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_PortraitPainter old) => old.figure != figure;
}

class _Shape {
  const _Shape(this.path, this.ink, {this.stroke = 0, this.dy = 0, this.pair = false});

  /// An oval around ([x], [y]), as wide as high without [ry].
  const _Shape.oval(num x, num y, num rx, this.ink, {num? ry, this.pair = false})
      : path = 'M${x - rx} $y a$rx ${ry ?? rx} 0 1 0 ${2 * rx} 0 a$rx ${ry ?? rx} 0 1 0 ${-2 * rx} 0 Z',
        stroke = 0,
        dy = 0;

  final String path;
  final PortraitInk ink;

  /// Width of the line; 0 = filled.
  final double stroke;
  final double dy;

  /// Drawn on the other side of the face too, as in a mirror.
  final bool pair;
}

const _shapes = <AnimalFigure, List<_Shape>>{
  AnimalFigure.cat: [
    _Shape('M38 200 C38 168 62 150 100 150 C138 150 162 168 162 200 Z', PortraitInk.catCoat),
    _Shape('M76 200 C76 176 86 160 100 160 C114 160 124 176 124 200 Z', PortraitInk.white),
    _Shape('M40 92 L46 26 Q48 18 56 23 L98 56 Z', PortraitInk.catEar, dy: -6),
    _Shape('M160 92 L154 26 Q152 18 144 23 L102 56 Z', PortraitInk.catEar, dy: -6),
    _Shape('M52 76 L55 40 L80 60 Z', PortraitInk.innerEar, dy: -6),
    _Shape('M148 76 L145 40 L120 60 Z', PortraitInk.innerEar, dy: -6),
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
  AnimalFigure.dog: [
    _Shape('M42 200 C42 170 64 150 100 150 C136 150 158 170 158 200 Z', PortraitInk.dogCoat),
    _Shape('M74 200 C76 178 86 164 100 164 C114 164 124 178 126 200 Z', PortraitInk.dogMuzzle),
    _Shape('M100 34 C140 34 160 62 160 98 C160 138 134 162 100 162 C66 162 40 138 40 98 C40 62 60 34 100 34 Z', PortraitInk.dogCoat),
    _Shape('M70 42 C52 32 30 46 22 76 C16 102 20 124 33 126 C47 126 52 102 60 84 C66 70 78 56 70 42 Z', PortraitInk.dogEar, pair: true),
    _Shape('M100 98 C120 98 136 114 136 134 C136 152 118 162 100 162 C82 162 64 152 64 134 C64 114 80 98 100 98 Z', PortraitInk.dogMuzzle),
    _Shape('M66 76 Q75 69 85 74', PortraitInk.dogBrow, stroke: 3.5, pair: true),
    _Shape.oval(76, 94, 10, PortraitInk.ink, pair: true),
    _Shape.oval(80, 90, 3.4, PortraitInk.white),
    _Shape.oval(128, 90, 3.4, PortraitInk.white),
    _Shape('M85 114 Q100 104 115 114 Q113 128 100 129 Q87 128 85 114 Z', PortraitInk.ink),
    _Shape.oval(95, 113.5, 4, PortraitInk.dogNoseLight, ry: 2.2),
    _Shape('M90 140 Q100 149 110 140 L110 147 Q110 158 100 158 Q90 158 90 147 Z', PortraitInk.tongue),
    _Shape('M100 129 L100 138 M100 138 Q91 147 82 140 M100 138 Q109 147 118 140', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.rabbit: [
    _Shape('M46 200 C46 174 66 156 100 156 C134 156 154 174 154 200 Z', PortraitInk.rabbitCoat),
    _Shape('M78 200 C78 180 88 168 100 168 C112 168 122 180 122 200 Z', PortraitInk.white),
    _Shape('M94 78 C97 50 92 14 80 -4 C73 -14 59 -11 56 2 C51 28 58 62 72 84 Z', PortraitInk.rabbitCoat, pair: true),
    _Shape('M86 72 C87 50 84 26 76 10 C72 3 65 5 64 12 C62 32 67 56 76 74 Z', PortraitInk.innerEar, pair: true),
    _Shape('M100 62 C136 62 156 86 156 114 C156 146 132 164 100 164 C68 164 44 146 44 114 C44 86 64 62 100 62 Z', PortraitInk.rabbitCoat),
    _Shape.oval(85, 138, 21, PortraitInk.white, ry: 19, pair: true),
    _Shape.oval(72, 104, 10.5, PortraitInk.ink, ry: 12, pair: true),
    _Shape.oval(76, 99, 3.6, PortraitInk.white),
    _Shape.oval(132, 99, 3.6, PortraitInk.white),
    _Shape('M91 122 Q100 118 109 122 Q106 131 100 132 Q94 131 91 122 Z', PortraitInk.catNose),
    _Shape('M100 132 L100 139 M100 139 Q93 147 85 142 M100 139 Q107 147 115 142', PortraitInk.ink, stroke: 3),
    _Shape('M72 134 L40 128 M72 141 L42 147', PortraitInk.white, stroke: 2.4, pair: true),
  ],
  AnimalFigure.smallMammal: [
    _Shape('M36 200 C36 168 60 150 100 150 C140 150 164 168 164 200 Z', PortraitInk.hamsterCoat),
    _Shape('M62 200 C62 174 78 158 100 158 C122 158 138 174 138 200 Z', PortraitInk.white),
    _Shape.oval(54, 58, 20, PortraitInk.hamsterCoat, pair: true),
    _Shape.oval(56, 60, 11, PortraitInk.innerEar, pair: true),
    _Shape('M100 44 C140 44 162 70 168 106 C174 144 142 164 100 164 C58 164 26 144 32 106 C38 70 60 44 100 44 Z', PortraitInk.hamsterCoat),
    _Shape('M100 96 C112 88 134 98 148 110 C162 124 152 162 100 162 C48 162 38 124 52 110 C66 98 88 88 100 96 Z', PortraitInk.white),
    _Shape('M100 46 L100 74', PortraitInk.hamsterStripe, stroke: 8),
    _Shape.oval(68, 98, 10.5, PortraitInk.ink, pair: true),
    _Shape.oval(72, 94, 3.6, PortraitInk.white),
    _Shape.oval(136, 94, 3.6, PortraitInk.white),
    _Shape('M93 114 Q100 111 107 114 Q105 121 100 122 Q95 121 93 114 Z', PortraitInk.catNose),
    _Shape('M100 122 L100 130 M100 130 Q93 138 85 133 M100 130 Q107 138 115 133', PortraitInk.ink, stroke: 3),
    _Shape.oval(82, 180, 10, PortraitInk.innerEar, ry: 7, pair: true),
  ],
  AnimalFigure.bird: [
    _Shape('M44 200 C42 168 62 146 100 146 C138 146 158 168 156 200 Z', PortraitInk.birdCoat),
    _Shape('M70 200 C70 172 82 154 100 154 C118 154 130 172 130 200 Z', PortraitInk.birdBreast),
    _Shape('M44 200 C38 182 44 166 58 160 C68 172 70 186 68 200 Z', PortraitInk.birdWing, pair: true),
    _Shape('M96 50 C82 44 76 30 80 18 C92 20 100 30 102 42 C104 28 112 18 124 18 C126 32 118 46 106 52 Z', PortraitInk.birdWing),
    _Shape.oval(100, 98, 58, PortraitInk.birdCoat),
    _Shape('M100 80 C108 66 140 68 144 94 C148 124 124 150 100 150 C76 150 52 124 56 94 C60 68 92 66 100 80 Z', PortraitInk.birdBreast),
    _Shape.oval(76, 96, 10.5, PortraitInk.ink, pair: true),
    _Shape.oval(80, 92, 3.6, PortraitInk.white),
    _Shape.oval(128, 92, 3.6, PortraitInk.white),
    _Shape('M84 112 Q100 98 116 112 Q110 118 100 118 Q90 118 84 112 Z', PortraitInk.birdBeak),
    _Shape('M84 112 Q92 119 100 119 Q108 119 116 112 Q112 130 100 136 Q88 130 84 112 Z', PortraitInk.birdBeakLow),
    _Shape('M92 172 q8 8 16 0 M84 186 q8 8 16 0 M100 186 q8 8 16 0', PortraitInk.birdFeather, stroke: 3.2),
  ],
  AnimalFigure.reptile: [
    _Shape('M136 196 C188 198 204 148 188 122 C176 104 156 114 164 130', PortraitInk.lizardDark, stroke: 15),
    _Shape('M108 48 C146 50 162 90 168 126 C172 154 174 178 176 204 L62 204 C62 180 70 162 76 146 Z', PortraitInk.lizardCoat),
    _Shape('M16 108 C14 90 32 82 50 72 C70 50 100 40 124 52 C148 66 148 104 124 126 C106 144 80 150 54 146 C30 142 18 128 16 108 Z', PortraitInk.lizardCoat),
    _Shape('M19 120 C42 132 76 132 98 118 C110 140 102 176 100 204 L62 204 C62 180 70 162 74 148 C50 150 26 142 19 120 Z', PortraitInk.lizardBelly),
    _Shape('M132 166 C112 166 98 180 96 206', PortraitInk.lizardDark, stroke: 14),
    _Shape('M19 119 C42 132 76 132 98 116', PortraitInk.ink, stroke: 3),
    _Shape.oval(30, 98, 2.6, PortraitInk.ink),
    _Shape.oval(84, 82, 17, PortraitInk.catEye),
    _Shape.oval(83, 82, 8, PortraitInk.ink, ry: 12),
    _Shape.oval(86.5, 76, 3.8, PortraitInk.white),
    _Shape.oval(119, 72, 5.5, PortraitInk.lizardDark),
    _Shape.oval(131, 96, 7, PortraitInk.lizardDark),
    _Shape.oval(146, 122, 8, PortraitInk.lizardDark),
    _Shape.oval(122, 138, 6, PortraitInk.lizardDark),
    _Shape.oval(156, 152, 7, PortraitInk.lizardDark),
  ],
  AnimalFigure.turtle: [
    _Shape('M52 120 C56 150 76 160 104 158', PortraitInk.turtleDark, stroke: 34),
    _Shape('M136 204 L136 156 L176 156 L170 204 Z', PortraitInk.turtleDark),
    _Shape('M74 204 L70 156 L112 156 L112 204 Z', PortraitInk.turtleSkin),
    _Shape('M66 156 C64 88 90 44 130 44 C170 44 194 88 192 156 Z', PortraitInk.shell),
    _Shape('M116 48 L102 92 L116 124 L148 124 L160 92 L146 48 M102 92 L74 100 M160 92 L186 100 M116 124 L106 152 M148 124 L156 152', PortraitInk.shellRim, stroke: 6),
    _Shape('M70 157 L188 157', PortraitInk.shellRim, stroke: 16),
    _Shape('M52 60 C80 60 96 78 96 100 C96 124 78 138 52 138 C26 138 8 124 8 100 C8 78 24 60 52 60 Z', PortraitInk.turtleSkin),
    _Shape.oval(33, 94, 10, PortraitInk.ink),
    _Shape.oval(71, 94, 10, PortraitInk.ink),
    _Shape.oval(37, 90, 3.4, PortraitInk.white),
    _Shape.oval(75, 90, 3.4, PortraitInk.white),
    _Shape.oval(48, 105, 1.8, PortraitInk.ink),
    _Shape.oval(56, 105, 1.8, PortraitInk.ink),
    _Shape('M36 115 Q52 128 68 115', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.fish: [
    _Shape('M34 204 C26 184 44 176 34 154 M52 204 C46 190 58 184 52 172', PortraitInk.weed, stroke: 9),
    _Shape('M176 204 C184 188 168 180 176 162', PortraitInk.weed, stroke: 9),
    _Shape('M138 96 C158 76 180 60 192 62 C200 66 186 88 186 100 C186 112 200 134 192 138 C180 140 158 124 138 104 Z', PortraitInk.fishFin),
    _Shape('M66 62 C80 32 116 28 136 40 C128 50 130 62 134 74 Z', PortraitInk.fishFin),
    _Shape('M84 136 C88 156 104 166 120 164 C118 152 120 142 124 132 Z', PortraitInk.fishFin),
    _Shape('M8 102 C20 68 50 50 84 52 C116 54 142 76 154 100 C142 124 116 146 84 148 C50 150 20 134 8 102 Z', PortraitInk.fishCoat),
    _Shape('M12 112 C40 128 100 130 146 112 C132 132 110 146 84 148 C52 150 24 136 12 112 Z', PortraitInk.fishBelly),
    _Shape('M84 74 Q100 100 84 126', PortraitInk.fishFin, stroke: 5),
    _Shape('M98 92 C112 86 126 92 128 102 C122 112 108 114 98 108 Z', PortraitInk.fishFin),
    _Shape.oval(50, 88, 16, PortraitInk.white),
    _Shape.oval(48, 88, 9.5, PortraitInk.ink),
    _Shape.oval(52, 84, 3.6, PortraitInk.white),
    _Shape('M14 110 Q24 116 32 109', PortraitInk.ink, stroke: 3),
    _Shape.oval(20, 48, 7, PortraitInk.bubble),
    _Shape.oval(36, 26, 5, PortraitInk.bubble),
  ],
  AnimalFigure.amphibian: [
    _Shape('M34 204 C32 172 58 150 100 150 C142 150 168 172 166 204 Z', PortraitInk.frogCoat),
    _Shape('M66 204 C64 176 80 160 100 160 C120 160 136 176 134 204 Z', PortraitInk.frogBelly),
    _Shape.oval(58, 62, 29, PortraitInk.frogCoat, pair: true),
    _Shape('M100 62 C146 62 178 88 178 116 C178 146 144 164 100 164 C56 164 22 146 22 116 C22 88 54 62 100 62 Z', PortraitInk.frogCoat),
    _Shape('M24 126 C48 140 152 140 176 126 C170 150 140 164 100 164 C60 164 30 150 24 126 Z', PortraitInk.frogBelly),
    _Shape.oval(58, 60, 20, PortraitInk.white, pair: true),
    _Shape.oval(60, 61, 12, PortraitInk.ink, pair: true),
    _Shape.oval(64, 56, 4.2, PortraitInk.white),
    _Shape.oval(144, 56, 4.2, PortraitInk.white),
    _Shape.oval(93, 102, 2.4, PortraitInk.ink, pair: true),
    _Shape('M36 122 Q68 140 100 140 Q132 140 164 122', PortraitInk.ink, stroke: 3.4),
    _Shape.oval(40, 112, 9, PortraitInk.catNose, ry: 6, pair: true),
  ],
  AnimalFigure.largeMammal: [
    _Shape('M44 204 C46 160 56 120 70 90 L130 90 C144 120 154 160 156 204 Z', PortraitInk.horseCoat),
    _Shape('M62 60 C42 86 34 130 38 172 C54 162 62 140 66 116 Z', PortraitInk.horseMane, pair: true),
    _Shape('M66 52 C54 36 54 12 62 0 C78 6 90 24 90 42 Z', PortraitInk.horseCoat, pair: true),
    _Shape('M70 42 C64 32 62 20 65 12 C74 18 80 28 82 38 Z', PortraitInk.innerEar, pair: true),
    _Shape('M100 28 C130 28 146 50 145 80 C144 108 136 124 136 146 C136 168 120 180 100 180 C80 180 64 168 64 146 C64 124 56 108 55 80 C54 50 70 28 100 28 Z', PortraitInk.horseCoat),
    _Shape('M100 126 C124 126 138 136 138 152 C138 172 120 182 100 182 C80 182 62 172 62 152 C62 136 76 126 100 126 Z', PortraitInk.horseMuzzle),
    _Shape('M76 34 C82 16 118 16 124 34 C126 54 114 66 104 84 C98 70 78 58 76 34 Z', PortraitInk.horseMane),
    _Shape.oval(70, 92, 9.5, PortraitInk.ink, ry: 11, pair: true),
    _Shape.oval(74, 87, 3.4, PortraitInk.white),
    _Shape.oval(134, 87, 3.4, PortraitInk.white),
    _Shape.oval(83, 148, 5, PortraitInk.ink, ry: 6, pair: true),
    _Shape('M82 166 Q100 175 118 166', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.invertebrate: [
    _Shape('M46 110 L34 66 M66 108 L72 62', PortraitInk.snailSkin, stroke: 8),
    _Shape('M20 124 C22 104 42 96 58 100 C78 104 82 122 82 142 C100 164 160 160 192 190 L192 206 L36 206 C24 184 18 150 20 124 Z', PortraitInk.snailSkin),
    _Shape.oval(126, 110, 58, PortraitInk.snailShell),
    _Shape('M126 166 C94 166 72 142 74 112 C76 84 100 66 126 68 C150 70 168 90 166 112 C164 134 146 146 128 144 C110 142 98 128 100 114 C102 100 114 92 126 94 C138 96 144 106 142 114 C140 122 132 124 126 120', PortraitInk.snailSpiral, stroke: 7),
    _Shape.oval(33, 58, 14, PortraitInk.white),
    _Shape.oval(73, 54, 14, PortraitInk.white),
    _Shape.oval(33, 59, 8.5, PortraitInk.ink),
    _Shape.oval(73, 55, 8.5, PortraitInk.ink),
    _Shape.oval(36, 55, 3.2, PortraitInk.white),
    _Shape.oval(76, 51, 3.2, PortraitInk.white),
    _Shape('M32 134 Q44 146 58 136', PortraitInk.ink, stroke: 3),
    _Shape.oval(28, 126, 6, PortraitInk.catNose, ry: 4),
    _Shape.oval(61, 126, 6, PortraitInk.catNose, ry: 4),
  ],
  AnimalFigure.paw: [
    _Shape('M58 204 C62 180 60 164 52 146 L148 146 C140 164 138 180 142 204 Z', PortraitInk.pawCoat),
    _Shape.oval(48, 88, 24, PortraitInk.pawCoat, ry: 30, pair: true),
    _Shape.oval(80, 56, 24, PortraitInk.pawCoat, ry: 31, pair: true),
    _Shape('M100 70 C140 70 160 98 160 128 C160 156 134 170 100 170 C66 170 40 156 40 128 C40 98 60 70 100 70 Z', PortraitInk.pawCoat),
    _Shape.oval(49, 88, 12, PortraitInk.innerEar, ry: 16, pair: true),
    _Shape.oval(80, 54, 12, PortraitInk.innerEar, ry: 17, pair: true),
    _Shape('M100 98 C116 98 120 110 130 120 C142 132 136 152 120 152 C112 152 108 148 100 148 C92 148 88 152 80 152 C64 152 58 132 70 120 C80 110 84 98 100 98 Z', PortraitInk.innerEar),
  ],
};
