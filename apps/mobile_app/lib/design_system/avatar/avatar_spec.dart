import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import '../tokens/avatar_inks.dart';

/// The animals the avatars can draw. Any other keeps its photo or species figure.
enum AvatarSpecies {
  dog(
    bodies: ['athletic', 'low', 'powerful'],
    heads: ['tapered', 'broad', 'shepherd'],
    ears: ['drop', 'upright', 'folded'],
    tails: ['saber', 'curl', 'feather'],
  ),
  cat(
    bodies: ['slender', 'compact', 'stocky'],
    heads: ['wedge', 'round', 'tufted'],
    ears: ['high', 'round', 'short'],
    tails: ['slim', 'curved', 'plume'],
  ),
  rabbit(
    bodies: ['dwarf', 'lop', 'lion'],
    heads: ['button', 'full', 'mane'],
    ears: ['spoon', 'lance', 'pendant'],
    tails: ['cotton'],
  ),
  rodent(
    bodies: ['hamster', 'cavy', 'mouse'],
    heads: ['pouch', 'fine'],
    ears: ['cup', 'petal', 'disc'],
    tails: ['nub', 'absent', 'thread'],
  );

  const AvatarSpecies({
    required this.bodies,
    required this.heads,
    required this.ears,
    required this.tails,
  });

  final List<String> bodies, heads, ears, tails;

  bool get isSmall => this == rabbit || this == rodent;

  /// The tail a build always has, where it is not a choice.
  String? tailOf(String body) => switch (this) {
        rabbit => 'cotton',
        rodent => tails[bodies.indexOf(body)],
        _ => null,
      };
}

/// The sides are the animal's own: its right is on the left of the screen.
enum AvatarSide {
  right(-1, 'R'),
  left(1, 'L');

  const AvatarSide(this.sign, this.suffix);

  final int sign;
  final String suffix;

  AvatarSide get other => this == right ? left : right;
}

@immutable
class AvatarEar {
  const AvatarEar(this.shape, {this.notch = false, this.tone});

  final String shape;
  final bool notch;

  /// Null for a cat, whose ears have the colour of the coat.
  final String? tone;

  AvatarEar copyWith({String? shape, bool? notch, String? tone}) => AvatarEar(
        shape ?? this.shape,
        notch: notch ?? this.notch,
        tone: tone ?? this.tone,
      );
}

/// A patch of the coat: at most one of each [shape] on each [side]. [x] and [y]
/// move it from its place (-10..10, hundredths of the region), [scale] is 80..120.
@immutable
class AvatarMark {
  const AvatarMark(this.shape, this.side, {this.x = 0, this.y = 0, this.scale = 100});

  static const shapes = ['eye_patch', 'half_muzzle', 'flank_oval', 'sock'];
  static const reach = 10;
  static const minScale = 80;
  static const maxScale = 120;

  final String shape;
  final AvatarSide side;
  final int x, y, scale;

  String get key => '$shape:${side.name}';

  AvatarMark copyWith({AvatarSide? side, int? x, int? y, int? scale}) => AvatarMark(
        shape,
        side ?? this.side,
        x: x ?? this.x,
        y: y ?? this.y,
        scale: scale ?? this.scale,
      );
}

/// How to draw one animal: choices from the catalogue of its species, never a
/// drawing, a photo or anything about the owner or the animal's health
/// (docs/design/avatars/06_dati_e_versioni.md on `feature/pet-avatars`).
@immutable
class AvatarSpec {
  AvatarSpec({
    required this.species,
    required this.body,
    required this.longFur,
    required this.head,
    required Map<AvatarSide, AvatarEar> ears,
    required Map<AvatarSide, String> eyes,
    required this.base,
    this.accent = 'auto',
    this.bib = 'none',
    this.blaze = 'none',
    List<AvatarMark> marks = const [],
    required this.tail,
    required this.tailTone,
    this.contrastTip = false,
    this.height = 100,
    this.width = 100,
    this.headSize = 100,
  })  : ears = Map.unmodifiable(ears),
        eyes = Map.unmodifiable(eyes),
        // Always in the same order, so that equal avatars are equal recipes.
        marks = List.unmodifiable([...marks]..sort((a, b) => a.key.compareTo(b.key)));

