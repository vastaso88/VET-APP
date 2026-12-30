import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_colors.dart';
import 'avatar_figure.dart';
import 'avatar_motion.dart';
import 'avatar_scene.dart';
import 'avatar_spec.dart';

/// The ground behind an avatar: the band of the portrait of its species, in its original
/// colour at night too. Dimmed, a dark coat would be lost on it.
Color avatarGroundOf(AvatarSpec spec) => switch (spec.species) {
      AvatarSpecies.dog => AppBandColors.lagoon,
      AvatarSpecies.cat || AvatarSpecies.rabbit => AppBandColors.coral,
      AvatarSpecies.rodent => spec.body == 'hamster' ? AppBandColors.leaf : AppBandColors.sunny,
    };

/// The still face of an avatar on its disc, [size] wide, in place of a photo.
class AvatarPortraitDisc extends StatelessWidget {
  const AvatarPortraitDisc(this.spec, {super.key, required this.size});

  final AvatarSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
        child: ColoredBox(
          color: avatarGroundOf(spec),
          child: AvatarStill(spec, size: size),
        ),
      );
}

/// An avatar that does not move, in a square [size] wide: its face or, with [whole],
/// the animal standing.
class AvatarStill extends StatefulWidget {
  const AvatarStill(this.spec, {super.key, required this.size, this.whole = false});

  final AvatarSpec spec;
  final double size;
  final bool whole;

  @override
  State<AvatarStill> createState() => _AvatarStillState();
}

class _AvatarStillState extends State<AvatarStill> {
  late AvatarDrawing _drawing = _draw();

  AvatarDrawing _draw() => widget.whole
      ? AvatarFigure(widget.spec).drawing
      : avatarPortrait(widget.spec, widget.size);

  @override
  void didUpdateWidget(AvatarStill old) {
    super.didUpdateWidget(old);
    if (old.spec != widget.spec || old.size != widget.size || old.whole != widget.whole) {
      _drawing = _draw();
    }
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _DrawingPainter(_drawing),
          ),
        ),
      );
}

/// The animal of an avatar that lives on its own: it walks, plays, washes and rests,
/// one thing after the other. It fills the box it is given.
///
/// While [moving] is false it stays as it is, with no clock running; the same when it
/// is scrolled out of sight, in a tab behind another one, on a page covered by another one or with the app closed.
class AvatarRunner extends StatefulWidget {
  const AvatarRunner(
    this.spec, {
    super.key,
    required this.moving,
    this.temperament = AvatarTemperament.curious,
    this.director,
    this.standing = false,
    this.border,
  });

  final AvatarSpec spec;
  final bool moving;
  final AvatarTemperament temperament;

  /// What it chooses among; otherwise everything, left to chance.
  final AvatarDirector? director;

  /// With its feet on the lower edge of the box and as wide as it, without the ground: for
  /// an animal that lives in the drawing of a page ([AvatarDrawing.paintStanding]).
  final bool standing;

  /// Around a [standing] animal.
  final Color? border;

  @override
  State<AvatarRunner> createState() => _AvatarRunnerState();
}

class _AvatarRunnerState extends State<AvatarRunner> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AvatarDirector _director = widget.director ?? AvatarDirector();
  final _frame = _Frame();
  late AvatarFigure _figure = AvatarFigure(widget.spec);
  ScrollPosition? _scroll;

  /// Not in a tab of the shell that is kept behind another one.
  bool _onStage = true;
  Duration? _last;

  AvatarAction? _action;
  double _rate = 1;
  double _time = 0;
  AvatarPose _pose = AvatarPose();

  /// The pose the last movement ended in, left behind during the first [_passage].
  AvatarPose? _from;
  double _passed = 0;
  static const _passage = .38;

  /// A clock that stopped for a while never makes up for the time it lost.
  static const _longestStep = .1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onStage = Visibility.of(context);
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_sync);
      _scroll = scroll?..addListener(_sync);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(AvatarRunner old) {
    super.didUpdateWidget(old);
    if (old.spec != widget.spec) {
      if (old.spec.species != widget.spec.species) _forget();
      _figure = AvatarFigure(widget.spec)..pose(_pose);
    }
    if (old.moving != widget.moving) _sync();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_sync);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _forget() {
    _action = null;
    _from = null;
    _pose = AvatarPose();
  }

  bool get _inSight {
    final box = context.findRenderObject();
    final page = _scroll?.context.notificationContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || page is! RenderBox || !page.hasSize) return true;
    final place = MatrixUtils.transformRect(box.getTransformTo(page), Offset.zero & box.size);
    return place.overlaps(Offset.zero & page.size);
  }

  void _sync() {
    if (!mounted) return;
    final run = widget.moving && _onStage && _inSight;
    if (run == _ticker.isActive) return;
    _last = null;
    run ? _ticker.start() : _ticker.stop();
  }

  void _tick(Duration now) {
    final last = _last;
    _last = now;
    if (last == null) return;
    final step = ((now - last).inMicroseconds / 1e6).clamp(0.0, _longestStep);
    if (_from != null) {
      _passed += step;
      if (_passed >= _passage) _from = null;
    } else {
      _time += step * _rate;
      if (_action == null || _time >= _action!.seconds) _choose();
    }
    _show();
  }

  void _choose() {
    final next = _director.next(widget.spec.species, widget.temperament);
    _action = next.action;
    _rate = next.rate;
    _time = 0;
    _from = _pose;
    _passed = 0;
  }

  void _show() {
    var pose = avatarPoseAt(widget.spec.species, _action!, _time);
    if (_from case final from?) {
      pose = pose.blendedFrom(from, 1 - avatarSmooth(_passed / _passage));
    }
    _pose = pose;
    _figure.pose(pose);
    _frame.next();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _DrawingPainter(
              _figure.drawing,
              standing: widget.standing,
              border: widget.border,
              repaint: _frame,
            ),
          ),
        ),
      );
}

class _Frame extends ChangeNotifier {
  void next() => notifyListeners();
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.drawing, {this.standing = false, this.border, super.repaint});

  final AvatarDrawing drawing;
  final bool standing;
  final Color? border;

  @override
  void paint(Canvas canvas, Size size) {
    if (standing) return drawing.paintStanding(canvas, size, border: border);
    // The tracks on the ground go on beyond the frame.
    canvas.clipRect(Offset.zero & size);
    drawing.paint(canvas, size);
  }

  @override
  bool shouldRepaint(_DrawingPainter old) =>
      old.drawing != drawing || old.standing != standing || old.border != border;
}
