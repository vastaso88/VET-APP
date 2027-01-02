import 'dart:math' as math;

import 'avatar_spec.dart';

/// What an avatar can do on its own, with how long it takes in seconds.
enum AvatarAction {
  watch(3.2, tranquil: 5, curious: 4, lively: 2),
  walk(4, tranquil: 4, curious: 5, lively: 4),
  run(4, tranquil: 1, curious: 3, lively: 6),
  jump(3, tranquil: 1, curious: 3, lively: 5),
  groom(5.6, tranquil: 5, curious: 4, lively: 2),
  play(3.6, tranquil: 2, curious: 4, lively: 6),
  stretch(4, tranquil: 4, curious: 2, lively: 2),
  roll(6, tranquil: 2, curious: 3, lively: 4),
  cuddle(5, tranquil: 5, curious: 3, lively: 2),
  rest(10.4, tranquil: 4, curious: 2, lively: 1);

  const AvatarAction(
    this.seconds, {
    required this.tranquil,
    required this.curious,
    required this.lively,
  });

  final double seconds;

  /// How often it comes up, by temperament.
  final int tranquil, curious, lively;

  bool get isIntense => this == run || this == jump;

  int weight(AvatarTemperament temperament) => switch (temperament) {
        AvatarTemperament.tranquil => tranquil,
        AvatarTemperament.curious => curious,
        AvatarTemperament.lively => lively,
      };
}

enum AvatarTemperament { tranquil, curious, lively }

/// Chooses what comes next: never something just done, never two exertions in a row.
class AvatarDirector {
  AvatarDirector([math.Random? random, this.among]) : _random = random ?? math.Random();

  /// The only actions it may choose; null = all. At least five, or it runs out of them.
  final Set<AvatarAction>? among;

  /// For an animal that stands in a page, with words beside it: it goes nowhere, and no
  /// ball comes rolling in.
  static const inPlace = {
    AvatarAction.watch,
    AvatarAction.jump,
    AvatarAction.groom,
    AvatarAction.stretch,
    AvatarAction.roll,
    AvatarAction.cuddle,
    AvatarAction.rest,
  };

  /// For a party.
  static const cheerful = {
    AvatarAction.watch,
    AvatarAction.jump,
    AvatarAction.stretch,
    AvatarAction.roll,
    AvatarAction.cuddle,
  };

  final math.Random _random;
  final _recent = <AvatarAction>[];

  static const _openings = {
    AvatarAction.walk,
    AvatarAction.run,
    AvatarAction.jump,
    AvatarAction.groom,
    AvatarAction.play,
  };

  ({AvatarAction action, double rate}) next(
    AvatarSpecies species,
    AvatarTemperament temperament,
  ) {
    final favourite = switch (species) {
      AvatarSpecies.dog => AvatarAction.play,
      AvatarSpecies.cat => AvatarAction.groom,
      AvatarSpecies.rabbit => AvatarAction.walk,
      AvatarSpecies.rodent => AvatarAction.roll,
    };
    final choices = {
      for (final action in AvatarAction.values)
        if ((among?.contains(action) ?? true) &&
            !_recent.contains(action) &&
            !(action.isIntense && (_recent.lastOrNull?.isIntense ?? false)) &&
            (_recent.isNotEmpty || _openings.contains(action)))
          action: action.weight(temperament) * (action == favourite ? 1.5 : 1),
    };
    var draw = _random.nextDouble() * choices.values.fold(0.0, (sum, weight) => sum + weight);
    var action = choices.keys.last;
    for (final MapEntry(key: choice, value: weight) in choices.entries) {
      draw -= weight;
      if (draw < 0) {
        action = choice;
        break;
      }
    }
    _recent.add(action);
    if (_recent.length > 3) _recent.removeAt(0);
    final rate = action == AvatarAction.watch
        ? .7 + .52 * _random.nextDouble()
        : .92 + .16 * _random.nextDouble();
    return (action: action, rate: rate);
  }
}

double avatarMix(double a, double b, double t) => a + (b - a) * t;

/// Eases from 0 to 1.
double avatarSmooth(double t) => t <= 0 ? 0 : (t >= 1 ? 1 : t * t * (3 - 2 * t));

double avatarWave(double t) => math.sin(2 * math.pi * t);

double avatarRamp(double t, double a, double b) => avatarSmooth((t - a) / (b - a));