  /// An animal with nothing of its own yet: no patch, one quiet colour.
  factory AvatarSpec.plain(AvatarSpecies species, {String? body}) {
    const tone = '#b5ada4';
    final build = body ?? species.bodies.first;
    final (head, ear) = switch (build) {
      'cavy' => ('pouch', 'petal'),
      'mouse' => ('fine', 'disc'),
      _ => (species.heads.first, species.ears.first),
    };
    final one = AvatarEar(ear, tone: species == AvatarSpecies.cat ? null : tone);
    return AvatarSpec(
      species: species,
      body: build,
      longFur: false,
      head: head,
      ears: {for (final side in AvatarSide.values) side: one},
      eyes: {for (final side in AvatarSide.values) side: 'deep_sage'},
      base: tone,
      tail: species.tailOf(build) ?? species.tails.first,
      tailTone: tone,
    );
  }

  /// The version written by this app. The versions 1 and 2 of the laboratory are read
  /// too: the same recipe, without the custom colours and the proportions.
  static const schemaVersion = 3;

  static const bibs = ['none', 'slim', 'ruff'];
  static const blazes = ['none', 'thin', 'wide'];
  static const irises = ['sage', 'deep_sage'];
  static const minProportion = 90;
  static const maxProportion = 110;

  /// The shapes of head that only exist with a long coat.
  static const longHeads = {'tufted', 'mane'};

  final AvatarSpecies species;
  final String body;
  final bool longFur;
  final String head;
  final Map<AvatarSide, AvatarEar> ears;
  final Map<AvatarSide, String> eyes;
  final String base;

  /// Patches, chest and blaze; `auto` = what stands out on [base].
  final String accent;
  final String bib;
  final String blaze;
  final List<AvatarMark> marks;
  final String tail;
  final String tailTone;
  final bool contrastTip;

  /// Percentages of the drawing, 90..110.
  final int height, width, headSize;

  Color get coatColor => AvatarInks.coat(base);
  Color get markColor => AvatarInks.marks(base, accent);

  AvatarSpec copyWith({
    String? body,
    bool? longFur,
    String? head,
    Map<AvatarSide, AvatarEar>? ears,
    Map<AvatarSide, String>? eyes,
    String? base,
    String? accent,
    String? bib,
    String? blaze,
    List<AvatarMark>? marks,
    String? tail,
    String? tailTone,
    bool? contrastTip,
    int? height,
    int? width,
    int? headSize,
  }) =>
      AvatarSpec(
        species: species,
        body: body ?? this.body,
        longFur: longFur ?? this.longFur,
        head: head ?? this.head,
        ears: ears ?? this.ears,
        eyes: eyes ?? this.eyes,
        base: base ?? this.base,
        accent: accent ?? this.accent,
        bib: bib ?? this.bib,
        blaze: blaze ?? this.blaze,
        marks: marks ?? this.marks,
        tail: tail ?? this.tail,
        tailTone: tailTone ?? this.tailTone,
        contrastTip: contrastTip ?? this.contrastTip,
        height: height ?? this.height,
        width: width ?? this.width,
        headSize: headSize ?? this.headSize,
      );

  // --- the changes that carry others with them --------------------------------

  /// The ears and the tail of the old colour follow; the ones of another stay.
  AvatarSpec withBase(String tone) => copyWith(
        base: tone,
        tailTone: tailTone == base ? tone : null,
        ears: {
          for (final MapEntry(key: side, value: ear) in ears.entries)
            side: ear.tone == base ? ear.copyWith(tone: tone) : ear,
        },
      );

  AvatarSpec withBody(String value) {
    if (value == body) return this;
    final next = copyWith(body: value, tail: species.tailOf(value));
    if (species != AvatarSpecies.rodent) return next;
    // A hamster, a guinea pig and a mouse are three animals, not three builds.
    final model = AvatarSpec.plain(species, body: value);
    return next.copyWith(
      head: model.head,
      ears: {
        for (final side in AvatarSide.values)
          side: ears[side]!.copyWith(shape: model.ears[side]!.shape),
      },
    );
  }

  /// A short coat has no ruff, tufts or mane.
  AvatarSpec withFur({required bool long}) => copyWith(
        longFur: long,
        head: long
            ? null
            : switch (head) {
                'mane' => 'full',
                'tufted' => 'round',
                _ => null,
              },
        bib: !long && bib == 'ruff' ? 'slim' : null,
      );

