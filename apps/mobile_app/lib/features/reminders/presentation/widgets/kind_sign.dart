import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../data/reminders_repository.dart';
import '../../domain/reminder_calendar.dart';

/// «Evento», «Ricorrente», «Ciclo»: the names of the form, in the app language.
String reminderKindName(AppLocalizations l10n, EventKind kind) => switch (kind) {
      EventKind.spot => l10n.remindersKindEvent,
      EventKind.recurring => l10n.remindersKindOptionRecurring,
      EventKind.course => l10n.remindersKindOptionCourse,
    };

/// The sign of a kind of reminder, the same wherever the three are told apart:
/// a full disc for a single event, an arrow going round for a recurring one, a
/// capsule for a course. The shape says the kind; the [color] only whose it is.
class ReminderKindSign extends StatelessWidget {
  const ReminderKindSign(this.kind,
      {super.key, required this.color, this.size, this.spoken = true});

  /// The sign of [reminder] in the colour of its animal.
  ReminderKindSign.of(ReminderEntry reminder, {super.key, required Color petColor, this.size})
      : kind = reminder.kind,
        color = AppIdentityColors.sign(petColor),
        spoken = true;

  final EventKind kind;
  final Color color;

  /// Its height; by default it grows with the text beside it.
  final double? size;

  /// Read as the name of the kind; false where the name is written beside it.
  final bool spoken;

  static double sizeOf(BuildContext context) =>
      math.min(MediaQuery.textScalerOf(context).scale(12.5), 19);

  @override
  Widget build(BuildContext context) {
    final height = size ?? sizeOf(context);
    return Semantics(
      label: spoken ? reminderKindName(context.l10n, kind) : null,
      child: CustomPaint(
        // A capsule is longer than it is high.
        size: Size(kind == EventKind.course ? height * 1.3 : height, height),
        painter: _KindPainter(kind, color),
      ),
    );
  }
}

class _KindPainter extends CustomPainter {
  const _KindPainter(this.kind, this.color);

  final EventKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.height;
    final centre = size.center(Offset.zero);
    final fill = Paint()..color = color;
    switch (kind) {
      case EventKind.spot:
        canvas.drawCircle(centre, side * 0.38, fill);
      case EventKind.course:
        final height = side * 0.56;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: centre, width: size.width, height: height),
            Radius.circular(height / 2),
          ),
          fill,
        );
      case EventKind.recurring:
        final radius = side * 0.36;
        // Clockwise, open at the top right, where the head of the arrow is.
        const from = math.pi * 0.10, sweep = math.pi * 1.48;
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: radius),
          from,
          sweep,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = side * 0.17,
        );
        const end = from + sweep;
        final out = Offset(math.cos(end), math.sin(end));
        final ahead = Offset(-out.dy, out.dx);
        final base = centre + out * radius;
        final tip = base + ahead * (side * 0.36);
        final left = base + out * (side * 0.27);
        final right = base - out * (side * 0.27);
        canvas.drawPath(
          Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(left.dx, left.dy)
            ..lineTo(right.dx, right.dy)
            ..close(),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(_KindPainter old) => old.kind != kind || old.color != color;
}

/// An activity in the calendar: the face of its animal in a ring of the animal's
/// colour. Round for a single event (and at the head of the bar of a course), an arrow
/// going round for a recurring one. Done, it has a green tick at the bottom right.
class CalendarFace extends StatelessWidget {
  const CalendarFace(
      {super.key,
      required this.kind,
      required this.color,
      required this.pet,
      this.done = false,
      required this.size});

  final EventKind kind;

  /// The colour of the animal, as stored.
  final Color color;

  /// Null when it is not known here: a paw.
  final PetProfile? pet;
  final bool done;
  final double size;

  static double sizeOf(BuildContext context) =>
      math.min(MediaQuery.textScalerOf(context).scale(23), 34);

  @override
  Widget build(BuildContext context) {
    final recurring = kind == EventKind.recurring;
    final ring = size * (recurring ? 0.1 : 0.08);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _FaceRingPainter(AppIdentityColors.sign(color), ring, arrow: recurring),
              child: Padding(
                padding: EdgeInsets.all(recurring ? size * 0.16 : ring),
                child: LayoutBuilder(
                  builder: (context, constraints) => PetFace(
                    petId: pet?.id,
                    species: pet?.species ?? '',
                    breed: pet?.breed,
                    photoBytes: pet?.photoBytes,
                    photoPath: pet?.photoPath,
                    side: constraints.maxWidth,
                  ),
                ),
              ),
            ),
          ),
          if (done)
            Positioned(right: -size * 0.04, bottom: -size * 0.04, child: DoneTick(size: size * 0.5)),
        ],
      ),
    );
  }
}

