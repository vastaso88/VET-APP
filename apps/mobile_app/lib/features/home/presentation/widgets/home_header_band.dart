import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/responsive.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';

class _SunClip extends CustomClipper<Path> {
  const _SunClip(this.sun);

  final Rect sun;

  @override
  Path getClip(Size size) => Path()..addOval(sun);

  @override
  bool shouldReclip(_SunClip old) => old.sun != sun;
}

/// An activity of today with a time, on the way of the sun.
class HomeArcEvent {
  const HomeArcEvent({
    required this.pet,
    required this.minute,
    required this.done,
    this.nextTime,
  });

  final PetProfile pet;

  /// Minute of the day.
  final int minute;
  final bool done;

  /// Only the next one: larger, with its time beside it.
  final String? nextTime;
}

/// The island at the top of Home: the season's landscape with the day in the
/// middle, the sun on its way and today's activities along it, the quokka on
/// the shore. The status bar above is painted by the shell in the same sky.
///
/// The picture says nothing by itself: the date (which opens the reminders)
/// speaks the whole date and the line about today.
class HomeHeaderBand extends StatelessWidget {
  const HomeHeaderBand({
    super.key,
    required this.now,
    required this.greeting,
    required this.name,
    this.todayLine,
    this.allDone = false,
    this.events = const [],
    this.onOpenCalendar,
    this.covered = 0,
  });

  /// How much of the drawing, at the bottom, goes on under what comes next.
  final double covered;

  /// The sky; the shell paints the status bar above in the same colour.
  static Color get ground => AppColors.sky;

  /// Whether what stands on [ground] has to be light.
  static bool get groundIsDark =>
      ThemeData.estimateBrightnessForColor(ground) == Brightness.dark;

  final DateTime now;
  final String greeting;
  final String name;

  /// «Oggi: 2 cose da fare»; null while the reminders are read or when they
  /// could not be (nothing is said rather than something untrue).
  final String? todayLine;

  /// Nothing left to do today: the quokka is happy.
  final bool allDone;

  final List<HomeArcEvent> events;
  final VoidCallback? onOpenCalendar;

  // The drawing, 390 wide, less the 46 of its status bar.
  static const _horizon = 216.0;
  static const _height = 270.0;

  /// On a low phone ([isLowPhone]): less sea, and a flatter wave on it.
  static const _lowHeight = 254.0;
  static const _lowWave = 24.0;

  /// The date stands between the sun at its highest and the sea.
  static const _dayTop = 78.0;
  static const _dayBottom = 208.0;
  static const _sunRadius = 25.0;
  static const _numberWidth = 130.0;

  /// More would cover one another.
  static const _shownEvents = 5;

  /// The date, between the hill of the quokka (100 wide) and the other shore: on
  /// a narrow phone the longest month would otherwise touch the trees.
  static double _dateWidthFor(double width) =>
      math.min(200 * _scaleFor(width), width - 200 * _scaleFor(width));

  static double _scaleFor(double width) => (width / islandDesignWidth).clamp(0.8, 1.0);

  static IslandDayArc _arcFor(double width, DateTime now) => IslandDayArc(
        radiusX: math.min(175 * width / islandDesignWidth, 300),
        radiusY: 182,
        at: IslandDayArc.fractionOf(now.hour * 60 + now.minute),
      );

