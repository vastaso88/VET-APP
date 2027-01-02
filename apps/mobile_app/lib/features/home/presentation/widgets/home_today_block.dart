import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/whole_words_text.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/responsive.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/date/calendar_days.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/domain/course_doses.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/presentation/widgets/course_dose_parts.dart';
import '../../../reminders/presentation/widgets/done_mark.dart';
import '../../../reminders/presentation/widgets/kind_sign.dart';
import '../../application/home_today.dart';
import '../../../notifications/application/arrived_notices.dart';
import '../../../notifications/presentation/notice_mark.dart';

/// Today, in one block: on the accent the next thing to do, with a big «Fatto»
/// that asks "Fatto?" exactly as the reminders list does; under it the rest of
/// the day: earlier days still open first, then in order of time, done or not.
class HomeTodayBlock extends StatelessWidget {
  const HomeTodayBlock({
    super.key,
    required this.today,
    required this.pets,
    required this.now,
    required this.birthdays,
    required this.onDone,
    required this.onOpenCalendar,
    this.onOpenReminder,
    this.onTapDose,
    this.onOpenDose,
    this.onOpenPastDoses,
  });

  final HomeToday today;

  /// The animals in use, to show the face of each activity.
  final List<PetProfile> pets;
  final DateTime now;

  /// Animals whose birthday is today (nothing to confirm).
  final List<PetProfile> birthdays;
  final ValueChanged<ReminderEntry> onDone;
  final ValueChanged<ReminderEntry>? onOpenReminder;
  final VoidCallback onOpenCalendar;

  /// The circle of a dose, and its row (see tapDose).
  final ValueChanged<CourseDose>? onTapDose;
  final ValueChanged<CourseDose>? onOpenDose;

  /// The doses of the days before of one course.
  final ValueChanged<HomePastDoses>? onOpenPastDoses;

  /// More than these open with the calendar, but never one that waits for an answer.
  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = today.next;
    final nextPet = next == null ? null : petOfReminder(pets, next);
    Widget row(ReminderEntry reminder, {bool late = false, bool done = false}) => _Row(
          title: reminder.title,
          sign: ReminderKindSign.of(reminder, petColor: reminderColor(reminder, pets)),
          pet: petOfReminder(pets, reminder),
          petName: reminder.petName.trim(),
          when: late ? l10n.homeOverdueLabel : homeTimeLabel(reminder),
          late: late,
          done: done,
          // One that comes again today is among the done and among those to do.
          waiting: done ? null : (notices) => notices.about(reminder.id),
          tapKey: ValueKey('home-today-${done ? 'done-' : ''}${reminder.id}'),
          onTap: onOpenReminder == null ? null : () => onOpenReminder!(reminder),
          onDone: done ? null : () => onDone(reminder),
        );
    // «Antibiotico di Moka» has said it already, and the line has an hour to say.
    String petNameBeside(ReminderEntry course) {
      final name = course.petName.trim();
      return course.title.toLowerCase().contains(name.toLowerCase()) ? '' : name;
    }

    Widget doseRow(CourseDose dose) => _Row(
          title: dose.course.title,
          sign: ReminderKindSign.of(dose.course, petColor: reminderColor(dose.course, pets)),
          pet: petOfReminder(pets, dose.course),
          petName: petNameBeside(dose.course),
          when: doseLine(l10n, dose, now),
          strong: dose.waits(now),
          done: dose.isAnswered,
          waiting: (notices) => notices.aboutDose(dose.key),
          tapKey: ValueKey('home-dose-${dose.key}'),
          onTap: onOpenDose == null ? null : () => onOpenDose!(dose),
          end: DoseMarkButton(dose: dose, now: now, onTap: () => onTapDose?.call(dose)),
        );
    Widget pastRow(HomePastDoses past) {
      final single = past.doses.length == 1 ? past.doses.single : null;
      final yesterday = single != null &&
          isSameDay(addCalendarDays(single.day, 1), now) &&
          single.hasTime;
      void open() => onOpenPastDoses?.call(past);
      return _Row(
        title: past.course.title,
        sign: ReminderKindSign.of(past.course, petColor: reminderColor(past.course, pets)),
        pet: petOfReminder(pets, past.course),
        petName: petNameBeside(past.course),
        when: yesterday
            ? '${l10n.dosesYesterdayAt(doseTimeLabel(l10n, single))} · ${l10n.dosesToMark}'
            : l10n.dosesPast(past.doses.length),
        strong: true,
        waiting: (notices) => notices.aboutPastDoses(past.course.id),
        tapKey: ValueKey('home-past-doses-${past.course.id}'),
        onTap: open,
        end: ExcludeSemantics(
          child: InkResponse(
            onTap: open,
            radius: 24,
            child: Icon(Icons.chevron_right_rounded, color: AppColors.text),
          ),
        ),
      );
    }

