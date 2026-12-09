import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../application/home_today.dart';

/// «Adesso»: the next thing to do for an animal, with a big «Fatto» that asks
/// "Fatto?" exactly as the reminders list does, and how much of today is done.
class HomeNowCard extends StatelessWidget {
  const HomeNowCard({
    super.key,
    required this.reminder,
    required this.pet,
    required this.now,
    required this.doneToday,
    required this.totalToday,
    required this.onDone,
  });

  final ReminderEntry reminder;
  final PetProfile pet;
  final DateTime now;
  final int doneToday;
  final int totalToday;
  final VoidCallback onDone;

  /// Side of the animal's picture.
  static const _faceSize = 48.0;

  String _when(BuildContext context) {
    final l10n = context.l10n;
    final time = homeTimeLabel(reminder);
    final shown = time.isEmpty ? l10n.homeNowAllDay : time;
    if (!homeIsTomorrow(reminder, now)) return shown;
    final lower = time.isEmpty ? shown[0].toLowerCase() + shown.substring(1) : shown;
    return l10n.homeNowTomorrow(lower);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = AppColors.onPrimary;
    return Container(
      key: const ValueKey('home-now'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.homeNowTitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              if (totalToday > 0)
                HomeTodayProgressRing(done: doneToday, total: totalToday, colour: ink),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              // A paper disc behind the ring keeps the animal's colour apart
              // from the accent ground.
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
                child: PetRingAvatar(pet: pet, size: _faceSize),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      key: const ValueKey('home-now-title'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(fontSize: 19, color: ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_when(context)} · ${pet.name}',
                      key: const ValueKey('home-now-when'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const ValueKey('home-now-done'),
            onPressed: onDone,
            style: FilledButton.styleFrom(
              backgroundColor: ink,
              foregroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.medium)),
              textStyle: AppTextStyles.button.copyWith(fontSize: 17),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.homeNowDone),
          ),
        ],
      ),
    );
  }
}

/// How many of today's activities are done, as a small ring with "1/3" in it;
/// read as «1 attività fatta su 3 oggi».
class HomeTodayProgressRing extends StatelessWidget {
  const HomeTodayProgressRing({
    super.key,
    required this.done,
    required this.total,
    required this.colour,
  });

  final int done;
  final int total;
  final Color colour;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final side = MediaQuery.textScalerOf(context).scale(size).clamp(size, size * 1.4);
    return Semantics(
      key: const ValueKey('home-now-progress'),
      image: true,
      label: context.l10n.homeNowProgress(done, total),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: total == 0 ? 0 : done / total,
            colour: colour,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  '$done/$total',
                  maxLines: 1,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colour,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.fraction, required this.colour});

  final double fraction;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = colour.withValues(alpha: 0.3);
    canvas.drawOval(arc, track);
    if (fraction <= 0) return;
    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = colour;
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fraction.clamp(0, 1), false, progress);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction || old.colour != colour;
}
