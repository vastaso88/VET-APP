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
        AnimalFigure.cat ||
        AnimalFigure.rabbit ||
        AnimalFigure.reptile ||
        AnimalFigure.ferret ||
        AnimalFigure.goat ||
        AnimalFigure.parrot ||
        AnimalFigure.degu ||
        AnimalFigure.salamander ||
        AnimalFigure.porcupine ||
        AnimalFigure.scorpion =>
          AppBandColors.coral,
        AnimalFigure.dog ||
        AnimalFigure.fish ||
        AnimalFigure.turtle ||
        AnimalFigure.horse ||
        AnimalFigure.hen ||
        AnimalFigure.waterfowl ||
        AnimalFigure.tarantula ||
        AnimalFigure.gerbil ||
        AnimalFigure.squirrel ||
        AnimalFigure.axolotl ||
        AnimalFigure.hermitCrab =>
          AppBandColors.lagoon,
        AnimalFigure.smallMammal ||
        AnimalFigure.snail ||
        AnimalFigure.snake ||
        AnimalFigure.sheep ||
        AnimalFigure.hedgehog ||
        AnimalFigure.sugarGlider ||
        AnimalFigure.alpaca =>
          AppBandColors.leaf,
        AnimalFigure.bird ||
        AnimalFigure.frog ||
        AnimalFigure.guineaPig ||
        AnimalFigure.pig ||
        AnimalFigure.paw ||
        AnimalFigure.mouse ||
        AnimalFigure.chinchilla ||
        AnimalFigure.mantis =>
          AppBandColors.sunny,
      });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(
          child: ColoredBox(
            color: groundOf(figure),
            child: AnimalPortrait(figure, size: size),
          ),
        ),
      );
}

/// The portrait alone, that rises from its lower edge: on a wide band of the colour
/// of its disc ([AnimalPortraitDisc.groundOf]).
class AnimalPortrait extends StatelessWidget {
  const AnimalPortrait(this.figure, {super.key, required this.size});