    /// Those that wait are always there; of the others, as many as fit, the next to come
    /// before those done.
    final listed = [
      for (final item in today.items)
        if (item.done || item.reminder.id != next?.id) item,
    ];
    final always = birthdays.length +
        today.overdue.where((reminder) => reminder.id != next?.id).length +
        today.pastDoses.length +
        listed.where((item) => item.waits(now)).length;
    final others = [
      ...listed.where((item) => !item.done && !item.waits(now)),
      ...listed.where((item) => item.done).toList().reversed,
    ].take(math.max(0, _shown - always)).toSet();
    final rows = [
      for (final pet in birthdays)
        _Row(title: l10n.notificationsBirthdayTitle(pet.name), pet: pet, birthday: true),
      for (final reminder in today.overdue)
        if (reminder.id != next?.id) row(reminder, late: true),
      for (final past in today.pastDoses) pastRow(past),
      for (final item in listed)
        if (item.waits(now) || others.contains(item))
          if (item.dose case final dose?) doseRow(dose) else row(item.reminder, done: item.done),
    ];
    final extra = listed.where((item) => !item.waits(now)).length - others.length;

    return Container(
      key: const ValueKey('home-today'),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (next != null && nextPet != null)
            _NextHead(
              reminder: next,
              pet: nextPet,
              now: now,
              doneToday: today.doneToday,
              totalToday: today.totalToday,
              onDone: () => onDone(next),
              onOpen: onOpenReminder == null ? null : () => onOpenReminder!(next),
            )
          else
            _QuietHead(
              text: homeTodayLineOf(l10n, today),
              done: today.doneToday,
              total: today.totalToday,
              more: _more(l10n),
              onTap: onOpenCalendar,
            ),
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, AppSpacing.xs, 4, AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...rows,
                  if (extra > 0)
                    TextButton(
                      key: const ValueKey('home-today-more'),
                      onPressed: onOpenCalendar,
                      child: Text(
                        '+$extra',
                        semanticsLabel: '+$extra, ${l10n.commonOpenCalendar}',
                        style: AppTextStyles.bodySmall
                            .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _more(AppLocalizations l10n) {
    final toMark = today.toMarkCount(now);
    if (toMark > 0) return l10n.homeTodayToMark(toMark);
    final next = today.nextTime(now);
    return next == null ? '' : l10n.homeTodayNextAt(next);
  }
}

/// The accent block everything of today hangs from.
class _Head extends StatelessWidget {
  const _Head({super.key, required this.face, required this.children, this.onTap});

  /// At the top right, out of the block by [_rise].
  final Widget face;
  final List<Widget> children;
  final VoidCallback? onTap;

  static const _rise = 16.0;
  static const faceSide = 80.0;

  @override
  Widget build(BuildContext context) {
    final air = isLowPhone(context) ? 10.0 : AppSpacing.md;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.sea,
          borderRadius: BorderRadius.circular(AppRadii.large),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 88),
              padding: EdgeInsets.fromLTRB(20, air, AppSpacing.lg, air),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
        ),
        Positioned(right: 13, top: -_rise, child: IgnorePointer(child: face)),
      ],
    );
  }
}