  AvatarSpec withHead(String value) =>
      copyWith(head: value, longFur: longHeads.contains(value) ? true : null);

  AvatarSpec withBib(String value) =>
      copyWith(bib: value, longFur: value == 'ruff' ? true : null);

  AvatarSpec withEar(AvatarSide side, AvatarEar ear) => copyWith(ears: {...ears, side: ear});

  AvatarSpec withEye(AvatarSide side, String iris) => copyWith(eyes: {...eyes, side: iris});

  AvatarSpec withSideOnBoth(AvatarSide side) => copyWith(
        ears: {for (final each in AvatarSide.values) each: ears[side]!},
        eyes: {for (final each in AvatarSide.values) each: eyes[side]!},
      );

  AvatarMark? markOf(String key) => marks.where((mark) => mark.key == key).firstOrNull;

  /// [mark] in the place of the one called [key]; null takes it off.
  AvatarSpec withMark(String key, AvatarMark? mark) => copyWith(marks: [
        for (final each in marks)
          if (each.key != key) each,
        if (mark != null) mark,
      ]);

  // --- JSON -------------------------------------------------------------------

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'catalogVersion': '${species.name}.1',
        'species': species.name,
        'body': body,
        'fur': longFur ? 'long' : 'short',
        'head': head,
        'ears': {
          for (final side in AvatarSide.values)
            side.name: {
              'shape': ears[side]!.shape,
              'notch': ears[side]!.notch,
              if (ears[side]!.tone case final tone?) 'tone': tone,
            },
        },
        'eyes': {for (final side in AvatarSide.values) side.name: eyes[side]},
        'coat': {
          'base': base,
          'accent': accent,
          'bib': bib,
          'blaze': blaze,
          'marks': [
            for (final mark in marks)
              {
                'shape': mark.shape,
                'side': mark.side.name,
                'x': mark.x,
                'y': mark.y,
                'scale': mark.scale,
              },
          ],
        },
        'tail': {
          'shape': tail,
          'tone': tailTone,
          'tip': contrastTip ? 'contrast' : 'solid',
        },
        'proportions': {'height': height, 'width': width, 'head': headSize},
      };

  /// Throws a [FormatException] for anything that is not exactly a recipe of a known
  /// version: half an animal is never drawn.
  factory AvatarSpec.fromJson(Object? json) {
    final version = json is Map ? json['schemaVersion'] : null;
    if (version is! int || version < 1 || version > schemaVersion) {
      throw const FormatException('schemaVersion');
    }
    final root = _object(json, {
      'schemaVersion', 'catalogVersion', 'species', 'body', 'fur', 'head', 'ears', //
      'eyes', 'coat', 'tail', if (version > 1) 'proportions', //
    });
    final species = AvatarSpecies.values.asNameMap()[root['species']] ??
        (throw const FormatException('species'));
    if (root['catalogVersion'] != '${species.name}.1') {
      throw const FormatException('catalogVersion');
    }
    final body = _one(root['body'], species.bodies);
    final longFur = _one(root['fur'], const ['short', 'long']) == 'long';
    final head = _one(root['head'], species.heads);
    final sides = {for (final side in AvatarSide.values) side.name};
    final ears = _object(root['ears'], sides);
    final eyes = _object(root['eyes'], sides);
    final coat = _object(
        root['coat'], {'base', 'bib', 'blaze', 'marks', if (version > 2) 'accent'});
    final tail = _object(root['tail'], const {'shape', 'tone', 'tip'});
    final bib = _one(coat['bib'], bibs);
    final accent = version > 2 ? coat['accent'] : 'auto';
    final proportions = version > 1
        ? _object(root['proportions'], const {'height', 'width', 'head'})
        : const {'height': 100, 'width': 100, 'head': 100};
    int percent(String key) => _whole(proportions[key], minProportion, maxProportion);

    final marks = coat['marks'];
    if (marks is! List) throw const FormatException('marks');
    final read = [for (final mark in marks) _mark(mark)];
    if ({for (final mark in read) mark.key}.length != read.length) {
      throw const FormatException('marks');
    }
    if (!longFur && (bib == 'ruff' || longHeads.contains(head))) {
      throw const FormatException('fur');
    }
    final shape = _one(tail['shape'], species.tails);
    if (shape != (species.tailOf(body) ?? shape)) throw const FormatException('tail');

    AvatarEar ear(AvatarSide side) {
      final cat = species == AvatarSpecies.cat;
      final value = _object(ears[side.name], {'shape', 'notch', if (!cat) 'tone'});
      final notch = value['notch'];
      if (notch is! bool) throw const FormatException('notch');
      return AvatarEar(
        _one(value['shape'], species.ears),
        notch: notch,
        tone: cat ? null : _tone(value['tone']),
      );
    }

    return AvatarSpec(
      species: species,
      body: body,
      longFur: longFur,
      head: head,
      ears: {for (final side in AvatarSide.values) side: ear(side)},
      eyes: {for (final side in AvatarSide.values) side: _one(eyes[side.name], irises)},
      base: _tone(coat['base']),
      accent: accent == 'auto' ? 'auto' : _tone(accent),
      bib: bib,
      blaze: _one(coat['blaze'], blazes),
      marks: read,
      tail: shape,
      tailTone: _tone(tail['tone']),
      contrastTip: _one(tail['tip'], const ['solid', 'contrast']) == 'contrast',
      height: percent('height'),
      width: percent('width'),
      headSize: percent('head'),
    );
  }

  static AvatarMark _mark(Object? json) {
    final value = _object(json, const {'shape', 'side', 'x', 'y', 'scale'});
    return AvatarMark(
      _one(value['shape'], AvatarMark.shapes),
      AvatarSide.values.byName(_one(value['side'], const ['right', 'left'])),
      x: _whole(value['x'], -AvatarMark.reach, AvatarMark.reach),
      y: _whole(value['y'], -AvatarMark.reach, AvatarMark.reach),
      scale: _whole(value['scale'], AvatarMark.minScale, AvatarMark.maxScale),
    );
  }

  static Map<Object?, Object?> _object(Object? value, Set<String> keys) {
    if (value is Map && setEquals(value.keys.toSet(), keys)) return value;
    throw FormatException(keys.join(', '));
  }

  static String _one(Object? value, List<String> choices) =>
      choices.contains(value) ? value! as String : throw FormatException(choices.join(', '));

  static String _tone(Object? value) => value is String && AvatarInks.isTone(value)
      ? value
      : throw const FormatException('tone');

  static int _whole(Object? value, int min, int max) => value is int && value >= min && value <= max
      ? value
      : throw FormatException('$min..$max');

  late final String _code = jsonEncode(toJson());

  @override
  bool operator ==(Object other) => other is AvatarSpec && other._code == _code;

  @override
  int get hashCode => _code.hashCode;
}

