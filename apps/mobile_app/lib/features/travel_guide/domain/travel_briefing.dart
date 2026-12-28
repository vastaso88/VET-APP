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

  // What the certificate that another member state uses for this destination is
  // about. Each one is a thing to ask, never a rule we state (docs/product/18 §14).
  formCertificate,
  formAntibody,
  formPermit,
  formQuarantine,
  formParasites,
  formOtherVaccines,
  formOtherTests,
  formExam,
  formBreeds,

  // Only in the checklist of a saved trip.
  vetVisit,
  transport,
  lastCheck;

  /// Whether it is about an animal of [species].
  bool isAbout(TravelSpecies? species) => switch (this) {
        tapeworm || gbBannedDogs => species == TravelSpecies.dog,
        otherSpecies || protectedSpecies => species == null,
        _ => species != null,
      };
}

class TravelBriefing {
  const TravelBriefing({
    required this.there,
    required this.back,
    required this.links,
    this.formSpecies = const {},
  });

  /// To arrive.
  final List<TravelPoint> there;

  /// To go home.
  final List<TravelPoint> back;

  /// The official pages, the destination's first; the country is null for the Union.
  final List<({String? country, TravelOfficialPage page})> links;

  /// For the points that come from a certificate, the species it names there.
  final Map<TravelPoint, Set<TravelSpecies>> formSpecies;

  /// Whether [point] is about an animal of [species] on this trip.
  bool isAbout(TravelPoint point, TravelSpecies? species) =>
      formSpecies[point]?.contains(species) ?? point.isAbout(species);
}

/// The points for going [fromCode] to [toCode] with animals of [species]; a null
/// species is one without its own rules here (rabbits, birds, reptiles…). [animals] is
/// how many travel, null when it is not known; [maybeTooYoung] is false only when all
/// of them are known to be grown up.
TravelBriefing travelBriefing({
  required TravelGuideData data,
  required String fromCode,
  required String toCode,
  required Set<TravelSpecies?> species,
  int? animals,
  bool maybeTooYoung = true,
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

  // The stricter rules start from a few animals: well below, the line is only noise
  // (it stays behind the «i»).
  final many = animals == null || animals > 3;
  // The certificate a member state uses: only for whoever leaves from the Union.
  final forms = [
    if (fromEu && !toEu && to != 'GB' && !national)
      for (final form in data.entryForms[to] ?? const <TravelEntryForm>[])
        if (species.any(form.asks.containsKey)) form,
  ];
  final asked = <TravelPoint, Set<TravelSpecies>>{};
  for (final form in forms) {
    for (final MapEntry(key: one, value: points) in form.asks.entries) {
      if (!species.contains(one)) continue;
      for (final point in points) {
        (asked[point] ??= {}).add(one);
      }
    }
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
        if (fromEu && maybeTooYoung) TravelPoint.puppies,
        if (many) TravelPoint.manyAnimals,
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
        if (many) TravelPoint.manyAnimals,
      ] else ...[
        TravelPoint.countryDecides,
        for (final point in TravelPoint.values)
          if (asked.containsKey(point)) point,
      ],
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
    formSpecies: asked,
    links: [
      for (final page in pagesOf(to, arriving: true)) (country: to, page: page),
      for (final form in forms) (country: to, page: form.page),
      // The Commission's pages are about dogs, cats and ferrets.
      if (covered && fromEu && toEu) (country: null, page: data.withinEu),
      if (covered && fromEu != toEu) (country: null, page: data.intoEu),
      for (final page in pagesOf(from, arriving: false)) (country: from, page: page),
    ],
  );
}