class _NextHead extends StatelessWidget {
  const _NextHead({
    required this.reminder,
    required this.pet,
    required this.now,
    required this.doneToday,
    required this.totalToday,
    required this.onDone,
    this.onOpen,
  });

  final ReminderEntry reminder;
  final PetProfile pet;
  final DateTime now;
  final int doneToday;
  final int totalToday;
  final VoidCallback onDone;
  final VoidCallback? onOpen;

  /// «Prossimo · 18:30»; «Adesso» once its time has come.
  String _when(BuildContext context) {
    final l10n = context.l10n;
    final time = homeTimeLabel(reminder);
    if (homeIsTomorrow(reminder, now)) {
      final all = l10n.homeNowAllDay;
      final day = time.isEmpty ? all[0].toLowerCase() + all.substring(1) : time;
      return '${l10n.homeNextTitle} · ${l10n.homeNowTomorrow(day)}';
    }
    if (time.isEmpty) return '${l10n.homeNextTitle} · ${l10n.homeNowAllDay}';
    final come = homeMinuteOfDay(reminder) <= now.hour * 60 + now.minute;
    return '${come ? l10n.homeNowTitle : l10n.homeNextTitle} · $time';
  }

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.ink;
    const besideFace = EdgeInsets.only(right: _Head.faceSide);
    final name = Text(
      pet.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.body
          .copyWith(fontSize: 14, height: 1.3, fontWeight: FontWeight.w600, color: ink),
    );
    final when = AppTextStyles.label.copyWith(fontSize: 13, color: ink);
    final progress = HomeTodayProgress(done: doneToday, total: totalToday);
    // «Fatto» beside the last two lines, unless the text is too large for it.
    final beside = MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(10) <= 13.5;
    return _Head(
      key: const ValueKey('home-now'),
      onTap: onOpen,
      face: Container(
        width: _Head.faceSide,
        height: _Head.faceSide,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
        child: NoticeMarked(
          count: (notices) => notices.about(reminder.id),
          dot: true,
          offset: const Offset(-6, 3),
          child: FittedBox(child: PetRingAvatar(pet: pet, size: _Head.faceSide - 10)),
        ),
      ),
      children: [
        Padding(
          padding: besideFace,
          child: KindSignedLine(
            sign: ReminderKindSign(reminder.kind, color: ink),
            style: when,
            child: Text(
              _when(context).toUpperCase(),
              key: const ValueKey('home-now-when'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: when,
            ),
          ),
        ),
        Padding(
          padding: besideFace,
          child: WholeWordsText(
            reminder.title,
            key: const ValueKey('home-now-title'),
            maxLines: 2,
            style: AppTextStyles.display.copyWith(fontSize: 24, height: 1.2, color: ink),
          ),
        ),
        if (!beside) ...[
          Padding(padding: besideFace, child: name),
          const SizedBox(height: AppSpacing.xs),
        ],
        Flex(
          direction: beside ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: beside ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            if (beside)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, if (totalToday > 0) progress],
                ),
              )
            else if (totalToday > 0) ...[
              progress,
              const SizedBox(height: AppSpacing.xs),
            ],
            FilledButton.icon(
              key: const ValueKey('home-now-done'),
              onPressed: onDone,
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: AppColors.onInk,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              icon: const Icon(Icons.check_rounded, size: 20),
              label: Text(context.l10n.homeNowDone),
            ),
          ],
        ),
      ],
    );
  }
}

/// Nothing to do next: what there is to say about today, and the quokka.
class _QuietHead extends StatelessWidget {
  const _QuietHead(
      {required this.text,
      required this.done,
      required this.total,
      required this.more,
      required this.onTap});

  final String more;

  final VoidCallback onTap;
  final String text;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) => _Head(
        onTap: onTap,
        face: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: QuokkaFace(
            mood: done > 0 && done == total ? QuokkaMood.happy : QuokkaMood.smile,
            width: 72,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: _Head.faceSide),
            child: WholeWordsText(
              text,
              key: const ValueKey('home-header-today'),
              style: AppTextStyles.display
                  .copyWith(fontSize: 22, height: 1.25, color: AppColors.ink),
            ),
          ),
          if (total > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            HomeTodayProgress(done: done, total: total, more: more),
          ],
        ],
      );
}

