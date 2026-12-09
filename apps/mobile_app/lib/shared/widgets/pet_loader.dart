import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/atoms/animal_figure.dart';
import '../../design_system/responsive.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';

/// The app's loading indicator: an animal spinning on its vertical axis.
///
/// The animal changes once per full turn, at the edge-on moment (a quarter
/// turn away from facing the viewer), so the swap happens while the figure is
/// too thin to read and never mid-face. The animals come in a random order, a
/// new one for each loader. The animal sits on a solid disc; around it a still
/// ring takes, animal after animal, the next of the pets' own colours. With
/// reduced motion the static first animal and the first ring colour are shown
/// instead. [PetLoader.small], inside buttons, is only the turning animal.
class PetLoader extends StatefulWidget {
  const PetLoader({
    this.size = 48,
    this.label,
    this.color,
    super.key,
  }) : _compactButton = false;

  /// Compact form for inside buttons and dense rows.
  const PetLoader.small({this.color, super.key})
      : size = 18,
        label = null,
        _compactButton = true;

  /// Base size before [appScaleOf]; scaled to the real screen width.
  final double size;
  final String? label;

  /// Of the disc, light on a dark ground (the animal on it is then deep petrol;
  /// see [coloursOf]). The accent disc with a paper animal by default. In
  /// [PetLoader.small], the colour of the animal itself.
  final Color? color;

  final bool _compactButton;

  static const animals = <AnimalFigure>[
    AnimalFigure.dog,
    AnimalFigure.cat,
    AnimalFigure.rabbit,
    AnimalFigure.bird,
    AnimalFigure.fish,
    AnimalFigure.smallMammal,
    AnimalFigure.reptile,
  ];

  /// The order the animals turn up in, chosen once for each loader: shuffled,
  /// so it does not always start with the dog and the cat. Tests replace it
  /// with one that keeps the order.
  static List<AnimalFigure> Function(List<AnimalFigure> animals) orderOf = _shuffled;

  static List<AnimalFigure> _shuffled(List<AnimalFigure> animals) =>
      List<AnimalFigure>.of(animals)..shuffle(math.Random());

  /// Length of one full turn.
  static const turnDuration = Duration(milliseconds: 1800);

  /// Width of the ring, as a share of the loader's side.
  static const ringFraction = 0.07;

  /// Side of the disc inside the ring, as a share of the loader's side: the
  /// ring, then a thin gap of the ground, then the disc.
  static const discFraction = 1 - 2 * (ringFraction + 0.04);

  /// The disc and the animal on it. On a light page the accent disc with a
  /// paper animal; on a dark ground (a light [color] asked for: the opening
  /// screen, a photo) a disc of that colour with the deep petrol animal. A
  /// solid disc, never the animal's own colour faded behind it.
  static ({Color disc, Color animal}) coloursOf(Color? color) {
    if (color == null) return (disc: AppColors.primary, animal: AppColors.surface);
    final light = color.computeLuminance() > 0.4;
    return (disc: color, animal: light ? AppColors.brandDeep : AppColors.brandPaper);
  }

  /// The colour of the ring at the [step]-th animal: the pets' own colours in
  /// turn, as drawn in the theme in use.
  static Color ringColourAt(int step) {
    const palette = AppIdentityColors.palette;
    return AppIdentityColors.shown(palette[step % palette.length]);
  }

  @override
  State<PetLoader> createState() => _PetLoaderState();
}

class _PetLoaderState extends State<PetLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PetLoader.turnDuration,
  );

  late final List<AnimalFigure> _order = PetLoader.orderOf(PetLoader.animals);

  bool? _reduceMotion;
  int _turns = 0;
  double _lastValue = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final value = _controller.value;
      if (value < _lastValue) _turns++;
      _lastValue = value;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    if (reduce) {
      _controller.stop();
      _controller.value = 0;
      _turns = 0;
      _lastValue = 0;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget._compactButton ? 1.0 : appScaleOf(context);
    final size = widget.size * scale;
    final (:disc, :animal) = PetLoader.coloursOf(widget.color);

    final spinner = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        // Advances when the phase crosses 270° (edge-on), once per turn: the
        // animal and the colour of the ring change together.
        final step = (_turns + t + 0.25).floor();
        final figure = _order[step % _order.length];
        final turning = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(t * 2 * math.pi),
          child: widget._compactButton
              // Inside a button: only the animal, in the button's ink.
              ? AnimalFigureIcon(figure, size: size, color: widget.color ?? AppColors.primary)
              : _Disc(size: size * PetLoader.discFraction, colour: disc, animal: animal, figure: figure),
        );
        if (widget._compactButton) return SizedBox.square(dimension: size, child: turning);

        // The ring stays still around the coin that turns; only its colour moves on.
        return SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            key: const ValueKey('pet-loader-ring'),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: PetLoader.ringColourAt(step),
                width: size * PetLoader.ringFraction,
              ),
            ),
            child: Center(child: turning),
          ),
        );
      },
    );

    final label = widget.label;
    // One spoken name: the turning animal and the text under it are not
    // read out on top of it.
    return Semantics(
      label: label ?? context.l10n.sharedLoadingLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          spinner,
          if (label != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: widget.color ?? AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The coin that turns: a solid disc with the animal in a contrasting colour.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.size,
    required this.colour,
    required this.animal,
    required this.figure,
  });

  final double size;
  final Color colour;
  final Color animal;
  final AnimalFigure figure;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('pet-loader-disc'),
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colour),
      alignment: Alignment.center,
      child: AnimalFigureIcon(figure, size: size * 0.68, color: animal),
    );
  }
}
