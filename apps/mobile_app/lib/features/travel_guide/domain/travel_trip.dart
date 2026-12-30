import 'package:flutter/foundation.dart';

import '../../pets/domain/pet_format.dart';
import '../../pets/domain/pet_models.dart';
import 'travel_briefing.dart';
import 'travel_card.dart';
import 'travel_guide_data.dart';
import 'travel_pet_species.dart';

/// Who goes along: a pet of the owner, or only a species when there are no pets yet. The
/// name and the species are kept too: the trip outlives a pet that is deleted.
@immutable
class TripTraveller {
  const TripTraveller({this.petId, this.name, this.species, this.birthDateLabel});

  factory TripTraveller.ofPet(PetProfile pet) => TripTraveller(
        petId: pet.id,
        name: pet.name,
        species: travelSpeciesOfPet(pet),
        birthDateLabel: pet.birthDateLabel,
      );

  final String? petId;
  final String? name;

  /// Null is any animal that is not a dog, a cat or a ferret.
  final TravelSpecies? species;

  /// As written on the pet: without it, a grown-up pet that is deleted would turn into a
  /// puppy in the trips already saved.
  final String? birthDateLabel;

  /// What tells this traveller from the others in a list: the pet, or only the species
  /// when there are no pets yet.
  String get slot => petId ?? 'species-${species?.wire ?? 'other'}';

  /// As the pet is now, when it is still there.
  TripTraveller refreshed(Iterable<PetProfile> pets) {
    final pet = pets.where((pet) => pet.id == petId).firstOrNull;
    return pet == null ? this : TripTraveller.ofPet(pet);
  }

  /// Not known to be grown up: a pet without a birth date counts, one of a species
  /// without rules does not.
  bool maybeTooYoung(DateTime today) {
    if (species == null) return false;
    final born = parsePetBirthDateLabel(birthDateLabel);
    return born == null || today.difference(born).inDays < 365;
  }

  @override
  bool operator ==(Object other) =>
      other is TripTraveller &&
      other.petId == petId &&
      other.species == species &&
      (petId != null || other.name == name);

  @override
  int get hashCode => Object.hash(petId, species);
}

/// The points for these travellers, the same on the page and in the saved trip.
TravelBriefing briefingFor({
  required TravelGuideData data,
  required String fromCode,
  required String toCode,
  required List<TripTraveller> travellers,
  required DateTime today,
}) =>
    travelBriefing(
      data: data,
      fromCode: fromCode,
      toCode: toCode,
      species: {for (final one in travellers) one.species},
      // Without pets only the species are chosen, not how many. The limit is about dogs,
      // cats and ferrets.
      animals: travellers.any((one) => one.petId == null)
          ? null
          : travellers.where((one) => one.species != null).length,
      maybeTooYoung: travellers.any((one) => one.maybeTooYoung(today)),
    );

/// A row the person wrote.
@immutable
class TripOwnRow {
  const TripOwnRow({required this.id, required this.text, this.done = false});

  final String id;
  final String text;
  final bool done;

  TripOwnRow copyWith({String? text, bool? done}) =>
      TripOwnRow(id: id, text: text ?? this.text, done: done ?? this.done);
}

/// A saved trip. Of our rows it keeps only which ones are ticked, never their words:
/// these are worked out again every time it opens, so a corrected rule reaches the trips
/// already saved and one too old to be shown is not shown here either.
@immutable
class TravelTrip {
  const TravelTrip({
    required this.id,
    required this.fromCode,
    required this.toCode,
    required this.travellers,
    this.name = '',
    this.done = const {},
    this.seen = const {},
    this.ownRows = const [],
  });

  final String id;
  final String fromCode;
  final String toCode;
  final List<TripTraveller> travellers;

  /// Written by the person ("Natale dai nonni"); empty for none.
  final String name;

  /// The keys of our rows already ticked ([TripRow.key]).
  final Set<String> done;

  /// The keys of our rows at the last opening: another one is a new row.
  final Set<String> seen;
  final List<TripOwnRow> ownRows;

  static const maxNameLength = 60;
  static const maxRowLength = 160;
  static const maxOwnRows = 60;

  TravelTrip copyWith({
    List<TripTraveller>? travellers,
    String? name,
    Set<String>? done,
    Set<String>? seen,
    List<TripOwnRow>? ownRows,
  }) =>
      TravelTrip(
        id: id,
        fromCode: fromCode,
        toCode: toCode,
        travellers: travellers ?? this.travellers,
        name: name ?? this.name,
        done: done ?? this.done,
        seen: seen ?? this.seen,
        ownRows: ownRows ?? this.ownRows,
      );