/// How many of today's activities are done: a disc for each (as far as they
/// fit) and «1 di 3 fatte»; read as «1 attività fatta su 3 oggi».
class HomeTodayProgress extends StatelessWidget {
  const HomeTodayProgress({super.key, required this.done, required this.total, this.more = ''});

  final int done;
  final int total;

  /// After it: «2 da segnare», «prossima alle 20:00».
  final String more;

  static const _discs = 5;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey('home-now-progress'),
      image: true,
      label: [context.l10n.homeNowProgress(done, total), if (more.isNotEmpty) more].join(', '),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (total <= _discs)
            for (var i = 0; i < total; i++)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < done ? AppColors.ink : null,
                  border: Border.all(color: AppColors.ink, width: 2.5),
                ),
              ),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              [context.l10n.homeTodayDoneOf(done, total), if (more.isNotEmpty) more].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    this.sign,
    this.pet,
    this.petName = '',
    this.when = '',
    this.late = false,
    this.done = false,
    this.birthday = false,
    this.strong = false,
    this.end,
    this.waiting,
    this.tapKey,
    this.onTap,
    this.onDone,
  });

  final String title;

  /// What kind of activity it is; null for a birthday.
  final Widget? sign;

  /// Null when the animal is not known here: only its name is.
  final PetProfile? pet;
  final String petName;
  final String when;

  /// From an earlier day and not done: marked «In ritardo».
  final bool late;
  final bool done;
  final bool birthday;

  /// What it says asks for an answer.
  final bool strong;

  /// In the place of the circle.
  final Widget? end;

  /// Whether it has arrived and waits: see [NoticeMarked].
  final int Function(ArrivedNotices notices)? waiting;
  final Key? tapKey;

  /// Opens the activity; null for a birthday, which has no page.
  final VoidCallback? onTap;
  final VoidCallback? onDone;

  Widget _signed(TextStyle style, Widget line) =>
      sign == null ? line : KindSignedLine(sign: sign!, style: style, child: line);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final small = AppTextStyles.bodySmall.copyWith(fontSize: 14, color: AppColors.secondaryText);
    final face = pet;
    final words = Row(
      children: [
        NoticeMarked(
          count: waiting ?? (_) => 0,
          dot: true,
          offset: const Offset(2, -1),
          child: SizedBox.square(
            dimension: 40,
            child: face == null
                ? Icon(Icons.pets_rounded, color: AppColors.secondaryText)
                : FittedBox(child: PetRingAvatar(pet: face, size: 40)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 15,
                  height: 1.25,
                  fontWeight: done ? FontWeight.w600 : FontWeight.w700,
                  color: done ? AppColors.secondaryText : AppColors.text,
                ),
              ),
              if (petName.isNotEmpty || when.isNotEmpty)
                _signed(
                  small,
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: petName),
                      if (petName.isNotEmpty && when.isNotEmpty) const TextSpan(text: ' · '),
                      TextSpan(
                        text: when,
                        style: late
                            ? TextStyle(color: AppColors.dangerStrong, fontWeight: FontWeight.w700)
                            : strong
                                ? TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)
                                : null,
                      ),
                    ]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    final mark = birthday
        ? Icon(Icons.cake_outlined, color: AppColors.text, size: 24)
        : ReminderDoneMark(done: done);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: onTap != null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: tapKey,
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppRadii.medium),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: isLowPhone(context) ? 48 : 50),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: words,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox.square(
          dimension: 48,
          child: end != null
              ? end!
              : onDone == null
              ? (done || birthday ? Center(child: mark) : null)
              : Semantics(
                  button: true,
                  label: '${l10n.remindersDoneTooltip}: $title',
                  excludeSemantics: true,
                  onTap: onDone,
                  child: InkResponse(onTap: onDone, radius: 24, child: Center(child: mark)),
                ),
        ),
      ],
    );
  }
}
