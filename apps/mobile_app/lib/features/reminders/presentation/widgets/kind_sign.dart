import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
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

/// The three signs with their names, small, under a calendar: only when the days
/// shown have at least two kinds (one alone needs no key).
class ReminderKindLegend extends StatelessWidget {
  const ReminderKindLegend({super.key});

  static bool isUseful(Iterable<CalendarDay> days) =>
      {
        for (final day in days)
          for (final marker in day.markers)
            if (marker.kind != null) marker.kind,
      }.length >
      1;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.caption
        .copyWith(height: 1.2, fontWeight: FontWeight.w600, color: AppColors.secondaryText);
    return MediaQuery.withClampedTextScaling(
      // Small also with a large text: the names are written in full in the lists.
      maxScaleFactor: 1.5,
      child: Wrap(
        key: const ValueKey('reminder-kinds'),
        alignment: WrapAlignment.center,
        spacing: AppSpacing.lg,
        runSpacing: 2,
        children: [
          for (final kind in EventKind.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ReminderKindSign(kind, color: AppColors.secondaryText, spoken: false),
                const SizedBox(width: 6),
                Flexible(child: Text(reminderKindName(context.l10n, kind), style: style)),
              ],
            ),
        ],
      ),
    );
  }
}

/// What a day of a calendar shows under its number: a sign for each activity, as
/// many as fit up to three (then the last place says how many more), and the room
/// of the bars that [CalendarWeekRow] draws across the days.
class CalendarDaySigns extends StatelessWidget {
  const CalendarDaySigns({super.key, required this.day});

  final CalendarDay day;

  static const _places = 3;

  /// A sign less high than this is not told from another.
  static const _smallest = 11.0;
  static const _apart = 1.5;
  static const _side = 2.0;

  @override
  Widget build(BuildContext context) {
    final size = ReminderKindSign.sizeOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: size,
          child: Padding(
            // Clear of the signs of the next day.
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
    // With a large text two larger signs rather than three small ones.
    final places = ((width + 2 * _side + _apart) / (size + _apart)).floor().clamp(2, _places);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final style = AppTextStyles.caption
        // Less high than a sign, or the signs beside it would shrink.
        .copyWith(height: 0.85, fontWeight: FontWeight.w800, color: AppColors.text);
    var shown = signs;
    if (total > places || day.coursesLeftOut > 0) {
      shown = signs.take(places - 1).toList();
      // On a narrow phone one sign and the number, rather than two too small.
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
    final color = AppIdentityColors.sign(marker.color);
    final kind = marker.kind;
    return kind == null
        ? Icon(Icons.cake_rounded, size: size, color: color)
        : ReminderKindSign(kind, color: color, size: size);
  }
}

/// A week of a calendar: its seven [cells], each ending with [CalendarDaySigns] and
/// [bottom] of air, and over them the bars of the courses, each in one piece from
/// its first day to its last.
class CalendarWeekRow extends StatelessWidget {
  const CalendarWeekRow(
      {super.key, required this.week, required this.cells, required this.bottom});

  final List<CalendarDay> week;
  final List<Widget> cells;
  final double bottom;

  static const _apart = 3.0;

  static double _barHeight(BuildContext context) => ReminderKindSign.sizeOf(context) * 0.52;

  static double _barsHeight(BuildContext context, int places) =>
      places * (_barHeight(context) + _apart);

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
              child: IgnorePointer(
                child: CustomPaint(painter: _BarsPainter(week, _barHeight(context), _apart)),
              ),
            ),
        ],
      );
}

/// The bars of a week: round where a course begins and ends, straight to the edge
/// where it goes on in another week.
class _BarsPainter extends CustomPainter {
  _BarsPainter(this.week, this.height, this.apart);

  final List<CalendarDay> week;
  final double height;
  final double apart;

  static const _inset = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final column = size.width / week.length;
    final round = Radius.circular(height / 2);
    for (var place = 0; place < week.first.courses.length; place++) {
      final top = place * (height + apart) + apart;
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
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            from * column + (first.starts ? _inset : 0),
            top,
            (i + 1) * column - (span.ends ? _inset : 0),
            top + height,
            topLeft: first.starts ? round : Radius.zero,
            bottomLeft: first.starts ? round : Radius.zero,
            topRight: span.ends ? round : Radius.zero,
            bottomRight: span.ends ? round : Radius.zero,
          ),
          Paint()..color = AppIdentityColors.sign(span.color),
        );
        first = null;
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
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
        final kind => '${reminderKindName(l10n, kind)} ${marker.petName}'.trim(),
      },
  ].join(', ');
  return '${day.day}, ${l10n.remindersDayActivities(markers.length)}: $each';
}