  bool sameTripAs(String from, String to, List<TripTraveller> who) =>
      fromCode == from && toCode == to && setEquals(travellers.toSet(), who.toSet());

  /// Whether [row] is ticked. A list saved before the rows were split by animal has one
  /// tick for everybody ([TripRow.baseKey]): it counts for each of them until one is
  /// changed.
  bool isDone(TripRow row) =>
      done.contains(row.key) || (row.traveller != null && done.contains(row.baseKey));

  /// Whether [row] was in the list at the last opening.
  bool wasSeen(TripRow row) =>
      seen.contains(row.key) || (row.traveller != null && seen.contains(row.baseKey));

  /// The ticks after [row] is ticked or not. Ticks of the older kind are first spelled out
  /// for each animal, so that changing one does not change the others.
  Set<String> doneAfterTick(Iterable<TripRow> rows, TripRow row, {required bool on}) {
    final next = {...done};
    for (final one in rows) {
      if (one.traveller != null && next.contains(one.baseKey)) {
        for (final other in rows) {
          if (other.baseKey == one.baseKey && other.traveller != null) next.add(other.key);
        }
        next.remove(one.baseKey);
      }
    }
    return on ? (next..add(row.key)) : (next..remove(row.key));
  }

  /// The ticks once the travellers change to [now], with [before] and [after] the rows
  /// of the list with the old and with the new travellers: what was done for an animal
  /// that stays is still done, what was done for the others is not done for who joins.
  /// Ticks of rows that no longer exist stay as they are.
  Set<String> doneWhenTravellersChange(
    Iterable<TripRow> before,
    Iterable<TripRow> after,
    List<TripTraveller> now,
  ) {
    final stays =
        {for (final one in travellers) one.slot}.intersection({for (final one in now) one.slot});
    final known = {
      for (final row in before) ...{row.key, row.baseKey}
    };
    final next = {
      for (final key in done)
        if (!known.contains(key)) key
    };
    // A single animal that was not there before has none of the ticks that are about it.
    final newcomer = now.length == 1 && !stays.contains(now.single.slot);
    for (final row in after) {
      if (newcomer && row.traveller == null && !tripRowIsForAll(row.point)) continue;
      final slot = row.traveller?.slot;
      final was = before.where((old) {
        if (old.baseKey != row.baseKey) return false;
        if (slot != null) {
          // Of an animal that was there: its own row, or the one row of the old list.
          return stays.contains(slot) && (old.traveller == null || old.traveller!.slot == slot);
        }
        return old.traveller == null || stays.contains(old.traveller!.slot);
      });
      if (was.any(isDone)) next.add(row.key);
    }
    return next;
  }
}

/// When a row is done, from the first thing to ask to the way back.
enum TripPart { first, prepare, leaving, back }

/// One of our rows in the checklist: for everybody, or for one animal when several go.
@immutable
class TripRow {
  const TripRow({
    required this.point,
    required this.part,
    required this.onTheWayBack,
    this.traveller,
  });

  final TravelPoint point;
  final TripPart part;
  final bool onTheWayBack;

  /// Null for a row that is for all, and for every row when one animal goes.
  final TripTraveller? traveller;

  /// What a list before the split by animal wrote: the names must not change.
  String get baseKey => '${onTheWayBack ? 'back' : 'there'}:${point.name}';

  /// Written on the phone: the names must not change.
  String get key => traveller == null ? baseKey : '$baseKey@${traveller!.slot}';
}

/// The part of the list a point belongs to: what to ask and decide first, what is done
/// with the vet over the months, what is done in the last days, what is for the way back.
TripPart tripPartOf(TravelPoint point, {required bool onTheWayBack}) {
  switch (point) {
    case TravelPoint.vetVisit ||
          TravelPoint.transport ||
          TravelPoint.nationalRules ||
          TravelPoint.countryDecides ||
          TravelPoint.returnCountryDecides ||
          TravelPoint.puppies ||
          TravelPoint.manyAnimals ||
          TravelPoint.gbRoute ||
          TravelPoint.gbBannedDogs ||
          TravelPoint.otherSpecies ||
          TravelPoint.protectedSpecies ||
          TravelPoint.formAntibody ||
          TravelPoint.formPermit ||
          TravelPoint.formQuarantine ||
          TravelPoint.formBreeds ||
          // Asked at once, since the country decides how early they are done.
          TravelPoint.formCertificate ||
          TravelPoint.formParasites ||
          TravelPoint.formOtherVaccines ||
          TravelPoint.formOtherTests:
      return TripPart.first;
    case TravelPoint.chip ||
          TravelPoint.rabies ||
          TravelPoint.passport ||
          TravelPoint.returnPassport ||
          TravelPoint.antibodyNeeded ||
          TravelPoint.antibodyListed ||
          TravelPoint.antibodyUnclear ||
          TravelPoint.returnAntibodyNeeded:
      return TripPart.prepare;
    default:
      return onTheWayBack ? TripPart.back : TripPart.leaving;
  }
}

