import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/atoms/animal_figure.dart';
import '../../design_system/atoms/animal_portrait.dart';
import '../../design_system/responsive.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_text_styles.dart';
import '../../l10n/l10n.dart';

/// The app's loading indicator: the portrait of an animal on its coloured disc,
/// the same as in the rest of the app, that rocks gently from side to side, like a nod (chosen by the owner on 9 Dec over the coin that
/// turned: a small soft movement reads as «wait», a full turn as a game).
///
/// The animal changes at the end of each swing, while the disc stands still: the
/// next portrait, with its disc, fades in over the one before, so there is never
/// a gap or a flash. The animals come in a random order, a new one for each
/// loader. Around the disc
/// a still ring takes, animal after animal, the next of the pets' own colours,
/// blending into it. With reduced motion the disc rocks barely and more
/// slowly, so the wait is still shown. [PetLoader.small], inside buttons, is
/// only the rocking animal in one colour, that fades out and in.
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

  /// Of the label, where the ground is not the page's (a photo). In
  /// [PetLoader.small], of the animal.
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
    AnimalFigure.turtle,
    AnimalFigure.amphibian,
    AnimalFigure.largeMammal,
    AnimalFigure.invertebrate,
  ];

  /// The order the animals turn up in, chosen once for each loader: shuffled,
  /// so it does not always start with the dog and the cat. Tests replace it
  /// with one that keeps the order.
  static List<AnimalFigure> Function(List<AnimalFigure> animals) orderOf = _shuffled;

  static List<AnimalFigure> _shuffled(List<AnimalFigure> animals) =>
      List<AnimalFigure>.of(animals)..shuffle(math.Random());

  /// Length of one swing, from one side to the other.
  static const swingDuration = Duration(milliseconds: 1600);

  /// The widest angle of a swing, on each side, in degrees.
  static const swingDegrees = 12.0;

  /// With reduced motion: a smaller, slower swing.
  static const calmSwingDuration = Duration(milliseconds: 2400);
  static const calmSwingDegrees = 4.0;

  /// The share of a swing the change takes on each side of its end: the small
  /// animal fades out, then in; a portrait fades in for twice as long.
  static const fadeShare = 0.1;

  /// How long the ring takes to blend into its next colour.
  static const ringBlend = Duration(milliseconds: 300);

  /// Width of the ring, as a share of the loader's side.
  static const ringFraction = 0.07;

  /// Side of the disc inside the ring, as a share of the loader's side: the
  /// ring, then a thin gap of the ground, then the disc.
  static const discFraction = 1 - 2 * (ringFraction + 0.04);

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
    duration: PetLoader.swingDuration,
    // Upright at the start: the first swing goes from the middle to one side.
    value: 0.5,
  );
  late final List<AnimalFigure> _order = PetLoader.orderOf(PetLoader.animals);

  bool? _reduceMotion;

  /// Swings ended so far: one more animal, one more ring colour, each time.
  int _swings = 0;
  double _lastValue = 0.5;
  int _direction = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final value = _controller.value;
      if (value == _lastValue) return;
      final direction = value > _lastValue ? 1 : -1;
      if (_direction != 0 && direction != _direction) _swings++;
      _direction = direction;
      _lastValue = value;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    _controller.duration = reduce ? PetLoader.calmSwingDuration : PetLoader.swingDuration;
    _controller.repeat(reverse: true);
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
    final degrees =
        _reduceMotion ?? false ? PetLoader.calmSwingDegrees : PetLoader.swingDegrees;

    final spinner = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        final figure = _order[_swings % _order.length];
        final angle = (Curves.easeInOut.transform(v) * 2 - 1) * degrees * math.pi / 180;
        final rocking = Transform.rotate(
          angle: angle,
          child: widget._compactButton
              // Inside a button: only the animal, in the button's ink. Fully shown
              // in the middle of the swing, gone at each end.
              ? Opacity(
                  opacity: (math.min(v, 1 - v) / PetLoader.fadeShare).clamp(0.0, 1.0),
                  child: AnimalFigureIcon(
                    figure,
                    size: size,
                    color: widget.color ?? AppColors.primary,
                  ),
                )
              : _Portraits(
                  figure: figure,
                  previous: _swings == 0 ? null : _order[(_swings - 1) % _order.length],
                  // How far the swing is from the end where the animal changed.
                  shown: ((_direction < 0 ? 1 - v : v) / (2 * PetLoader.fadeShare)).clamp(0.0, 1.0),
                  size: size * PetLoader.discFraction,
                ),
        );
        if (widget._compactButton) return SizedBox.square(dimension: size, child: rocking);

        // The ring stays still around the rocking disc; its colour blends
        // into the next one as the animal changes.
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: PetLoader.ringColourAt(_swings)),
          duration: PetLoader.ringBlend,
          builder: (context, ring, child) => SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              key: const ValueKey('pet-loader-ring'),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ring ?? PetLoader.ringColourAt(_swings),
                  width: size * PetLoader.ringFraction,
                ),
              ),
              child: child,
            ),
          ),
          child: Center(child: rocking),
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

/// The portrait on the rocking disc; until it is all [shown], the [previous] one
/// is whole under it.
class _Portraits extends StatelessWidget {
  const _Portraits({
    required this.figure,
    required this.previous,
    required this.shown,
    required this.size,
  });

  final AnimalFigure figure;
  final AnimalFigure? previous;
  final double shown;
  final double size;

  @override
  Widget build(BuildContext context) {
    final previous = shown < 1 ? this.previous : null;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          if (previous != null) AnimalPortraitDisc(previous, size: size),
          Opacity(
            key: const ValueKey('pet-loader-portrait'),
            opacity: previous == null ? 1 : shown,
            child: AnimalPortraitDisc(figure, size: size),
          ),
        ],
      ),
    );
  }
}