/// Rises from [a] to [b], stays, and falls from [c] to [d].
double avatarHold(double t, double a, double b, double c, double d) =>
    avatarRamp(t, a, b) * (1 - avatarRamp(t, c, d));

const _hold = avatarHold;
const _wave = avatarWave;
const _ramp = avatarRamp;

/// An instant of a movement: how much of each gesture there is. All at zero = the
/// animal standing still.
class AvatarPose {
  // The face, the ears and the tail.
  double breath = 0, blink = 0, gazeX = 0, gazeY = 0, tilt = 0, left = 0, right = 0;
  double sweep = 0, tip = 0;

  // The body of every animal.
  double fore = 0, rear = 0, sleep = 0, bow = 0, sit = 0;
  double flight = 0, spring = 0, land = 0, wipe = 0;

  // Dogs and cats.
  double walk = 0, run = 0, groom = 0, lick = 0, roll = 0, kick = 0;
  double pant = 0, purr = 0, knead = 0, vibration = 0, track = 0, lift = 0, reach = 0;

  // Rabbits and rodents.
  double nose = 0, pace = 0, speed = 0, wash = 0, search = 0, eat = 0, chew = 0, leaf = 0;

  /// Where the legs are in their stride; null when they are not walking.
  double? phase, cycle;

  /// Seconds since the ball came in; null = no ball.
  double? ball;

  double ear(AvatarSide side) => side == AvatarSide.left ? left : right;

  /// This pose with [weight] of the [previous] one still in it, to pass from one
  /// movement to the next. The stride and the ball are not a matter of degree.
  AvatarPose blendedFrom(AvatarPose previous, double weight) {
    double of(double from, double to) => from * weight + to * (1 - weight);
    final p = previous;
    return AvatarPose()
      ..breath = of(p.breath, breath)
      ..blink = of(p.blink, blink)
      ..gazeX = of(p.gazeX, gazeX)
      ..gazeY = of(p.gazeY, gazeY)
      ..tilt = of(p.tilt, tilt)
      ..left = of(p.left, left)
      ..right = of(p.right, right)
      ..sweep = of(p.sweep, sweep)
      ..tip = of(p.tip, tip)
      ..fore = of(p.fore, fore)
      ..rear = of(p.rear, rear)
      ..sleep = of(p.sleep, sleep)
      ..bow = of(p.bow, bow)
      ..sit = of(p.sit, sit)
      ..flight = of(p.flight, flight)
      ..spring = of(p.spring, spring)
      ..land = of(p.land, land)
      ..wipe = of(p.wipe, wipe)
      ..walk = of(p.walk, walk)
      ..run = of(p.run, run)
      ..groom = of(p.groom, groom)
      ..lick = of(p.lick, lick)
      ..roll = of(p.roll, roll)
      ..kick = of(p.kick, kick)
      ..pant = of(p.pant, pant)
      ..purr = of(p.purr, purr)
      ..knead = of(p.knead, knead)
      ..vibration = of(p.vibration, vibration)
      ..track = of(p.track, track)
      ..lift = of(p.lift, lift)
      ..reach = of(p.reach, reach)
      ..nose = of(p.nose, nose)
      ..pace = of(p.pace, pace)
      ..speed = of(p.speed, speed)
      ..wash = of(p.wash, wash)
      ..search = of(p.search, search)
      ..eat = of(p.eat, eat)
      ..chew = of(p.chew, chew)
      ..leaf = of(p.leaf, leaf)
      ..phase = phase ?? p.phase
      ..cycle = cycle ?? p.cycle
      ..ball = ball;
  }
}

/// The pose of [species] [t] seconds into [action]. The same instant always gives the
/// same pose: nothing here keeps time.
AvatarPose avatarPoseAt(AvatarSpecies species, AvatarAction action, double t) => species.isSmall
    ? _smallPose(action, t, rabbit: species == AvatarSpecies.rabbit)
    : _bigPose(action, t, dog: species == AvatarSpecies.dog);