/// Nothing to do about these: they are said, not ticked.
const travelNotesOnly = {TravelPoint.gbScope};

/// The same for every animal: one row, not one per animal.
const _forAll = {
  TravelPoint.vetVisit,
  TravelPoint.transport,
  TravelPoint.lastCheck,
  TravelPoint.nationalRules,
  TravelPoint.countryDecides,
  TravelPoint.returnCountryDecides,
  TravelPoint.manyAnimals,
  TravelPoint.entryPoint,
  TravelPoint.gbRoute,
};

/// Whether the point is one row for all the animals, not one for each.
bool tripRowIsForAll(TravelPoint point) => _forAll.contains(point);

/// The rows of a trip in the order they are done. Without a [briefing] (the rules have
/// not been rechecked for too long) only the ones that are no rule are left. When more
/// than one animal goes, what is about one animal has a row for each of them, after the
/// rows for all.
List<TripRow> tripRows(
  TravelBriefing? briefing, {
  List<TripTraveller> travellers = const [],
  DateTime? today,
}) {
  final there = briefing?.there ?? const <TravelPoint>[];
  final back = briefing?.back ?? const <TravelPoint>[];
  final split = travellers.length > 1 && briefing != null;
  TripRow row(TravelPoint point, bool onTheWayBack, [TripTraveller? one]) => TripRow(
        point: point,
        part: tripPartOf(point, onTheWayBack: onTheWayBack),
        onTheWayBack: onTheWayBack,
        traveller: one,
      );
  // The vet visit comes first, the last check closes what is done before leaving.
  final points = [
    (TravelPoint.vetVisit, false),
    for (final point in there)
      if (!travelNotesOnly.contains(point)) (point, false),
    (TravelPoint.transport, false),
    (TravelPoint.lastCheck, false),
    for (final point in back) (point, true),
  ];
  List<TripRow> sorted(List<TripRow> rows) => [
        for (final part in TripPart.values) ...rows.where((r) => r.part == part),
      ];

  if (!split) {
    return sorted([for (final (point, back) in points) row(point, back)]);
  }
  return [
    ...sorted([
      for (final (point, back) in points)
        if (_forAll.contains(point)) row(point, back),
    ]),
    for (final one in travellers)
      ...sorted([
        for (final (point, back) in points)
          if (!_forAll.contains(point) &&
              briefing.isAbout(point, one.species) &&
              (point != TravelPoint.puppies || one.maybeTooYoung(today ?? DateTime.now())))
            row(point, back, one),
      ]),
  ];
}

/// A saved trip as it is today: its points, its rows, how many are done.
class TripToday {
  TripToday._(this.trip, this.travellers, this.briefing, this.rows, {required this.rulesTooOld});

  factory TripToday.of(
    TravelTrip trip, {
    required TravelGuideData data,
    required Iterable<PetProfile> pets,
    required DateTime today,
  }) {
    final travellers = [for (final one in trip.travellers) one.refreshed(pets)];
    final briefing = briefingFor(
      data: data,
      fromCode: trip.fromCode,
      toCode: trip.toCode,
      travellers: travellers,
      today: today,
    );
    final tooOld = data.rulesTooOld(today);
    return TripToday._(trip, travellers, briefing,
        tripRows(tooOld ? null : briefing, travellers: travellers, today: today),
        rulesTooOld: tooOld);
  }

  final TravelTrip trip;
  final List<TripTraveller> travellers;

  /// Its official pages are good even when the rules are too old to be shown.
  final TravelBriefing briefing;
  final List<TripRow> rows;
  final bool rulesTooOld;

  int get total => rows.length + trip.ownRows.length;

  int get done => rows.where(trip.isDone).length + trip.ownRows.where((row) => row.done).length;

  /// Rows that were not there at the last opening.
  Set<String> get newKeys => trip.seen.isEmpty || rulesTooOld
      ? const {}
      : {
          for (final row in rows)
            if (!trip.wasSeen(row)) row.key
        };
}
