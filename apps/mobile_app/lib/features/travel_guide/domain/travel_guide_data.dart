import 'dart:convert';

import 'package:flutter/services.dart';

import 'travel_briefing.dart';
import 'travel_card.dart';

/// What a page of an official site is about, when a country has more than one.
enum TravelPageAbout {
  arriving,
  leaving,
  northernIreland,

  /// Not a page of the country itself: the certificate another one uses to go there.
  entryForm,
}

/// One page of an official site, opened and checked by a person on [checkedOn].
class TravelOfficialPage {
  const TravelOfficialPage({
    required this.name,
    required this.url,
    required this.checkedOn,
    this.about = TravelPageAbout.arriving,
    this.rulesChangedOn,
    this.formYear,
  });

  final String name;
  final Uri url;
  final DateTime checkedOn;
  final TravelPageAbout about;

  /// The country has just changed its rules: the page may not say so yet.
  final DateTime? rulesChangedOn;

  /// The year written on a certificate, when it has one.
  final int? formYear;

  /// Null when nobody has opened the page yet: the app never shows it.
  static TravelOfficialPage? tryParse(Map<String, dynamic> json) {
    final checkedOn = DateTime.tryParse(json['checked_on'] as String? ?? '');
    final url = Uri.tryParse(json['url'] as String? ?? '');
    if (checkedOn == null || url == null || !url.isScheme('https')) return null;
    return TravelOfficialPage(
      name: json['name'] as String,
      url: url,
      checkedOn: checkedOn,
      about: switch (json['about']) {
        'leaving' => TravelPageAbout.leaving,
        'northern_ireland' => TravelPageAbout.northernIreland,
        _ => TravelPageAbout.arriving,
      },
      rulesChangedOn: DateTime.tryParse(json['rules_changed_on'] as String? ?? ''),
    );
  }
}

/// The certificate that Slovenia, the member state that publishes them country by
/// country, uses for a destination that has no rules of ours: which subjects it is about
/// for each species, in our words.
class TravelEntryForm {
  const TravelEntryForm({required this.page, required this.asks});

  static TravelEntryForm fromJson(Map<String, dynamic> json) => TravelEntryForm(
        page: TravelOfficialPage(
          name: json['name'] as String,
          url: Uri.parse(json['url'] as String),
          checkedOn: DateTime.parse(json['read_on'] as String),
          about: TravelPageAbout.entryForm,
          formYear: json['year'] as int?,
        ),
        asks: {
          for (final MapEntry(key: species, :value)
              in (json['asks'] as Map<String, dynamic>).entries)
            if (TravelSpecies.values.where((s) => s.wire == species).firstOrNull
                case final known?)
              known: {
                for (final subject in value as List<dynamic>)
                  if (_subjects[subject] case final point?) point,
              },
        },
      );

  static const _subjects = {
    'chip': TravelPoint.chip,
    'rabies': TravelPoint.rabies,
    'certificate': TravelPoint.formCertificate,
    'antibody': TravelPoint.formAntibody,
    'permit': TravelPoint.formPermit,
    'quarantine': TravelPoint.formQuarantine,
    'parasites': TravelPoint.formParasites,
    'other_vaccines': TravelPoint.formOtherVaccines,
    'other_tests': TravelPoint.formOtherTests,
    'exam': TravelPoint.formExam,
    'breeds': TravelPoint.formBreeds,
  };

  final TravelOfficialPage page;
  final Map<TravelSpecies, Set<TravelPoint>> asks;
}

/// The official pages and the few official lists behind «Stai partendo?». They are
/// inside the app (the same file the admin panel reads): the trip a person thinks of
/// stays on the phone, and the page opens without a network.
class TravelGuideData {
  const TravelGuideData({
    required this.rulesCheckedOn,
    required this.antibodyTestListed,
    required this.antibodyTestUnclear,
    required this.entryPointExempt,
    required this.tapewormFree,
    required this.gbTapewormExempt,
    required this.nationalRules,
    required this.withinEu,
    required this.intoEu,
    required this.pages,
    this.entryForms = const {},
  });

  factory TravelGuideData.fromJson(Map<String, dynamic> json) {
    final rules = json['rules'] as Map<String, dynamic>;
    final eu = json['eu_pages'] as Map<String, dynamic>;
    Set<String> codes(String key) => (rules[key] as List<dynamic>).cast<String>().toSet();
    TravelOfficialPage page(String key) =>
        TravelOfficialPage.tryParse(eu[key] as Map<String, dynamic>)!;
    return TravelGuideData(
      rulesCheckedOn: DateTime.parse(rules['checked_on'] as String),
      antibodyTestListed: codes('antibody_test_listed'),
      antibodyTestUnclear: codes('antibody_test_unclear'),
      entryPointExempt: codes('entry_point_exempt'),
      tapewormFree: codes('tapeworm_free'),
      gbTapewormExempt: codes('gb_tapeworm_exempt'),
      nationalRules: [
        for (final pair in rules['national_rules'] as List<dynamic>)
          (pair as List<dynamic>).cast<String>().toSet(),
      ],
      withinEu: page('within'),
      intoEu: page('into'),
      pages: {
        for (final MapEntry(key: code, :value)
            in (json['countries'] as Map<String, dynamic>).entries)
          code: [
            for (final raw in (value as Map<String, dynamic>)['pages'] as List<dynamic>)
              if (TravelOfficialPage.tryParse(raw as Map<String, dynamic>) case final page?) page,
          ],
      },
      entryForms: {
        for (final MapEntry(key: code, :value)
            in ((json['entry_forms'] as Map<String, dynamic>?) ?? const {}).entries)
          code: [
            for (final form in value as List<dynamic>)
              TravelEntryForm.fromJson(form as Map<String, dynamic>),
          ],
      },
    );
  }

  static const asset = 'assets/travel/countries.json';

  static Future<TravelGuideData> load([AssetBundle? bundle]) async => TravelGuideData.fromJson(
      jsonDecode(await (bundle ?? rootBundle).loadString(asset, cache: false))
          as Map<String, dynamic>);

  /// After this many days the main points are not shown, only the official pages:
  /// the same limit as the travel cards (docs/compliance/17 A.5).
  static const hiddenAfterDays = 180;

  final DateTime rulesCheckedOn;

  /// Countries from which the Union does not normally ask for the antibody test
  /// (Regulation (EU) 2026/636, annexes I and II).
  final Set<String> antibodyTestListed;

  /// In no list and not a plain third country either: we do not say.
  final Set<String> antibodyTestUnclear;

  /// From these one enters the Union anywhere, not only at a travellers' entry point
  /// (Regulations (EU) 2026/131, article 15, and 2026/636, annex I).
  final Set<String> entryPointExempt;

  /// Member states free of the tapeworm (Regulation (EU) 2021/620, annex XIX).
  final Set<String> tapewormFree;
  final Set<String> gbTapewormExempt;

  /// Pairs that keep their own rules (Regulation (EU) 2016/429, art. 251).
  final List<Set<String>> nationalRules;
  final TravelOfficialPage withinEu;
  final TravelOfficialPage intoEu;
  final Map<String, List<TravelOfficialPage>> pages;

  /// By destination: one for all the species, or one each.
  final Map<String, List<TravelEntryForm>> entryForms;

  bool rulesTooOld(DateTime today) => today.difference(rulesCheckedOn).inDays > hiddenAfterDays;
}