class _FaceRingPainter extends CustomPainter {
  const _FaceRingPainter(this.color, this.width, {required this.arrow});

  final Color color;
  final double width;
  final bool arrow;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    if (!arrow) {
      canvas.drawCircle(centre, (size.width - width) / 2, line);
      return;
    }
    // Clockwise, with its head at the top right, where the tick never is.
    final radius = size.width * 0.42;
    const from = math.pi * 0.2, sweep = math.pi * 1.42;
    canvas.drawArc(Rect.fromCircle(center: centre, radius: radius), from, sweep, false, line);
    const end = from + sweep;
    final out = Offset(math.cos(end), math.sin(end));
    final ahead = Offset(-out.dy, out.dx);
    final base = centre + out * radius;
    final tip = base + ahead * (size.width * 0.3);
    final left = base + out * (size.width * 0.17);
    final right = base - out * (size.width * 0.17);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FaceRingPainter old) =>
      old.color != color || old.width != width || old.arrow != arrow;
}

/// The green tick of what was done, in the calendar.
class DoneTick extends StatelessWidget {
  const DoneTick({super.key, required this.size});

  final double size;

  static Color get _green => AppIdentityColors.sign(AppIdentityColors.green);

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceElevated,
        ),
        child: Container(
          width: size * 0.84,
          height: size * 0.84,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: _green),
          child: Icon(Icons.check_rounded, size: size * 0.7, color: AppColors.surfaceElevated),
        ),
      );
}

/// What a day of a calendar shows under its number: a face for each activity, as many
/// as fit (then the last place says how many more), and the room of the bars that
/// [CalendarWeekRow] draws across the days.
class CalendarDaySigns extends StatelessWidget {
  const CalendarDaySigns({super.key, required this.day});

  final CalendarDay day;

  static const _places = 3;

  /// With room for [courses] bars.
  static double heightOf(BuildContext context, int courses) =>
      CalendarFace.sizeOf(context) + CalendarWeekRow._barsHeight(context, courses);

  /// Less high than this one face is not told from another.
  static const _smallest = 16.0;
  static const _apart = 2.0;
  static const _side = 1.0;

  @override
  Widget build(BuildContext context) {
    final size = CalendarFace.sizeOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: size,
          child: Padding(
            // Clear of the faces of the next day.
            padding: const EdgeInsets.symmetric(horizontal: _side),
            child: LayoutBuilder(
              builder: (context, constraints) => _signs(context, size, constraints.maxWidth),
            ),
          ),
        ),
        SizedBox(height: CalendarWeekRow._barsHeight(context, day.courses.length)),
      ],
    );
  }

  Widget _signs(BuildContext context, double size, double width) {
    final signs = day.signs;
    final total = signs.length + day.coursesLeftOut;
    if (total == 0) return const SizedBox();
    // With a large text two larger faces rather than three small ones.
    final places = ((width + 2 * _side + _apart) / (size + _apart)).floor().clamp(2, _places);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final style = AppTextStyles.caption
        // Less high than a face, or those beside it would shrink.
        .copyWith(height: 0.85, fontWeight: FontWeight.w800, color: AppColors.text);
    var shown = signs;
    if (total > places || day.coursesLeftOut > 0) {
      shown = signs.take(places - 1).toList();
      // On a narrow phone one face and the number, rather than two too small.
      final number = TextPainter(
        text: TextSpan(text: '+${total - shown.length}', style: style),
        textScaler: scaler,
        textDirection: TextDirection.ltr,
      )..layout();
      final needed = shown.length * (size + _apart) + number.width;
      number.dispose();
      if (size * width / needed < _smallest) shown = signs.take(1).toList();
    }
    final more = total - shown.length;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, marker) in shown.indexed) ...[
            if (index > 0) const SizedBox(width: _apart),
            _sign(marker, size),
          ],
          if (more > 0) ...[
            if (shown.isNotEmpty) const SizedBox(width: _apart),
            Text(
              '+$more',
              maxLines: 1,
              textScaler: scaler,
              style: style,
            ),
          ],
        ],
      ),
    );
  }

  static Widget _sign(DayMarker marker, double size) {
    final kind = marker.kind;
    return kind == null
        ? Icon(Icons.cake_rounded, size: size * 0.8, color: AppIdentityColors.sign(marker.color))
        : CalendarFace(
            kind: kind, color: marker.color, pet: marker.pet, done: marker.done, size: size);
  }
}