/// Any animal of the catalogue of [species]; a rodent keeps its [body], which says
/// which animal it is.
AvatarSpec randomAvatar(AvatarSpecies species, math.Random random, {String? body}) {
  T pick<T>(List<T> list) => list[random.nextInt(list.length)];
  bool chance(double p) => random.nextDouble() < p;
  final build = body ?? pick<String>(species.bodies);
  final long = random.nextBool();
  final base = pick(const [
    'ink', 'paper', '#29282b', '#767c82', '#b5ada4', '#593b31', '#926149', '#c56e37', '#dba569', //
  ]);
  final ear = pick(species.ears);
  final cat = species == AvatarSpecies.cat;
  return AvatarSpec(
    species: species,
    body: build,
    longFur: long,
    head: pick([
      for (final head in species.heads)
        if (long || !AvatarSpec.longHeads.contains(head)) head,
    ]),
    ears: {
      for (final side in AvatarSide.values)
        side: AvatarEar(
          cat ? pick(species.ears) : ear,
          notch: chance(cat ? .15 : .08),
          tone: cat ? null : base,
        ),
    },
    eyes: {for (final side in AvatarSide.values) side: pick(AvatarSpec.irises)},
    base: base,
    bib: pick(long ? AvatarSpec.bibs : const ['none', 'slim']),
    blaze: pick(AvatarSpec.blazes),
    marks: [
      for (final side in AvatarSide.values)
        for (final shape in AvatarMark.shapes)
          if (chance(.3))
            AvatarMark(shape, side, x: pick(const [-6, 0, 6]), scale: pick(const [90, 100, 110])),
    ],
    tail: species.tailOf(build) ?? pick(species.tails),
    tailTone: base,
    contrastTip: random.nextBool(),
  );
}