  /// Where the sun (or the moon) stands on a header [width] wide, halo included.
  @visibleForTesting
  static Rect sunAt(double width, DateTime now) => Rect.fromCircle(
        center: Offset(width / 2, _horizon) + _arcFor(width, now).point(_arcFor(width, now).at),
        radius: _sunRadius * _scaleFor(width) * islandSunHalo,
      );

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.onSky;
    final low = isLowPhone(context);
    final height = low ? _lowHeight : _height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: groundIsDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: groundIsDark ? Brightness.light : Brightness.dark,
      ),
      child: SizedBox(
        key: const ValueKey('home-header'),
        height: height - covered,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final scale = _scaleFor(width);
              final dateWidth = _dateWidthFor(width);
              final arc = _arcFor(width, now);
              final sun = sunAt(width, now);
              final faces = _faces(arc, width / 2, sun);
              final line = MediaQuery.textScalerOf(context).scale(16) * 1.6;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: IslandLandscape(
                      height: height,
                      horizon: _horizon,
                      shoreScale: scale,
                      dayArc: arc,
                      sunRadius: _sunRadius * scale,
                      decorated: true,
                      words: [
                        Rect.fromLTWH(0, 0, width, 8 + line),
                        Rect.fromLTRB(
                            (width - dateWidth) / 2, _dayTop, (width + dateWidth) / 2, _dayBottom),
                        for (final face in faces)
                          if (face.time case final time?) time,
                      ],
                    ),
                  ),
                  for (final face in faces) _event(face, ink),
                  Positioned(
                    left: 9 * scale,
                    top: _horizon - 56 * scale,
                    child: QuokkaFace(
                      mood: allDone ? QuokkaMood.happy : QuokkaMood.smile,
                      hat: QuokkaHat.of(AppColors.scene.scene),
                      width: 64 * scale,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: _horizon - 30 * scale,
                    child: IslandFrontBank(scale: scale),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IslandWave(
                      color: AppColors.background,
                      height: low ? _lowWave : 36,
                      second: true,
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 6,
                    child: _greeting(ink),
                  ),
                  // Towards noon the sun passes behind the greeting: over it the
                  // letters are petrol, also when they are pale on the evening sky.
                  if (groundIsDark)
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: ClipPath(
                          clipper: _SunClip(
                              Rect.fromCircle(center: sun.center, radius: _sunRadius * scale)),
                          child: Stack(children: [
                            Positioned(left: 24, right: 24, top: 6, child: _greeting(AppColors.ink)),
                          ]),
                        ),
                      ),
                    ),
                  Positioned(
                    left: (width - dateWidth) / 2,
                    width: dateWidth,
                    top: _dayTop,
                    height: _dayBottom - _dayTop,
                    child: _date(context, ink),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _greeting(Color color) => Text(
        '$greeting, $name',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700, color: color),
      );

  Widget _date(BuildContext context, Color ink) {
    final spoken = [formatAppWeekdayDayMonth(now), if (todayLine != null) todayLine!].join('. ');
    String part(DateFormat Function(String) format) => format(appIntlLocale).format(now);
    final month = part(DateFormat.yMMMM);
    // The numbers are already as large as they can be: only the words around
    // them follow the size of the text, as far as the sky allows.
    final grow = (MediaQuery.textScalerOf(context).scale(14) / 14 / 1.15).clamp(1.0, 1.25);
    Text line(String text, TextStyle style) => Text(
          text,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: style.copyWith(color: ink),
        );
    return Semantics(
      key: const ValueKey('home-header-date'),
      header: true,
      button: onOpenCalendar != null,
      label: spoken,
      onTap: onOpenCalendar,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpenCalendar,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: Column(
            children: [
              line(
                part(DateFormat.EEEE).toUpperCase(),
                AppTextStyles.label.copyWith(fontSize: 14 * grow, letterSpacing: 2.4),
              ),
              line(
                '${now.day}',
                AppTextStyles.display.copyWith(
                  fontFamily: AppTextStyles.sans,
                  fontSize: 90,
                  height: 0.86,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -3,
                ),
              ),
              line(
                month[0].toUpperCase() + month.substring(1),
                AppTextStyles.display.copyWith(fontSize: 26 * grow, height: 1.35),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The animals on the arc: where each one stands, and where its time is
  /// written (when there is room for it).
  List<({HomeArcEvent event, double at, Offset point, Rect? time})> _faces(
      IslandDayArc arc, double centre, Rect sun) {
    final shown = events.take(_shownEvents).toList();
    if (shown.isEmpty) return const [];
    // Clear of the two shores, and never one over the other.
    const first = 0.17, last = 0.86, apart = 0.11;
    final at = [
      for (final event in shown) IslandDayArc.fractionOf(event.minute).clamp(first, last),
    ];
    for (var i = 1; i < at.length; i++) {
      at[i] = math.max(at[i], at[i - 1] + apart);
    }
    for (var i = at.length - 1; i >= 0; i--) {
      at[i] = math.min(at[i], i == at.length - 1 ? last : at[i + 1] - apart);
    }
    return [
      for (var i = 0; i < shown.length; i++)
        _face(shown[i], at[i], Offset(centre, _horizon) + arc.point(at[i]), centre, sun),
    ];
  }

  static double _sideOf(HomeArcEvent event) => event.nextTime == null ? 34.0 : 40.0;

  static ({HomeArcEvent event, double at, Offset point, Rect? time}) _face(
      HomeArcEvent event, double at, Offset point, double centre, Rect sun) {
    final side = _sideOf(event);
    // Beside the face, towards the middle, when the number of the day and the sun
    // leave it room: the block of today says the time anyway.
    final room = (point.dx - centre).abs() - side / 2 - _numberWidth / 2;
    final beside = Rect.fromLTWH(
        at < 0.5 ? point.dx + side / 2 : point.dx - side / 2 - 46, point.dy - 10, 46, 20);
    final shown = event.nextTime != null && room >= 42 && !beside.overlaps(sun);
    return (event: event, at: at, point: point, time: shown ? beside : null);
  }

  Widget _event(({HomeArcEvent event, double at, Offset point, Rect? time}) face, Color ink) {
    final (:event, :at, :point, :time) = face;
    final side = _sideOf(event);
    return Positioned(
      left: point.dx - side / 2,
      top: point.dy - side / 2,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: MediaQuery.withNoTextScaling(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox.square(
                  dimension: side,
                  child: FittedBox(child: PetRingAvatar(pet: event.pet, size: side)),
                ),
                if (event.done)
                  Positioned(
                    right: -5,
                    top: -5,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: ink,
                        shape: BoxShape.circle,
                        border: Border.all(color: ground, width: 2),
                      ),
                      child: Icon(Icons.check_rounded, size: 13, color: ground),
                    ),
                  ),
                if (time != null)
                  Positioned(
                    left: at < 0.5 ? side + 4 : null,
                    right: at < 0.5 ? null : side + 4,
                    top: 0,
                    height: side,
                    child: Center(
                      child: Text(
                        event.nextTime!,
                        softWrap: false,
                        style: AppTextStyles.bodySmall
                            .copyWith(fontSize: 14, fontWeight: FontWeight.w800, color: ink),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