/// A week of a calendar: its seven [cells], each ending with [CalendarDaySigns] and
/// [bottom] of air, and over them the bars of the courses, each in one piece from its
/// first day to its last, with the face of the animal at its head and a tick on the
/// days done.
class CalendarWeekRow extends StatelessWidget {
  const CalendarWeekRow(
      {super.key, required this.week, required this.cells, required this.bottom});

  final List<CalendarDay> week;
  final List<Widget> cells;
  final double bottom;

  static const _apart = 3.0;
  static const _inset = 4.0;

  static double _barHeight(BuildContext context) => ReminderKindSign.sizeOf(context) * 0.52;

  static double _faceSize(BuildContext context) => CalendarFace.sizeOf(context) * 0.9;

  static double _barsHeight(BuildContext context, int places) =>
      places * (_faceSize(context) + _apart);

  /// The pieces of bar of the courses in [place], from a day of the week to another.
  Iterable<({int from, int to, CourseSpan first, CourseSpan last})> _pieces(int place) sync* {
    CourseSpan? first;
    var from = 0;
    for (final (i, day) in week.indexed) {
      final span = day.courses[place];
      if (span == null) continue;
      if (first == null) {
        first = span;
        from = i;
      }
      if (!span.ends && i < week.length - 1) continue;
      yield (from: from, to: i, first: first, last: span);
      first = null;
    }
  }

  List<Widget> _bars(BuildContext context, double column) {
    final height = _barHeight(context);
    final face = _faceSize(context);
    final tick = face * 0.6;
    final round = Radius.circular(height / 2);
    return [
      for (var place = 0; place < week.first.courses.length; place++) ...[
        for (final piece in _pieces(place)) ...[
          Positioned(
            left: piece.from * column + (piece.first.starts ? _inset : 0),
            width: (piece.to - piece.from + 1) * column -
                (piece.first.starts ? _inset : 0) -
                (piece.last.ends ? _inset : 0),
            top: place * (face + _apart) + _apart + (face - height) / 2,
            height: height,
            child: DecoratedBox(
              key: const ValueKey('calendar-course-bar'),
              decoration: BoxDecoration(
                color: AppIdentityColors.sign(piece.first.color),
                borderRadius: BorderRadius.horizontal(
                  left: piece.first.starts ? round : Radius.zero,
                  right: piece.last.ends ? round : Radius.zero,
                ),
              ),
            ),
          ),
          Positioned(
            left: piece.from * column + _inset,
            top: place * (face + _apart) + _apart,
            child: DecoratedBox(
              // The bar does not show between the ring and the face.
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: AppColors.surfaceElevated),
              child: CalendarFace(
                kind: EventKind.course,
                color: piece.first.color,
                pet: piece.first.pet,
                done: piece.first.done,
                size: face,
              ),
            ),
          ),
          // Under the number of each day done; that of the first is on the face.
          for (var i = piece.from + 1; i <= piece.to; i++)
            if (week[i].courses[place]!.done)
              Positioned(
                left: (i + 0.5) * column - tick / 2,
                top: place * (face + _apart) + _apart + (face - tick) / 2,
                child: DoneTick(size: tick),
              ),
        ],
      ],
    ];
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final cell in cells) Expanded(child: cell)],
          ),
          if (week.first.courses.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom,
              height: _barsHeight(context, week.first.courses.length),
              // The days under it are pressed and read.
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Stack(
                      children: _bars(context, constraints.maxWidth / week.length),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

/// A line of a list with the sign of the reminder before it, at the height of the
/// first row of the words.
class KindSignedLine extends StatelessWidget {
  const KindSignedLine({super.key, required this.sign, required this.style, required this.child});

  final Widget sign;

  /// Of the words of [child].
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(style.fontSize!) * (style.height ?? 1.2),
            child: Center(widthFactor: 1, child: sign),
          ),
          const SizedBox(width: 6),
          Flexible(child: child),
        ],
      );
}

/// "19, 2 promemoria: Evento Luna, Ciclo Dante": what the signs of a day say.
String calendarDaySpoken(AppLocalizations l10n, DateTime day, List<DayMarker> markers) {
  if (markers.isEmpty) return '${day.day}';
  final each = [
    for (final marker in markers)
      switch (marker.kind) {
        null => l10n.notificationsBirthdayTitle(marker.petName),
        final kind =>
          '${reminderKindName(l10n, kind)} ${marker.petName}'.trim() +
              (marker.done ? ' (${l10n.homeNowDone})' : ''),
      },
  ].join(', ');
  return '${day.day}, ${l10n.remindersDayActivities(markers.length)}: $each';
}