AvatarPose _bigPose(AvatarAction action, double t, {required bool dog}) {
  final p = AvatarPose();
  switch (action) {
    case AvatarAction.watch:
      p
        ..left = _hold(t, 0, .15, .38, .84)
        ..right = .83 * _hold(t, .13, .31, 1.05, 1.42)
        ..gazeX = .74 * _hold(t, .1, .24, 1.91, 2.18)
        ..gazeY = -.69 * _hold(t, .15, .37, 1.42, 2)
        ..tilt = (dog ? .96 : .61) * _hold(t, .28, .84, 1.69, 2.34)
        ..breath = _hold(t, 0, 1.38, 1.45, 3.2)
        ..blink = _hold(t, 2.18, 2.27, 2.32, 2.44)
        ..sweep = _hold(t, .47, .86, 2.26, 2.95) * (dog ? .53 + .47 * _wave(1.7 * t) : .45)
        ..tip = _hold(t, .72, 1.23, 1.48, 2.84) * _wave(t - .19);
    case AvatarAction.walk:
      final phase = t * (dog ? 1 : 1.25);
      final wag = t * (dog ? 1.5 : 1);
      p
        ..walk = 1
        ..phase = phase
        ..tilt = .22 * _wave(phase - .24) + .12 * _wave(phase * 2)
        ..gazeX = -.76
        ..left = .27 * _wave(phase * 2 - .25)
        ..right = .24 * _wave(phase * 2 - .13)
        ..sweep = .5 + .44 * _wave(wag)
        ..tip = .59 * _wave(wag - .16)
        ..blink = _hold(t % 4, 1.58, 1.66, 1.69, 1.8);
    case AvatarAction.run:
      final phase = t * (dog ? 2 : 2.25);
      p
        ..run = 1
        ..phase = phase
        ..gazeX = -.93
        ..tilt = .28 * _wave(phase - .22)
        ..left = .56 + .32 * _wave(phase - .32)
        ..right = .5 + .4 * _wave(phase - .25)
        ..sweep = .39 + .29 * _wave(phase - .14)
        ..tip = .52 * _wave(phase - .22)
        ..pant = dog ? .55 + .17 * _wave(phase - .18) : 0
        ..blink = _hold(t, 2.1, 2.16, 2.19, 2.28);
    case AvatarAction.jump:
      _jump(p, t, dog: dog);
    case AvatarAction.groom:
      final licking = _hold(t, 1.33, 1.54, dog ? 3.87 : 2.68, dog ? 4.1 : 2.91);
      p
        ..sit = _hold(t, 0, .72, 4.76, 5.55)
        ..groom = _hold(t, .62, 1.36, 4.13, 4.93)
        ..lick = licking * (.5 - .5 * math.cos(2 * math.pi * (t - 1.42) * (dog ? 1.86 : 2.25)))
        ..wipe = dog
            ? 0
            : _hold(t, 2.77, 3.16, 3.24, 3.57) + .91 * _hold(t, 3.52, 3.86, 3.92, 4.28)
        ..blink = math.max(_hold(t, 1.54, 1.74, 2.42, 2.77), _hold(t, 2.83, 3.07, 4.09, 4.44))
        ..breath = .53 * _hold(t, 1.6, 2.27, 2.35, 3.16)
        ..sweep = .4 * _hold(t, .63, 1.25, 1.32, 2.03)
        ..tip = .6 * _hold(t, 3.53, 4.27, 4.39, 5.22);
      p
        ..gazeY = p.groom
        ..tilt = -.42 * p.groom + .24 * p.lick - .23 * p.wipe
        ..left = .6 * p.wipe
        ..right = .48 * _hold(t, 4.18, 4.34, 4.46, 4.75);
    case AvatarAction.play:
      p
        ..ball = t
        ..track = _hold(t, .16, .91, 2.1, 3.2)
        ..left = _hold(t, .08, .28, .69, 1.34)
        ..fore = .42 * _hold(t, .36, 1.21, 1.8, 2.75)
        ..tilt = -.48 * _hold(t, .34, 1, 1.31, 1.66) + .39 * _hold(t, 1.74, 2.26, 2.4, 3.1)
        ..lift = _hold(t, .99, 1.52, 1.55, 1.8) + .53 * _hold(t, 1.82, 2.11, 2.14, 2.73)
        ..reach = _hold(t, 1.51, 1.82, 1.93, 2.7)
        ..tip = _hold(t, .6, 1.39, 1.57, 2.75)
        ..blink = _hold(t, 2.62, 2.71, 2.74, 2.84);
      p
        ..gazeY = .89 * p.track
        ..gazeX = -.86 * p.track
        ..rear = .21 * p.track
        ..sweep = p.track * (dog ? .49 + .46 * _wave(t * 1.6) : .7);
    case AvatarAction.stretch:
      _stretch(p, t);
    case AvatarAction.roll:
      p
        ..fore = _hold(t, 0, .82, 4.94, 6)
        ..rear = _hold(t, .28, 1.1, 4.74, 5.75);
      _roll(p, t - 1.09, dog: dog);
    case AvatarAction.cuddle:
      p
        ..fore = 1
        ..rear = 1;
      _cuddle(p, t, dog: dog);
    case AvatarAction.rest:
      _rest(p, t);
  }
  return p;
}

