import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../reminders/domain/reminder_calendar.dart' show petsWithBirthdayOn;
import '../../data/birthday_greetings_store.dart';
import '../../data/pet_demo_store.dart';
import '../../domain/pet_format.dart';
import '../../domain/pet_models.dart';
import '../widgets/pet_presence.dart';
import 'birthday_cake.dart';
import 'birthday_confetti.dart';
import 'birthday_wish_ring.dart';

/// The animals to greet at this opening of the app: those whose birthday is
/// today and that were not greeted yet. Never one in Ricordi.
Future<List<PetProfile>> birthdaysToGreet(DateTime now) async {
  final pets = petsWithBirthdayOn(PetDemoStore.instance.list(), now);
  if (pets.isEmpty) return const [];
  final greeted = await const BirthdayGreetingsStore().greetedOn(now);
  return [
    for (final pet in pets)
      if (!greeted.contains(pet.id)) pet,
  ];
}

/// Opens the party of [pets], one after the other. Remembered before it opens:
/// an app closed halfway does not start it again.
Future<void> showBirthdayParty(BuildContext context, List<PetProfile> pets, DateTime now) async {
  await const BirthdayGreetingsStore().remember([for (final pet in pets) pet.id], now);
  if (!context.mounted) return;
  await showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 350),
    transitionBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, __, ___) => BirthdayParty(pets: pets, now: now),
  );
}

/// The birthday page (owner, 30/12): the photo of the animal, the wish that
/// glitters around it, confetti, and a cake whose candles go out one by one.
class BirthdayParty extends StatefulWidget {
  const BirthdayParty({super.key, required this.pets, required this.now});

  final List<PetProfile> pets;
  final DateTime now;

  static const duration = Duration(seconds: 9);

  /// Where it stays still with «reduce motion»: the wish is whole, the confetti
  /// in the air, the candles lit.
  static const still = 0.2;

  @override
  State<BirthdayParty> createState() => _BirthdayPartyState();
}

class _BirthdayPartyState extends State<BirthdayParty> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: BirthdayParty.duration);
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_time.isAnimating || _time.value > 0) return;
    _start();
  }

  void _start() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.value = BirthdayParty.still;
    } else {
      _time.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _next() {
    if (_index + 1 == widget.pets.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pet = widget.pets[_index];
    final birth = parsePetBirthdayLabel(pet.birthDateLabel);
    final years = birth == null ? 0 : widget.now.year - birth.year;
    final scene = ScenePalette.of(IslandScene.birthday, dark: AppColors.isDark);
    // The cake and the confetti keep their bright colours in the dark too.
    final bright = ScenePalette.of(IslandScene.birthday, dark: false);
    final last = _index + 1 == widget.pets.length;
    final wish = l10n.notificationsBirthdayTitle(pet.name);

    return Material(
      color: scene.sky,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: room.maxHeight - 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BirthdayWishRing(
                              key: ValueKey('ring-${pet.id}'),
                              wish: wish,
                              time: _time,
                              scene: scene,
                              side: math.min(room.maxWidth - 32, 340),
                              child: PetPresence(
                                key: ValueKey('party-${pet.id}'),
                                pet: pet,
                                size: 158,
                                festive: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (years > 0)
                              Text(
                                l10n.notificationsBirthdayBody(years),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.title.copyWith(color: scene.onSky),
                              ),
                            const SizedBox(height: 16),
                            BirthdayCake(
                                time: _time, scene: bright, smoke: scene.onSky, years: years),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(last ? l10n.commonClose : l10n.commonNext),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Over everything, and touched by nothing.
          Positioned.fill(child: BirthdayConfetti(time: _time, scene: bright)),
        ],
      ),
    );
  }
}
