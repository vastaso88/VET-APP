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
}

/// When a row is done.
enum TripPart { early, leaving, back }

/// One of our rows in the checklist.
@immutable
class TripRow {
  const TripRow({required this.point, required this.part, required this.onTheWayBack});

  final TravelPoint point;
  final TripPart part;
  final bool onTheWayBack;

  /// Written on the phone: the names must not change.
  String get key => '${onTheWayBack ? 'back' : 'there'}:${point.name}';
}

/// The points to do well before leaving: they take time, or decide whether one goes.
const _early = {
  TravelPoint.nationalRules,
  TravelPoint.chip,
  TravelPoint.rabies,
  TravelPoint.antibodyNeeded,
  TravelPoint.antibodyListed,
  TravelPoint.antibodyUnclear,
  TravelPoint.puppies,
  TravelPoint.manyAnimals,
  TravelPoint.countryDecides,
  TravelPoint.gbRoute,
  TravelPoint.gbBannedDogs,
  TravelPoint.otherSpecies,
  TravelPoint.protectedSpecies,
  TravelPoint.formAntibody,
  TravelPoint.formPermit,
  TravelPoint.formQuarantine,
  TravelPoint.formOtherVaccines,
  TravelPoint.formOtherTests,
  TravelPoint.formBreeds,
};

/// Nothing to do about these: they are said, not ticked.
const travelNotesOnly = {TravelPoint.gbScope};

/// The rows of a trip in the order they are done. Without a [briefing] (the rules have
/// not been rechecked for too long) only the ones that are no rule are left.
List<TripRow> tripRows(TravelBriefing? briefing) {
  final there = briefing?.there ?? const <TravelPoint>[];
  final back = briefing?.back ?? const <TravelPoint>[];
  // Done before leaving, even though it is for the way back.
  const backButEarly = {TravelPoint.returnAntibodyNeeded, TravelPoint.returnCountryDecides};
  // The vaccination must be there before leaving the Union: too late on the way home.
  const backBeforeLeaving = {TravelPoint.returnPassport};
  TripRow row(TravelPoint point, TripPart part, {bool back = false}) =>
      TripRow(point: point, part: part, onTheWayBack: back);
  return [
    row(TravelPoint.vetVisit, TripPart.early),
    for (final point in there)
      if (_early.contains(point)) row(point, TripPart.early),
    for (final point in back)
      if (backButEarly.contains(point)) row(point, TripPart.early, back: true),
    row(TravelPoint.transport, TripPart.early),
    for (final point in there)
      if (!_early.contains(point) && !travelNotesOnly.contains(point))
        row(point, TripPart.leaving),
    for (final point in back)
      if (backBeforeLeaving.contains(point)) row(point, TripPart.leaving, back: true),
    row(TravelPoint.lastCheck, TripPart.leaving),
    for (final point in back)
      if (!backButEarly.contains(point) && !backBeforeLeaving.contains(point))
        row(point, TripPart.back, back: true),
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
    return TripToday._(trip, travellers, briefing, tripRows(tooOld ? null : briefing),
        rulesTooOld: tooOld);
  }

  final TravelTrip trip;
  final List<TripTraveller> travellers;

  /// Its official pages are good even when the rules are too old to be shown.
  final TravelBriefing briefing;
  final List<TripRow> rows;
  final bool rulesTooOld;

  int get total => rows.length + trip.ownRows.length;

  int get done =>
      rows.where((row) => trip.done.contains(row.key)).length +
      trip.ownRows.where((row) => row.done).length;

  /// Rows that were not there at the last opening.
  Set<String> get newKeys => trip.seen.isEmpty || rulesTooOld
      ? const {}
      : {for (final row in rows) if (!trip.seen.contains(row.key)) row.key};
}