  final AnimalFigure figure;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRect(
          child: CustomPaint(size: Size.square(size), painter: _PortraitPainter(figure)),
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
    _Shape('M66 156 C62 90 88 44 126 44 C162 44 186 82 186 126 C186 146 178 156 164 156 Z', PortraitInk.shell),
    _Shape('M112 48 L98 90 L112 122 L142 122 L154 90 L140 48 M98 90 L72 98 M154 90 L180 98 M112 122 L104 152 M142 122 L150 152', PortraitInk.shellRim, stroke: 6),
    _Shape('M70 157 L168 157', PortraitInk.shellRim, stroke: 16),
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
  AnimalFigure.frog: [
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
  AnimalFigure.horse: [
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
  AnimalFigure.snail: [
    _Shape('M46 110 L34 66 M66 108 L72 62', PortraitInk.snailSkin, stroke: 8),
    _Shape('M20 124 C22 104 42 96 58 100 C78 104 82 122 82 142 C100 164 160 162 198 206 L36 206 C24 184 18 150 20 124 Z', PortraitInk.snailSkin),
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
  AnimalFigure.guineaPig: [
    _Shape('M30 204 C30 170 58 148 100 148 C142 148 170 170 170 204 Z', PortraitInk.cavyCoat),
    _Shape('M70 204 C70 176 82 160 100 160 C118 160 130 176 130 204 Z', PortraitInk.white),
    _Shape('M62 62 C44 50 22 58 18 78 C16 96 32 106 50 98 Z', PortraitInk.cavyDark, pair: true),
    _Shape('M56 70 C44 62 30 68 28 80 C28 90 38 94 50 90 Z', PortraitInk.innerEar, pair: true),
    _Shape('M100 38 C134 38 156 62 164 98 C172 140 142 166 100 166 C58 166 28 140 36 98 C44 62 66 38 100 38 Z', PortraitInk.cavyCoat),
    _Shape('M112 39 C140 43 158 66 164 98 C168 120 162 138 150 150 C132 138 122 120 118 96 C116 76 112 56 112 39 Z', PortraitInk.cavyDark),
    _Shape('M90 39 C97 37 105 37 113 39 C113 66 118 92 128 104 C146 122 136 166 100 166 C64 166 54 122 72 104 C82 92 89 66 90 39 Z', PortraitInk.white),
    _Shape.oval(66, 96, 10.5, PortraitInk.ink, pair: true),
    _Shape.oval(70, 92, 3.6, PortraitInk.white),
    _Shape.oval(138, 92, 3.6, PortraitInk.white),
    _Shape('M88 120 Q100 114 112 120 Q108 131 100 132 Q92 131 88 120 Z', PortraitInk.catNose),
    _Shape('M100 132 L100 140 M100 140 Q92 149 83 143 M100 140 Q108 149 117 143', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.ferret: [
    _Shape('M52 204 C52 170 66 146 100 146 C134 146 148 170 148 204 Z', PortraitInk.ferretCoat),
    _Shape('M76 204 C76 176 84 160 100 160 C116 160 124 176 124 204 Z', PortraitInk.ferretFace),
    _Shape.oval(56, 62, 17, PortraitInk.ferretFace, pair: true),
    _Shape.oval(58, 64, 10, PortraitInk.innerEar, pair: true),
    _Shape('M100 42 C136 42 160 66 160 96 C160 126 122 164 100 164 C78 164 40 126 40 96 C40 66 64 42 100 42 Z', PortraitInk.ferretCoat),
    _Shape('M100 74 C126 66 154 78 158 102 C150 130 118 164 100 164 C82 164 50 130 42 102 C46 78 74 66 100 74 Z', PortraitInk.ferretFace),
    _Shape('M42 96 C52 74 84 78 100 92 C116 78 148 74 158 96 C156 116 124 122 100 106 C76 122 44 116 42 96 Z', PortraitInk.ferretMask),
    _Shape.oval(73, 99, 10, PortraitInk.ink, pair: true),
    _Shape.oval(77, 95, 3.6, PortraitInk.white),
    _Shape.oval(131, 95, 3.6, PortraitInk.white),
    _Shape('M90 124 Q100 119 110 124 Q107 134 100 135 Q93 134 90 124 Z', PortraitInk.catNose),
    _Shape('M100 135 L100 142 M100 142 Q93 150 85 145 M100 142 Q107 150 115 145', PortraitInk.ink, stroke: 3),
    _Shape('M78 136 L50 132 M78 142 L52 146', PortraitInk.white, stroke: 2.4, pair: true),
  ],
  AnimalFigure.hen: [
    _Shape('M36 204 C34 166 60 144 100 144 C140 144 166 166 164 204 Z', PortraitInk.henCoat),
    _Shape('M36 204 C28 184 36 164 54 156 C68 170 70 188 66 204 Z', PortraitInk.henDark, pair: true),
    _Shape('M80 58 C66 44 66 24 80 22 C88 22 90 28 91 34 C90 18 96 8 104 10 C114 12 114 24 111 34 C116 24 128 22 132 32 C136 44 128 54 118 60 Z', PortraitInk.henComb),
    _Shape('M100 46 C132 46 150 70 150 98 C150 128 146 150 158 172 L42 172 C54 150 50 128 50 98 C50 70 68 46 100 46 Z', PortraitInk.henCoat),
    _Shape('M88 120 C76 126 76 150 87 152 C97 152 99 136 98 122 Z', PortraitInk.henComb, pair: true),
    _Shape.oval(75, 92, 10, PortraitInk.ink, pair: true),
    _Shape.oval(79, 88, 3.4, PortraitInk.white),
    _Shape.oval(129, 88, 3.4, PortraitInk.white),
    _Shape('M82 108 Q100 92 118 108 Q112 115 100 115 Q88 115 82 108 Z', PortraitInk.henBeak),
    _Shape('M82 108 Q91 116 100 116 Q109 116 118 108 Q113 126 100 132 Q87 126 82 108 Z', PortraitInk.birdBeak),
    _Shape('M92 172 q8 8 16 0 M80 186 q8 8 16 0 M104 186 q8 8 16 0', PortraitInk.henDark, stroke: 3.2),
  ],
  AnimalFigure.snake: [
    _Shape('M18 190 C70 208 180 208 180 174 C180 142 72 172 72 134 C72 104 138 116 134 70', PortraitInk.snakeCoat, stroke: 38),
    _Shape('M40 178 L36 204 M84 184 L82 206 M130 184 L134 206 M160 164 L186 156 M128 142 L120 168 M84 142 L68 160 M80 112 L96 126 M116 96 L136 110', PortraitInk.snakeDark, stroke: 9),
    _Shape('M62 62 L38 66 M38 66 L26 58 M38 66 L28 76', PortraitInk.henComb, stroke: 4),
    _Shape('M52 62 C50 40 82 22 114 24 C142 26 156 44 154 66 C150 88 122 94 98 90 C72 86 54 78 52 62 Z', PortraitInk.snakeCoat),
    _Shape('M54 68 C72 78 94 80 114 76 C124 82 122 90 116 92 C92 94 60 86 54 68 Z', PortraitInk.snakeBelly),
    _Shape('M54 67 C72 78 96 80 118 72', PortraitInk.ink, stroke: 3),
    _Shape('M124 26 C142 30 152 44 152 60 C140 58 126 44 124 26 Z', PortraitInk.snakeDark),
    _Shape.oval(98, 50, 14, PortraitInk.catEye),
    _Shape.oval(97, 50, 6, PortraitInk.ink, ry: 10.5),
    _Shape.oval(100, 45, 3.4, PortraitInk.white),
    _Shape.oval(66, 56, 2.4, PortraitInk.ink),
  ],
  AnimalFigure.pig: [
    _Shape('M36 204 C36 170 60 150 100 150 C140 150 164 170 164 204 Z', PortraitInk.pigCoat),
    _Shape('M66 58 C54 34 34 28 24 34 C20 56 26 82 46 92 Z', PortraitInk.pigDark, pair: true),
    _Shape('M100 40 C142 40 168 68 168 104 C168 142 138 164 100 164 C62 164 32 142 32 104 C32 68 58 40 100 40 Z', PortraitInk.pigCoat),
    _Shape('M68 50 C56 36 40 32 32 38 C32 54 38 70 50 78 C60 72 66 62 68 50 Z', PortraitInk.pigDark, pair: true),
    _Shape.oval(48, 124, 11, PortraitInk.catNose, ry: 8, pair: true),
    _Shape.oval(68, 98, 10, PortraitInk.ink, pair: true),
    _Shape.oval(72, 94, 3.4, PortraitInk.white),
    _Shape.oval(136, 94, 3.4, PortraitInk.white),
    _Shape.oval(100, 122, 29, PortraitInk.pigDark, ry: 21),
    _Shape.oval(89, 122, 5.5, PortraitInk.ink, ry: 8, pair: true),
    _Shape('M82 150 Q100 160 118 150', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.goat: [
    _Shape('M48 204 C48 170 66 146 100 146 C134 146 152 170 152 204 Z', PortraitInk.goatCoat),
    _Shape('M82 56 C80 26 66 8 48 2 C46 24 54 48 68 64 Z', PortraitInk.goatHorn, pair: true),
    _Shape('M58 74 C40 64 18 70 8 86 C22 102 46 102 62 92 Z', PortraitInk.goatPatch, pair: true),
    _Shape('M82 160 C86 182 92 194 100 202 C108 194 114 182 118 160 Z', PortraitInk.goatBeard),
    _Shape('M100 40 C130 40 146 60 144 86 C142 112 136 122 132 142 C128 160 116 168 100 168 C84 168 72 160 68 142 C64 122 58 112 56 86 C54 60 70 40 100 40 Z', PortraitInk.goatCoat),
    _Shape('M56 84 C54 58 72 42 88 41 C96 62 90 98 78 116 C66 114 58 104 56 84 Z', PortraitInk.goatPatch, pair: true),
    _Shape.oval(74, 88, 10, PortraitInk.ink, pair: true),
    _Shape.oval(78, 84, 3.4, PortraitInk.white),
    _Shape.oval(130, 84, 3.4, PortraitInk.white),
    _Shape('M86 134 Q100 126 114 134 Q110 145 100 146 Q90 145 86 134 Z', PortraitInk.ink),
    _Shape('M100 146 L100 151 M100 151 Q92 159 84 154 M100 151 Q108 159 116 154', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.sheep: [
    _Shape.oval(48, 188, 30, PortraitInk.sheepWool, pair: true),
    _Shape.oval(82, 184, 32, PortraitInk.sheepWool, pair: true),
    _Shape('M56 92 C38 82 16 88 8 102 C20 118 44 120 60 110 Z', PortraitInk.sheepFace, pair: true),
    _Shape('M100 54 C130 54 146 74 144 102 C142 132 126 166 100 166 C74 166 58 132 56 102 C54 74 70 54 100 54 Z', PortraitInk.sheepFace),
    _Shape.oval(62, 66, 21, PortraitInk.sheepWool, pair: true),
    _Shape.oval(80, 44, 22, PortraitInk.sheepWool, pair: true),
    _Shape.oval(100, 38, 20, PortraitInk.sheepWool),
    _Shape.oval(86, 68, 18, PortraitInk.sheepWool, pair: true),
    _Shape.oval(77, 104, 10, PortraitInk.ink, pair: true),
    _Shape.oval(81, 100, 3.4, PortraitInk.white),
    _Shape.oval(127, 100, 3.4, PortraitInk.white),
    _Shape('M89 132 Q100 126 111 132 Q108 141 100 142 Q92 141 89 132 Z', PortraitInk.ink),
    _Shape('M100 142 L100 147 M100 147 Q93 155 85 150 M100 147 Q107 155 115 150', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.parrot: [
    _Shape('M42 204 C40 168 62 146 100 146 C138 146 160 168 158 204 Z', PortraitInk.parrotCoat),
    _Shape('M72 204 C72 176 84 156 100 156 C116 156 128 176 128 204 Z', PortraitInk.parrotBreast),
    _Shape('M42 204 C36 184 42 166 58 158 C70 172 72 188 68 204 Z', PortraitInk.parrotWing, pair: true),
    _Shape('M100 34 C136 34 160 62 160 98 C160 134 134 158 100 158 C66 158 40 134 40 98 C40 62 64 34 100 34 Z', PortraitInk.parrotCoat),
    _Shape('M76 38 C92 32 108 32 124 38 C122 58 112 72 100 82 C88 72 78 58 76 38 Z', PortraitInk.parrotBreast),
    _Shape.oval(63, 94, 19, PortraitInk.white, pair: true),
    _Shape.oval(64, 94, 10, PortraitInk.ink, pair: true),
    _Shape.oval(68, 90, 3.6, PortraitInk.white),
    _Shape.oval(140, 90, 3.6, PortraitInk.white),
    _Shape('M82 100 C84 84 116 84 118 100 C122 118 114 138 98 150 C98 142 94 136 87 129 C80 121 79 110 82 100 Z', PortraitInk.parrotBeak),
    _Shape('M92 96 C96 93 102 93 106 96', PortraitInk.parrotBeakLight, stroke: 4),
    _Shape('M92 176 q8 8 16 0 M84 190 q8 8 16 0 M100 190 q8 8 16 0', PortraitInk.parrotWing, stroke: 3.2),
  ],
  AnimalFigure.waterfowl: [
    _Shape('M66 206 C66 172 104 150 144 152 C178 154 198 176 206 206 Z', PortraitInk.duckCoat),
    _Shape('M104 196 C112 170 110 142 100 104', PortraitInk.duckCoat, stroke: 54),
    _Shape('M66 82 C48 82 28 88 12 98 C4 104 8 114 20 115 C38 117 60 120 76 112 Z', PortraitInk.birdBeak),
    _Shape('M14 105 C34 104 52 105 70 100', PortraitInk.birdBeakLow, stroke: 3),
    _Shape.oval(96, 84, 42, PortraitInk.duckCoat, ry: 40),
    _Shape.oval(38, 94, 2.6, PortraitInk.birdBeakLow),
    _Shape.oval(86, 74, 10.5, PortraitInk.ink),
    _Shape.oval(90, 70, 3.6, PortraitInk.white),
    _Shape('M120 176 C140 160 172 166 192 194 C170 206 138 204 120 176 Z', PortraitInk.duckWing),
    _Shape('M140 180 q10 8 22 4 M148 192 q10 6 22 2', PortraitInk.duckCoat, stroke: 3.2),
  ],
  AnimalFigure.mouse: [
    _Shape('M52 204 C52 174 70 156 100 156 C130 156 148 174 148 204 Z', PortraitInk.mouseCoat),
    _Shape('M78 204 C78 182 86 168 100 168 C114 168 122 182 122 204 Z', PortraitInk.mouseMuzzle),
    _Shape.oval(44, 62, 34, PortraitInk.mouseCoat, pair: true),
    _Shape.oval(46, 64, 23, PortraitInk.innerEar, pair: true),
    _Shape('M100 50 C134 50 154 76 152 104 C150 134 122 168 100 168 C78 168 50 134 48 104 C46 76 66 50 100 50 Z', PortraitInk.mouseCoat),
    _Shape('M100 110 C116 110 130 122 126 138 C120 156 110 167 100 167 C90 167 80 156 74 138 C70 122 84 110 100 110 Z', PortraitInk.mouseMuzzle),
    _Shape.oval(74, 100, 10.5, PortraitInk.ink, pair: true),
    _Shape.oval(78, 96, 3.6, PortraitInk.white),
    _Shape.oval(130, 96, 3.6, PortraitInk.white),
    _Shape('M91 132 Q100 128 109 132 Q106 141 100 142 Q94 141 91 132 Z', PortraitInk.catNose),
    _Shape('M100 142 L100 148 M100 148 Q94 154 88 150 M100 148 Q106 154 112 150', PortraitInk.ink, stroke: 3),
    _Shape('M80 134 L46 126 M80 141 L48 146', PortraitInk.white, stroke: 2.4, pair: true),
  ],
  AnimalFigure.gerbil: [
    _Shape('M140 198 C188 198 194 150 178 104', PortraitInk.gerbilCoat, stroke: 11),
    _Shape('M184 122 C170 116 160 92 164 72 C180 78 194 102 184 122 Z', PortraitInk.gerbilDark),
    _Shape('M44 204 C44 172 64 152 96 152 C128 152 148 172 148 204 Z', PortraitInk.gerbilCoat),
    _Shape('M68 204 C68 176 80 160 96 160 C112 160 124 176 124 204 Z', PortraitInk.white),
    _Shape.oval(56, 50, 17, PortraitInk.gerbilCoat, ry: 21),
    _Shape.oval(136, 50, 17, PortraitInk.gerbilCoat, ry: 21),
    _Shape.oval(57, 53, 9, PortraitInk.innerEar, ry: 12),
    _Shape.oval(135, 53, 9, PortraitInk.innerEar, ry: 12),
    _Shape('M96 46 C130 46 152 72 152 104 C152 138 126 164 96 164 C66 164 40 138 40 104 C40 72 62 46 96 46 Z', PortraitInk.gerbilCoat),
    _Shape('M96 112 C112 106 138 108 148 122 C140 148 120 164 96 164 C72 164 52 148 44 122 C54 108 80 106 96 112 Z', PortraitInk.white),
    _Shape.oval(68, 96, 14, PortraitInk.ink, ry: 15),
    _Shape.oval(124, 96, 14, PortraitInk.ink, ry: 15),
    _Shape.oval(73, 90, 4.4, PortraitInk.white),
    _Shape.oval(129, 90, 4.4, PortraitInk.white),
    _Shape('M87 124 Q96 120 105 124 Q102 133 96 134 Q90 133 87 124 Z', PortraitInk.catNose),
    _Shape('M96 134 L96 141 M96 141 Q89 149 81 144 M96 141 Q103 149 111 144', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.hedgehog: [
    _Shape('M32.4 151.8 L12.1 146 L23.6 127.9 L6.1 115.9 L22.5 102.4 L9.7 85.3 L29.5 77.8 L22.6 57.5 L43.7 56.8 L43.5 35.3 L63.7 41.4 L70.2 20.9 L87.5 33.4 L100 16 L112.5 33.4 L129.8 20.9 L136.3 41.4 L156.5 35.3 L156.3 56.8 L177.4 57.5 L170.5 77.8 L190.3 85.3 L177.5 102.4 L193.9 115.9 L176.4 127.9 L187.9 146 L167.6 151.8 Z', PortraitInk.hogSpine),
    _Shape('M42.8 146.4 L25.5 139.2 L35.7 123.4 L22.2 110.3 L37.4 99.3 L29.7 82.3 L47.9 77.6 L46.9 58.9 L65.5 61.2 L71.5 43.4 L87.9 52.4 L100 38 L112.1 52.4 L128.5 43.4 L134.5 61.2 L153.1 58.9 L152.1 77.6 L170.3 82.3 L162.6 99.3 L177.8 110.3 L164.3 123.4 L174.5 139.2 L157.2 146.4 Z', PortraitInk.hogSpineLight),
    _Shape('M48 204 C48 176 68 158 100 158 C132 158 152 176 152 204 Z', PortraitInk.hogFace),
    _Shape.oval(48, 98, 14, PortraitInk.hogSpine, pair: true),
    _Shape.oval(49, 100, 7.5, PortraitInk.innerEar, pair: true),
    _Shape('M100 92 C116 68 152 82 154 116 C154 146 126 168 100 168 C74 168 46 146 46 116 C48 82 84 68 100 92 Z', PortraitInk.hogFace),
    _Shape.oval(74, 116, 10.5, PortraitInk.ink, pair: true),
    _Shape.oval(78, 112, 3.6, PortraitInk.white),
    _Shape.oval(130, 112, 3.6, PortraitInk.white),
    _Shape('M88 130 Q100 122 112 130 Q110 142 100 143 Q90 142 88 130 Z', PortraitInk.ink),
    _Shape.oval(96, 130, 3.4, PortraitInk.dogNoseLight, ry: 2),
    _Shape('M100 143 L100 150 M100 150 Q93 158 85 153 M100 150 Q107 158 115 153', PortraitInk.ink, stroke: 3),
    _Shape.oval(58, 134, 9, PortraitInk.innerEar, ry: 6, pair: true),
    _Shape.oval(82, 186, 9, PortraitInk.innerEar, ry: 7, pair: true),
  ],
  AnimalFigure.chinchilla: [
    _Shape('M146 204 C196 196 204 144 182 124 C168 114 152 124 156 142 Z', PortraitInk.chinchillaTail),
    _Shape('M34 204 C34 170 58 148 100 148 C142 148 166 170 166 204 Z', PortraitInk.chinchillaCoat),
    _Shape('M66 204 C66 176 80 160 100 160 C120 160 134 176 134 204 Z', PortraitInk.white),
    _Shape('M80 64 C84 40 66 16 40 18 C12 20 4 54 20 74 C28 84 38 88 48 88 Z', PortraitInk.chinchillaCoat, pair: true),
    _Shape('M68 64 C70 46 58 30 41 31 C24 33 19 54 30 68 C36 75 44 78 52 78 Z', PortraitInk.chinchillaTail, pair: true),
    _Shape('M100 50 C142 50 166 78 166 110 C166 144 138 166 100 166 C62 166 34 144 34 110 C34 78 58 50 100 50 Z', PortraitInk.chinchillaCoat),
    _Shape('M100 120 C122 116 142 128 138 144 C130 160 116 166 100 166 C84 166 70 160 62 144 C58 128 78 116 100 120 Z', PortraitInk.white),
    _Shape.oval(66, 102, 13, PortraitInk.ink, ry: 14, pair: true),
    _Shape.oval(71, 96, 4.2, PortraitInk.white),
    _Shape.oval(139, 96, 4.2, PortraitInk.white),
    _Shape('M91 124 Q100 120 109 124 Q106 133 100 134 Q94 133 91 124 Z', PortraitInk.catNose),
    _Shape('M100 134 L100 141 M100 141 Q93 149 85 144 M100 141 Q107 149 115 144', PortraitInk.ink, stroke: 3),
    _Shape('M74 132 L30 120 M74 139 L28 140 M76 146 L34 158', PortraitInk.white, stroke: 2.4, pair: true),
  ],
  AnimalFigure.degu: [
    _Shape('M46 204 C46 172 66 154 100 154 C134 154 154 172 154 204 Z', PortraitInk.deguCoat),
    _Shape('M74 204 C74 178 84 164 100 164 C116 164 126 178 126 204 Z', PortraitInk.deguLight),
    _Shape.oval(52, 54, 21, PortraitInk.deguDark, ry: 25, pair: true),
    _Shape.oval(54, 57, 13, PortraitInk.innerEar, ry: 16, pair: true),
    _Shape('M100 44 C134 44 156 70 156 102 C156 138 130 166 100 166 C70 166 44 138 44 102 C44 70 66 44 100 44 Z', PortraitInk.deguCoat),
    _Shape.oval(70, 96, 19, PortraitInk.deguLight, ry: 18, pair: true),
    _Shape('M100 112 C118 112 132 124 130 140 C124 158 112 166 100 166 C88 166 76 158 70 140 C68 124 82 112 100 112 Z', PortraitInk.deguLight),
    _Shape.oval(71, 96, 11, PortraitInk.ink, pair: true),
    _Shape.oval(75, 92, 3.6, PortraitInk.white),
    _Shape.oval(133, 92, 3.6, PortraitInk.white),
    _Shape('M94 144 L106 144 L105 156 Q100 158 95 156 Z', PortraitInk.birdBeak),
    _Shape('M88 124 Q100 117 112 124 Q109 134 100 135 Q91 134 88 124 Z', PortraitInk.deguDark),
    _Shape('M100 135 L100 142 M100 142 Q92 150 84 145 M100 142 Q108 150 116 145', PortraitInk.ink, stroke: 3),
    _Shape('M78 136 L46 130 M78 143 L48 149', PortraitInk.white, stroke: 2.4, pair: true),
  ],
  AnimalFigure.squirrel: [
    _Shape('M126 206 C166 204 164 160 148 132 C130 98 134 40 170 34 C204 34 206 92 198 134 C192 172 184 200 164 206 Z', PortraitInk.squirrelCoat),
    _Shape('M160 196 C180 178 180 146 172 118 C166 94 168 72 178 60', PortraitInk.squirrelDark, stroke: 11),
    _Shape('M32 204 C32 172 54 154 86 154 C118 154 140 172 140 204 Z', PortraitInk.squirrelCoat),
    _Shape('M58 204 C58 178 70 162 86 162 C102 162 114 178 114 204 Z', PortraitInk.white),
    _Shape.oval(48, 52, 14, PortraitInk.squirrelCoat, ry: 18),
    _Shape.oval(124, 52, 14, PortraitInk.squirrelCoat, ry: 18),
    _Shape.oval(49, 54, 7.5, PortraitInk.innerEar, ry: 10),
    _Shape.oval(123, 54, 7.5, PortraitInk.innerEar, ry: 10),
    _Shape('M86 48 C120 48 140 74 140 104 C140 140 114 164 86 164 C58 164 32 140 32 104 C32 74 52 48 86 48 Z', PortraitInk.squirrelCoat),
    _Shape('M40 86 Q56 74 74 82 M132 86 Q116 74 98 82', PortraitInk.white, stroke: 6),
    _Shape('M36 102 L58 102 M136 102 L114 102', PortraitInk.squirrelDark, stroke: 7),
    _Shape('M37 116 Q50 122 64 116 M135 116 Q122 122 108 116', PortraitInk.white, stroke: 6),
    _Shape('M86 50 L86 78', PortraitInk.squirrelDark, stroke: 8),
    _Shape('M86 112 C104 112 118 124 116 140 C110 156 98 164 86 164 C74 164 62 156 56 140 C54 124 68 112 86 112 Z', PortraitInk.white),
    _Shape.oval(59, 102, 11.5, PortraitInk.ink),
    _Shape.oval(113, 102, 11.5, PortraitInk.ink),
    _Shape.oval(63, 98, 3.8, PortraitInk.white),
    _Shape.oval(117, 98, 3.8, PortraitInk.white),
    _Shape('M77 124 Q86 120 95 124 Q92 133 86 134 Q80 133 77 124 Z', PortraitInk.catNose),
    _Shape('M86 134 L86 141 M86 141 Q79 149 71 144 M86 141 Q93 149 101 144', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.salamander: [
    _Shape('M140 200 C190 198 200 150 182 118 C176 106 162 106 160 118', PortraitInk.newtCoat, stroke: 16),
    _Shape('M42 204 C42 172 62 150 100 150 C138 150 158 172 158 204 Z', PortraitInk.newtCoat),
    _Shape('M70 204 C70 176 82 160 100 160 C118 160 130 176 130 204 Z', PortraitInk.newtSpot),
    _Shape.oval(50, 78, 18, PortraitInk.newtCoat, pair: true),
    _Shape('M100 58 C146 58 170 84 168 112 C166 146 138 164 100 164 C62 164 34 146 32 112 C30 84 54 58 100 58 Z', PortraitInk.newtCoat),
    _Shape('M35 128 C60 146 140 146 165 128 C156 152 134 164 100 164 C66 164 44 152 35 128 Z', PortraitInk.newtSpot),
    _Shape.oval(54, 86, 15, PortraitInk.catEye, pair: true),
    _Shape.oval(55, 86, 9, PortraitInk.ink, pair: true),
    _Shape.oval(58, 82, 3.4, PortraitInk.white),
    _Shape.oval(148, 82, 3.4, PortraitInk.white),
    _Shape.oval(100, 76, 9, PortraitInk.newtSpot, ry: 7),
    _Shape.oval(80, 64, 5, PortraitInk.newtSpot, ry: 4),
    _Shape.oval(124, 66, 6, PortraitInk.newtSpot, ry: 5),
    _Shape.oval(84, 96, 5, PortraitInk.newtSpot, ry: 4),
    _Shape.oval(120, 94, 6, PortraitInk.newtSpot, ry: 5),
    _Shape.oval(56, 184, 6, PortraitInk.newtSpot),
    _Shape.oval(148, 180, 7, PortraitInk.newtSpot),
    _Shape.oval(94, 112, 2.2, PortraitInk.ink, pair: true),
    _Shape('M38 126 Q68 142 100 142 Q132 142 162 126', PortraitInk.ink, stroke: 3.2),
  ],
  AnimalFigure.axolotl: [
    _Shape('M48 92 Q26 78 14 48 M42 106 Q18 102 2 86 M42 122 Q20 128 6 126', PortraitInk.axolotlGill, stroke: 13, pair: true),
    _Shape('M46 204 C46 174 66 154 100 154 C134 154 154 174 154 204 Z', PortraitInk.axolotlCoat),
    _Shape('M74 204 C74 180 84 166 100 166 C116 166 126 180 126 204 Z', PortraitInk.axolotlLight),
    _Shape('M100 56 C146 56 172 82 170 112 C168 146 138 162 100 162 C62 162 32 146 30 112 C28 82 54 56 100 56 Z', PortraitInk.axolotlCoat),
    _Shape.oval(56, 102, 9, PortraitInk.ink, pair: true),
    _Shape.oval(59.5, 98.5, 3.2, PortraitInk.white),
    _Shape.oval(147.5, 98.5, 3.2, PortraitInk.white),
    _Shape('M62 124 Q100 148 138 124', PortraitInk.ink, stroke: 3.2),
    _Shape.oval(94, 108, 2, PortraitInk.ink, pair: true),
    _Shape.oval(46, 122, 9, PortraitInk.axolotlGill, ry: 6, pair: true),
    _Shape.oval(82, 76, 4, PortraitInk.axolotlGill, ry: 3),
    _Shape.oval(112, 72, 5, PortraitInk.axolotlGill, ry: 4),
    _Shape.oval(126, 84, 3.5, PortraitInk.axolotlGill, ry: 3),
  ],
  AnimalFigure.tarantula: [
    _Shape('M76 118 Q40 40 14 82 M70 128 Q26 84 6 132 M70 142 Q24 126 14 178 M78 154 Q46 154 42 204', PortraitInk.spiderDark, stroke: 14, pair: true),
    _Shape('M53 70 L42 72 M35 105 L25 104 M36 140 L26 146 M53 162 L46 172', PortraitInk.spiderLight, stroke: 11, pair: true),
    _Shape.oval(100, 76, 46, PortraitInk.spiderDark, ry: 44),
    _Shape('M74 58 Q100 74 126 58 M70 78 Q100 96 130 78', PortraitInk.spiderLight, stroke: 8),
    _Shape.oval(100, 134, 46, PortraitInk.spiderCoat, ry: 40),
    _Shape.oval(88, 170, 9, PortraitInk.spiderDark, ry: 14, pair: true),
    _Shape.oval(80, 130, 15, PortraitInk.white, pair: true),
    _Shape.oval(81, 131, 9.5, PortraitInk.ink, pair: true),
    _Shape.oval(84.5, 127, 3.4, PortraitInk.white),
    _Shape.oval(122.5, 127, 3.4, PortraitInk.white),
    _Shape.oval(88, 107, 4, PortraitInk.ink, pair: true),
    _Shape.oval(68, 110, 3.4, PortraitInk.ink, pair: true),
    _Shape('M86 151 Q100 162 114 151', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.hermitCrab: [
    _Shape('M46 128 C24 74 64 18 122 8 C166 26 186 88 160 134 Z', PortraitInk.hermitShell),
    _Shape('M98 16 C126 30 158 46 170 66 M66 40 C100 52 150 74 174 100 M44 76 C80 84 128 100 166 126', PortraitInk.hermitShellDark, stroke: 7),
    _Shape('M58 168 Q30 176 26 204 M72 176 Q54 186 54 206', PortraitInk.crabDark, stroke: 11, pair: true),
    _Shape('M84 132 L78 98 M116 132 L122 98', PortraitInk.crabCoat, stroke: 9),
    _Shape.oval(100, 152, 48, PortraitInk.crabCoat, ry: 32),
    _Shape.oval(77, 94, 14, PortraitInk.white),
    _Shape.oval(123, 94, 14, PortraitInk.white),
    _Shape.oval(78, 95, 8.5, PortraitInk.ink),
    _Shape.oval(122, 95, 8.5, PortraitInk.ink),
    _Shape.oval(81, 91, 3.2, PortraitInk.white),
    _Shape.oval(125, 91, 3.2, PortraitInk.white),
    _Shape('M60 160 Q44 170 38 160', PortraitInk.crabCoat, stroke: 13, pair: true),
    _Shape('M40 172 C14 174 2 150 8 126 C12 110 24 102 36 104 L30 128 L48 112 C62 126 62 168 40 172 Z', PortraitInk.crabCoat, pair: true),
    _Shape.oval(68, 156, 8, PortraitInk.catNose, ry: 5.5, pair: true),
    _Shape('M86 154 Q100 166 114 154', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.porcupine: [
    _Shape('M32 142.2 L12.8 135.5 L29.6 124 L12.8 112.5 L32 105.8 L18.7 90.3 L39 88.8 L30.2 70.4 L50.2 74.2 L46.4 54.2 L64.8 63 L66.3 42.7 L81.8 56 L88.5 36.8 L100 53.6 L111.5 36.8 L118.2 56 L133.7 42.7 L135.2 63 L153.6 54.2 L149.8 74.2 L169.8 70.4 L161 88.8 L181.3 90.3 L168 105.8 L187.2 112.5 L170.4 124 L187.2 135.5 L168 142.2 Z', PortraitInk.quillDark),
    _Shape('M50.1 127.5 L-15.7 132.1 M50.7 115.8 L-14.4 105 M53.9 104.6 L-6.9 78.9 M59.7 94.4 L6.5 55.3 M67.7 85.9 L25 35.5 M77.4 79.4 L47.6 20.5 M88.4 75.4 L73.1 11.2 M100 74 L100 8 M111.6 75.4 L126.9 11.2 M122.6 79.4 L152.4 20.5 M132.3 85.9 L175 35.5 M140.3 94.4 L193.5 55.3 M146.1 104.6 L206.9 78.9 M149.3 115.8 L214.4 105 M149.9 127.5 L215.7 132.1', PortraitInk.white, stroke: 6),
    _Shape('M28.2 129 L18.2 129.7 M29 112.2 L19.1 110.6 M33.7 96 L24.4 92.1 M42 81.4 L33.9 75.5 M53.4 69.1 L47 61.4 M67.5 59.8 L63 50.8 M83.3 54 L81 44.2 M100 52 L100 42 M116.7 54 L119 44.2 M132.5 59.8 L137 50.8 M146.6 69.1 L153 61.4 M158 81.4 L166.1 75.5 M166.3 96 L175.6 92.1 M171 112.2 L180.9 110.6 M171.8 129 L181.8 129.7 M0.2 131 L-17.7 132.2 M1.4 107.6 L-16.4 104.7 M7.9 85.2 L-8.7 78.2 M19.4 64.8 L4.9 54.2 M35.3 47.7 L23.7 34 M54.8 34.8 L46.7 18.7 M76.8 26.7 L72.6 9.2 M100 24 L100 6 M123.2 26.7 L127.4 9.2 M145.2 34.8 L153.3 18.7 M164.7 47.7 L176.3 34 M180.6 64.8 L195.1 54.2 M192.1 85.2 L208.7 78.2 M198.6 107.6 L216.4 104.7 M199.8 131 L217.7 132.2', PortraitInk.quillDark, stroke: 6),
    _Shape('M48 204 C48 174 68 156 100 156 C132 156 152 174 152 204 Z', PortraitInk.porcupineCoat),
    _Shape.oval(56, 92, 13, PortraitInk.porcupineCoat, pair: true),
    _Shape.oval(57, 94, 7, PortraitInk.innerEar, pair: true),
    _Shape('M100 70 C132 70 150 92 150 118 C150 146 126 168 100 168 C74 168 50 146 50 118 C50 92 68 70 100 70 Z', PortraitInk.porcupineCoat),
    _Shape('M100 118 C120 118 134 130 132 146 C126 160 114 168 100 168 C86 168 74 160 68 146 C66 130 80 118 100 118 Z', PortraitInk.porcupineMuzzle),
    _Shape.oval(74, 110, 10, PortraitInk.ink, pair: true),
    _Shape.oval(78, 106, 3.6, PortraitInk.white),
    _Shape.oval(130, 106, 3.6, PortraitInk.white),
    _Shape('M85 130 Q100 122 115 130 Q112 143 100 144 Q88 143 85 130 Z', PortraitInk.ink),
    _Shape.oval(95, 130, 3.6, PortraitInk.dogNoseLight, ry: 2),
    _Shape('M100 144 L100 151 M100 151 Q93 159 85 154 M100 151 Q107 159 115 154', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.sugarGlider: [
    _Shape('M46 204 C46 172 66 154 100 154 C134 154 154 172 154 204 Z', PortraitInk.gliderCoat),
    _Shape('M72 204 C72 178 84 162 100 162 C116 162 128 178 128 204 Z', PortraitInk.white),
    _Shape('M64 78 C74 48 64 14 44 10 C24 16 22 58 44 88 Z', PortraitInk.gliderCoat, pair: true),
    _Shape('M58 72 C64 50 56 28 45 26 C34 32 34 56 48 78 Z', PortraitInk.innerEar, pair: true),
    _Shape('M100 48 C138 48 160 74 160 104 C160 138 122 166 100 166 C78 166 40 138 40 104 C40 74 62 48 100 48 Z', PortraitInk.gliderCoat),
    _Shape('M94 48 L106 48 C108 72 106 92 100 108 C94 92 92 72 94 48 Z', PortraitInk.gliderDark),
    _Shape.oval(69, 100, 21, PortraitInk.gliderDark, ry: 19, pair: true),
    _Shape('M100 116 C114 112 132 118 136 130 C126 154 112 166 100 166 C88 166 74 154 64 130 C68 118 86 112 100 116 Z', PortraitInk.white),
    _Shape.oval(71, 100, 14, PortraitInk.ink, pair: true),
    _Shape.oval(76, 94, 4.6, PortraitInk.white),
    _Shape.oval(134, 94, 4.6, PortraitInk.white),
    _Shape('M91 128 Q100 124 109 128 Q106 137 100 138 Q94 137 91 128 Z', PortraitInk.catNose),
    _Shape('M100 138 L100 145 M100 145 Q93 153 85 148 M100 145 Q107 153 115 148', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.alpaca: [
    _Shape('M54 206 C48 168 58 132 58 104 L142 104 C142 132 152 168 146 206 Z', PortraitInk.alpacaWool),
    _Shape.oval(56, 186, 20, PortraitInk.alpacaWool, pair: true),
    _Shape.oval(56, 156, 17, PortraitInk.alpacaWool, pair: true),
    _Shape.oval(58, 128, 15, PortraitInk.alpacaWool, pair: true),
    _Shape('M70 58 C54 44 50 16 60 2 C76 10 86 32 84 52 Z', PortraitInk.alpacaWool, pair: true),
    _Shape('M71 48 C62 36 60 20 63 13 C72 20 77 34 77 46 Z', PortraitInk.innerEar, pair: true),
    _Shape('M100 40 C128 40 144 60 142 88 C140 116 124 140 100 140 C76 140 60 116 58 88 C56 60 72 40 100 40 Z', PortraitInk.alpacaFace),
    _Shape.oval(78, 46, 19, PortraitInk.alpacaWool, pair: true),
    _Shape.oval(100, 34, 21, PortraitInk.alpacaWool),
    _Shape.oval(100, 56, 18, PortraitInk.alpacaWool),
    _Shape.oval(100, 116, 27, PortraitInk.white, ry: 21),
    _Shape.oval(76, 88, 10, PortraitInk.ink, pair: true),
    _Shape.oval(80, 84, 3.6, PortraitInk.white),
    _Shape.oval(128, 84, 3.6, PortraitInk.white),
    _Shape('M89 108 Q100 102 111 108 Q108 117 100 118 Q92 117 89 108 Z', PortraitInk.ink),
    _Shape('M100 118 L100 123 M100 123 Q93 131 86 126 M100 123 Q107 131 114 126', PortraitInk.ink, stroke: 3),
  ],
  AnimalFigure.scorpion: [
    _Shape('M118 150 C176 160 196 100 164 60 C152 44 132 38 116 44', PortraitInk.scorpionCoat, stroke: 22),
    _Shape('M150 140 L160 156 M170 116 L188 122 M170 88 L188 78 M154 62 L164 46 M132 52 L132 34', PortraitInk.scorpionLight, stroke: 5),
    _Shape('M122 34 C104 30 92 40 88 58 C98 56 104 58 116 58 Z', PortraitInk.scorpionSting),
    _Shape('M62 172 Q34 176 28 206 M78 182 Q60 188 58 206', PortraitInk.scorpionCoat, stroke: 10, pair: true),
    _Shape('M58 156 Q28 158 28 126', PortraitInk.scorpionCoat, stroke: 14),
    _Shape('M118 162 Q150 176 164 152', PortraitInk.scorpionCoat, stroke: 14),
    _Shape('M22 136 C0 122 0 86 20 72 C18 88 20 98 27 104 C32 94 38 82 48 80 C56 102 48 132 30 138 Z', PortraitInk.scorpionCoat),
    _Shape('M154 160 C142 144 152 122 172 118 C166 130 168 138 174 142 C180 136 188 132 196 136 C196 154 180 168 162 166 Z', PortraitInk.scorpionCoat),
    _Shape.oval(90, 152, 46, PortraitInk.scorpionCoat, ry: 36),
    _Shape('M56 172 Q90 190 124 172', PortraitInk.scorpionLight, stroke: 5),
    _Shape.oval(74, 142, 14, PortraitInk.white),
    _Shape.oval(106, 142, 14, PortraitInk.white),
    _Shape.oval(75, 143, 8.5, PortraitInk.ink),
    _Shape.oval(107, 143, 8.5, PortraitInk.ink),
    _Shape.oval(78, 139, 3.2, PortraitInk.white),
    _Shape.oval(110, 139, 3.2, PortraitInk.white),
    _Shape('M78 162 Q90 171 102 162', PortraitInk.white, stroke: 3),
  ],
  AnimalFigure.mantis: [
    _Shape('M84 58 Q70 30 40 14', PortraitInk.mantisDark, stroke: 5, pair: true),
    _Shape('M100 204 L100 120', PortraitInk.mantisCoat, stroke: 30),
    _Shape('M92 150 L108 150 M92 172 L108 172', PortraitInk.mantisDark, stroke: 4),
    _Shape('M88 196 Q44 206 30 166', PortraitInk.mantisDark, stroke: 13, pair: true),
    _Shape('M30 168 Q50 154 62 130', PortraitInk.mantisCoat, stroke: 17, pair: true),
    _Shape('M40 172 L48 178 M50 160 L58 166 M58 148 L66 152', PortraitInk.mantisDark, stroke: 5, pair: true),
    _Shape('M34 58 C64 44 136 44 166 58 C158 98 126 138 100 142 C74 138 42 98 34 58 Z', PortraitInk.mantisCoat),
    _Shape.oval(46, 68, 25, PortraitInk.mantisEye, ry: 28, pair: true),
    _Shape.oval(50, 70, 11, PortraitInk.ink, ry: 13, pair: true),
    _Shape.oval(54, 65, 4, PortraitInk.white),
    _Shape.oval(154, 65, 4, PortraitInk.white),
    _Shape.oval(96, 96, 2, PortraitInk.ink, pair: true),
    _Shape('M86 114 Q100 126 114 114', PortraitInk.ink, stroke: 3),
  ],
};