void _jump(AvatarPose p, double t, {required bool dog}) {
  // The hind legs push off last. The forelegs break the landing first.
  final u = ((t - .98) / .78).clamp(0.0, 1.0);
  p
    ..flight = 4 * u * (1 - u)
    ..spring = _hold(t, .7, .98, 1.05, 1.39)
    ..land = _hold(t, 1.34, 1.71, 1.78, 2.08)
    ..fore = .68 * _hold(t, .19, .64, .69, .97) + .74 * _hold(t, 1.76, 1.97, 2.03, 2.49)
    ..rear = .74 * _hold(t, .24, .68, .75, 1.01) + .59 * _hold(t, 1.86, 2.11, 2.17, 2.58)
    ..gazeY = -.98 * _hold(t, 0, .32, .98, 1.39) + .78 * _hold(t, 1.4, 1.66, 1.95, 2.25)
    ..blink = _hold(t, 1.83, 1.93, 2, 2.16)
    ..left = .57 * _hold(t, .61, .89, 1.39, 1.81)
    ..sweep = .74 * _hold(t, .27, .68, .77, 1.17) +
        (dog ? .7 : .45) * _hold(t, 1.63, 2.09, 2.23, 2.91);
  p
    ..right = p.left
    ..tilt = -.48 * p.spring + .37 * p.land
    ..tip = .7 * _hold(t, .42, .71, .83, 1.22) - .56 * p.flight;
}

void _stretch(AvatarPose p, double t) {
  p
    ..bow = _hold(t, .15, 1.38, 2.42, 3.89)
    ..blink = _hold(t, .61, 1.14, 2.27, 3.1)
    ..tip = _hold(t, .73, 1.65, 2.46, 3.66)
    ..tilt = .55 * _hold(t, 2.58, 3.16, 3.22, 3.94);
  p
    ..fore = p.bow
    ..sweep = p.tip;
}

void _rest(AvatarPose p, double t) {
  p
    ..fore = _hold(t, .38, 1.66, 6.82, 7.66)
    ..rear = _hold(t, .56, 2, 5.64, 6.52)
    ..sleep = _hold(t, 2.1, 3.04, 4.7, 5.54)
    ..bow = _hold(t, 5.38, 6.36, 6.9, 7.64)
    ..sit = _hold(t, 7.7, 8.5, 9.24, 10.22)
    ..breath = .5 - .5 * math.cos(t * 2 * math.pi / 2.6)
    ..left = _hold(t, 4.62, 4.82, 4.88, 5.31)
    ..right = .6 * _hold(t, 5.05, 5.19, 5.21, 5.68)
    ..tip = _hold(t, 5.78, 6.66, 6.7, 7.94);
  p
    ..blink = math.max(
      p.sleep,
      math.max(_hold(t, .31, .4, .44, .55), _hold(t, 6.07, 6.4, 6.8, 7.36)),
    )
    ..gazeX = -.68 * p.fore
    ..gazeY = .55 * p.fore - .5 * p.bow
    ..tilt = -.48 * p.sleep + .56 * _hold(t, 4.87, 5.54, 5.85, 6.2)
    ..sweep = .7 * p.bow;
}

void _roll(AvatarPose p, double t, {required bool dog}) {
  final w = _hold(t, 0, .98, 2.38, 3.54);
  final pedal = _hold(t, .68, 1.21, 2.39, 2.91);
  p
    ..roll = w * (1 - .12 * pedal * (.5 + .5 * _wave(t * 1.72)))
    ..kick = pedal * _wave(t * (dog ? 1.87 : 2.17))
    ..tilt = .52 * pedal * _wave(t * 1.1)
    ..blink = math.max(_hold(t, .05, .38, .99, 1.4), _hold(t, 2.42, 2.8, 3.16, 3.66))
    ..gazeX = w * .55
    ..left = .7 * w
    ..right = .6 * w
    ..sweep = w * (.44 + .42 * _wave(t * 1.31))
    ..tip = .78 * w * _wave(t * 1.31 - .23);
}

