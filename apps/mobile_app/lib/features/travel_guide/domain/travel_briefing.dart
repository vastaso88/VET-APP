/// The main points for one trip, chosen on the phone (docs/product/18 §13). Pure: no
/// text and no network here, only which points apply.
library;

import 'travel_card.dart';
import 'travel_countries.dart';
import 'travel_guide_data.dart';

/// One main point. None carries a number of days or weeks: those are for the official
/// page and the vet.
enum TravelPoint {
  nationalRules,
  chip,
  rabies,
  passport,
  certificate,
  entryPoint,
  antibodyNeeded,
  antibodyListed,
  antibodyUnclear,
  tapeworm,
  puppies,
  manyAnimals,
  countryDecides,
  gbScope,
  gbRoute,
  gbDocument,
  gbBannedDogs,
  returnSame,
  returnPassport,
  returnAntibodyNeeded,
  returnCountryDecides,
  otherSpecies,
  protectedSpecies,
}

class TravelBriefing {
  const TravelBriefing({required this.there, required this.back, required this.links});

  /// To arrive.
  final List<TravelPoint> there;

  /// The points of [there] for the animals without rules of their own here.
  static const forOthers = {TravelPoint.otherSpecies, TravelPoint.protectedSpecies};

  /// To go home.
  final List<TravelPoint> back;

  /// The official pages, the destination's first; the country is null for the Union.
  final List<({String? country, TravelOfficialPage page})> links;
}

/// The points for going [fromCode] to [toCode] with animals of [species]; a null
/// species is one without its own rules here (rabbits, birds, reptiles…).
TravelBriefing travelBriefing({
  required TravelGuideData data,
  required String fromCode,
  required String toCode,
  required Set<TravelSpecies?> species,
}) {
  final from = fromCode.toUpperCase();
  final to = toCode.toUpperCase();
  final fromEu = isEuMemberState(from);
  final toEu = isEuMemberState(to);
  final dog = species.contains(TravelSpecies.dog);
  final covered = species.any((s) => s != null);
  final national = data.nationalRules.any((pair) => pair.contains(from) && pair.contains(to));

  TravelPoint antibody(String code, TravelPoint needed) {
    if (data.antibodyTestListed.contains(code)) return TravelPoint.antibodyListed;
    if (data.antibodyTestUnclear.contains(code)) return TravelPoint.antibodyUnclear;
    return needed;
  }

  final comesFromFreeOfTapeworm = data.tapewormFree.contains(from);
  // Asked at the border of the Union, except from the neighbours of annex I.
  bool entryPoint(String code) =>
      !data.entryPointExempt.contains(code) && !data.antibodyTestUnclear.contains(code);

  final there = <TravelPoint>[
    // The country is the United Kingdom, the rules are Great Britain's.
    if (covered && !national && from == 'GB') TravelPoint.gbScope,
    if (covered)
      if (national)
        TravelPoint.nationalRules
      else if (toEu) ...[
        TravelPoint.chip,
        TravelPoint.rabies,
        if (fromEu) TravelPoint.passport else TravelPoint.certificate,
        if (!fromEu) ...[
          antibody(from, TravelPoint.antibodyNeeded),
          if (entryPoint(from)) TravelPoint.entryPoint,
        ],
        if (dog && data.tapewormFree.contains(to) && !comesFromFreeOfTapeworm)
          TravelPoint.tapeworm,
        if (fromEu) TravelPoint.puppies,
        TravelPoint.manyAnimals,
      ] else if (to == 'GB') ...[
        TravelPoint.gbScope,
        TravelPoint.chip,
        TravelPoint.rabies,
        TravelPoint.gbDocument,
        // Not asked of whoever comes from Ireland.
        if (from != 'IE') TravelPoint.gbRoute,
        if (dog && !data.gbTapewormExempt.contains(from)) TravelPoint.tapeworm,
        if (dog) TravelPoint.gbBannedDogs,
        // From outside the Union it can also ask for a test done months before.
        if (!fromEu) TravelPoint.countryDecides,
        TravelPoint.manyAnimals,
      ] else
        TravelPoint.countryDecides,
    if (species.contains(null)) ...[TravelPoint.otherSpecies, TravelPoint.protectedSpecies],
  ];

  final returnAntibody = antibody(to, TravelPoint.returnAntibodyNeeded);
  final back = <TravelPoint>[
    // Between two member states the way back is the way there, but for the tapeworm.
    if (covered && !national)
      if (fromEu && toEu) ...[
        TravelPoint.returnSame,
        if (dog && comesFromFreeOfTapeworm && !data.tapewormFree.contains(to))
          TravelPoint.tapeworm,
      ] else if (fromEu) ...[
        // First what is done months before, and before leaving.
        if (returnAntibody == TravelPoint.returnAntibodyNeeded) returnAntibody,
        TravelPoint.returnPassport,
        if (returnAntibody != TravelPoint.returnAntibodyNeeded) returnAntibody,
        if (entryPoint(to)) TravelPoint.entryPoint,
        if (dog && comesFromFreeOfTapeworm) TravelPoint.tapeworm,
      ] else
        TravelPoint.returnCountryDecides,
  ];

  List<TravelOfficialPage> pagesOf(String code, {required bool arriving}) => [
        for (final page in data.pages[code] ?? const <TravelOfficialPage>[])
          if (!arriving || page.about != TravelPageAbout.leaving) page,
      ];

  return TravelBriefing(
    there: there,
    back: back,
    links: [
      for (final page in pagesOf(to, arriving: true)) (country: to, page: page),
      // The Commission's pages are about dogs, cats and ferrets.
      if (covered && fromEu && toEu) (country: null, page: data.withinEu),
      if (covered && fromEu != toEu) (country: null, page: data.intoEu),
      for (final page in pagesOf(from, arriving: false)) (country: from, page: page),
    ],
  );
}