void _cuddle(AvatarPose p, double t, {required bool dog}) {
  final w = _hold(t, 0, .6, 3.97, 5);
  final pulse = _wave(t * (dog ? 2.45 : .66));
  p
    ..pant = dog ? w * (.76 + .24 * pulse) : 0
    ..purr = dog ? 0 : w
    ..breath = w * (.5 + .48 * pulse)
    ..tilt = w * (dog ? .7 * _wave(t * .4) : -.5 + .36 * pulse)
    ..blink = dog
        ? _hold(t, 1.8, 1.93, 2, 2.14)
        : math.max(_hold(t, .54, 1.08, 1.93, 2.57), _hold(t, 2.75, 3.15, 3.78, 4.42))
    ..sweep = w * (dog ? .5 + .48 * _wave(t * 2.15) : .25 + .24 * pulse)
    ..tip = w * .67 * _wave(t * (dog ? 2.15 : .66) - .14)
    ..right = w * .44 * _wave(t * .89);
  p
    ..knead = p.purr * _wave(t * 1.38)
    ..vibration = p.purr * _wave(t * 8.6);
}

/// The same actions, as a rabbit or a rodent does them: «roll» is sniffing around,
/// «cuddle» nibbling a leaf, «play» sitting up to look.
AvatarPose _smallPose(AvatarAction action, double t, {required bool rabbit}) {
  final span = action.seconds;
  final w = _hold(t, 0, .4, span - .45, span);
  final p = switch (action) {
    AvatarAction.rest ||
    AvatarAction.stretch ||
    AvatarAction.watch ||
    AvatarAction.jump =>
      _bigPose(action, t, dog: false),
    _ => AvatarPose(),
  };
  p.nose = _wave(t * (rabbit ? 3.8 : 5.2)) * w * (1 - p.sleep);
  switch (action) {
    case AvatarAction.run || AvatarAction.walk:
      final fast = action == AvatarAction.run;
      final phase = t * (rabbit ? (fast ? 2 : 1.25) : (fast ? 3.25 : 2));
      p
        ..pace = w
        ..speed = fast ? 1 : 0
        ..cycle = phase
        ..gazeX = -.87 * w
        ..tilt = _wave(phase - .16) * .27 * w
        ..sweep = (.58 + .39 * _wave(phase - .3)) * w
        ..left = w * (.82 + .24 * _wave(phase - .17))
        ..right = w * (.78 + .22 * _wave(phase - .29))
        ..blink = _hold(t, 1.48, 1.56, 1.61, 1.74);
    case AvatarAction.groom:
      p
        ..wash = _hold(t, .49, 1.39, 4.27, 5.27)
        ..wipe = (.5 + .5 * _wave(t * 1.35)) * _hold(t, 1.46, 1.82, 3.8, 4.27)
        ..blink = _hold(t, 1.29, 1.62, 4.07, 4.68)
        ..sit = w * .43;
      p
        ..tilt = .55 * p.wash * _wave(t * .52)
        ..left = p.wipe * .66;
    case AvatarAction.roll || AvatarAction.play:
      final sniff = action == AvatarAction.roll;
      p
        ..search = sniff ? _hold(t, .1, .98, 2.1, 2.8) + _hold(t, 3, 3.68, 4.97, 5.86) : 0
        ..sit = sniff ? 0 : _hold(t, .16, .94, 2.43, 3.48)
        ..gazeX = w * _wave(.35 * t)
        ..tilt = w * _wave(.36 * t) * .72
        ..left = w * (.47 + .41 * _wave(t * .83))
        ..right = w * (.51 + .43 * _wave(t * .74))
        ..blink = _hold(t, 2.43, 2.56, 2.63, 2.81)
        ..sweep = w * .8;
      p.gazeY = p.search - .6 * p.sit;
    case AvatarAction.cuddle:
      p
        ..eat = _hold(t, .08, .54, 4.18, 4.94)
        ..tilt = .38 * w * _wave(t * .53)
        ..gazeY = .5 * w
        ..blink = _hold(t, 2.35, 2.49, 2.59, 2.76)
        ..right = _hold(t, 1.72, 1.93, 2.06, 2.42)
        ..breath = .6 * w;
      p
        ..chew = p.eat * _wave(t * (rabbit ? 3.6 : 5))
        ..leaf = p.eat * (1 - .74 * _ramp(t, .56, 4.55));
    case AvatarAction.rest ||
          AvatarAction.stretch ||
          AvatarAction.watch ||
          AvatarAction.jump:
      break;
  }
  return p;
}
