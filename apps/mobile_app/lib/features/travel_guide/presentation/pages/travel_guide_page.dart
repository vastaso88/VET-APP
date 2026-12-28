import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../age/data/age_store.dart';
import '../../../location/data/home_country.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../data/travel_cards_repository.dart';
import '../../domain/travel_briefing.dart';
import '../../domain/travel_card.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';
import '../../domain/travel_pet_species.dart';
import '../../domain/travel_resolver.dart';
import '../widgets/travel_briefing_view.dart';
import '../widgets/travel_country_sheet.dart';
import '../widgets/travel_result_view.dart';

/// «Stai partendo?»: the rules for travelling with a pet (docs/product/18).
///
/// Three choices (who comes along, where from, where to) and, under them, the main
/// points and the official pages, with the approved cards when there are any. All of
/// it is picked here, on the phone: nothing about the trip is sent to the server,
/// nothing is saved.
class TravelGuidePage extends StatefulWidget {
  const TravelGuidePage({super.key, this.repository, this.data, this.today});

  final TravelCardsRepository? repository;

  /// Tests pass their own; the app reads the file it carries.
  final TravelGuideData? data;

  /// The day the rules are read, for the tests.
  final DateTime? today;

  @override
  State<TravelGuidePage> createState() => _TravelGuidePageState();
}

/// One traveller: a pet of the owner, or a species when there are no pets yet.
typedef _Traveller = ({String label, TravelSpecies? species});

class _TravelGuidePageState extends State<TravelGuidePage> {
  late final TravelCardsRepository _repository = widget.repository ?? BackendTravelCardsRepository();

  late TravelGuideData? _data = widget.data;
  TravelCountry? _from;
  TravelCountry? _to;
  bool _fromIsResidence = false;
  final Set<String> _petIds = {};
  final _toField = GlobalKey();

  /// Null is any animal that is not a dog, a cat or a ferret.
  final Set<TravelSpecies?> _species = {};
  List<PetProfile> _pets = const [];
  List<TravelCard> _cards = const [];

  @override
  void initState() {
    super.initState();
    _showPets();
    unawaited(_loadPets());
    unawaited(_loadResidence());
    unawaited(_loadCards());
    if (_data == null) unawaited(_loadData());
  }

  Future<void> _loadData() async {
    final data = await TravelGuideData.load();
    if (mounted) setState(() => _data = data);
  }

  Future<void> _loadPets() async {
    try {
      await PetDemoStore.instance.ensureHydrated();
    } catch (_) {}
    if (!mounted) return;
    setState(_showPets);
  }

  /// The pets already on the phone at once, the others when they arrive.
  void _showPets() {
    final pets = PetDemoStore.instance.list();
    if (_pets.isEmpty && pets.isNotEmpty) {
      // The kinds of animal are no longer on the page: none can stay chosen.
      _species.clear();
      if (pets.length == 1) _petIds.add(pets.single.id);
    }
    _pets = pets;
  }

  /// The country of the usual residence (Settings → Località), read on the phone.
  Future<void> _loadResidence() async {
    final code = await homeCountry();
    final country = code == null ? null : travelCountryByCode(code);
    if (!mounted || country == null || _from != null) return;
    setState(() {
      _from = country;
      _fromIsResidence = true;
    });
  }

  /// The longer cards, once approved. Without them, or without a network, the page
  /// stands on its own.
  Future<void> _loadCards() async {
    try {
      final cards = await _repository.fetchAll();
      if (mounted) setState(() => _cards = cards);
    } on TravelCardsUnavailable {
      // The main points and the official pages are already in the app.
    }
  }

  String _speciesLabel(TravelSpecies? species) {
    final l10n = context.l10n;
    return switch (species) {
      TravelSpecies.dog => l10n.aroundWorldSpeciesDog,
      TravelSpecies.cat => l10n.aroundWorldSpeciesCat,
      TravelSpecies.ferret => l10n.aroundWorldSpeciesFerret,
      null => l10n.aroundWorldSpeciesOther,
    };
  }

  List<_Traveller> get _travellers => [
        for (final pet in _pets)
          if (_petIds.contains(pet.id)) (label: pet.name, species: travelSpeciesOfPet(pet)),
        for (final species in _species) (label: _speciesLabel(species), species: species),
      ];

  Future<void> _pickCountry({required bool origin}) async {
    final picked = await showTravelCountrySheet(
      context,
      title: origin ? context.l10n.aroundWorldFromLabel : context.l10n.aroundWorldToLabel,
      selected: origin ? _from : _to,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (origin) {
        _from = picked;
        _fromIsResidence = false;
      } else {
        _to = picked;
      }
    });
    if (_from == null || _to == null || _travellers.isEmpty) return;
    // On a small phone the answer opens below the screen: up to where one is going.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _toField.currentContext;
      if (field == null || !field.mounted) return;
      unawaited(Scrollable.ensureVisible(field, duration: const Duration(milliseconds: 300)));
    });
  }

  Future<void> _reportError(TravelCard card) async {
    final l10n = context.l10n;
    final email = AgeStore.instance.status.supportContactEmail;
    if (email == null || email.isEmpty) return;
    final uri = Uri.parse(
      'mailto:$email?subject=${Uri.encodeComponent(l10n.aroundWorldMailSubject(card.code))}',
    );
    try {
      await launchUrl(uri);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: l10n.aroundWorldTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            FieldLabel(l10n.aroundWorldWhoLabel),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final pet in _pets)
                  FilterChip(
                    avatar: PetRingAvatar(pet: pet, size: 24),
                    showCheckmark: false,
                    // Without a circle to fill the names looked like labels, not a choice
                    // (the owner, 28 December 2026).
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(pet.name)),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          _petIds.contains(pet.id)
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 20,
                          // The colour of the name, on the dark fill too.
                          color: _petIds.contains(pet.id) ? AppColors.onPrimary : AppColors.primary,
                        ),
                      ],
                    ),
                    selected: _petIds.contains(pet.id),
                    onSelected: (on) =>
                        setState(() => on ? _petIds.add(pet.id) : _petIds.remove(pet.id)),
                  ),
                if (_pets.isEmpty)
                  for (final species in <TravelSpecies?>[...TravelSpecies.values, null])
                    FilterChip(
                      label: Text(_speciesLabel(species)),
                      selected: _species.contains(species),
                      onSelected: (on) => setState(
                          () => on ? _species.add(species) : _species.remove(species)),
                    ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _countryField(l10n.aroundWorldFromLabel, _from, origin: true),
            if (_fromIsResidence)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(l10n.aroundWorldFromResidence, style: AppTextStyles.caption),
              ),
            const SizedBox(height: AppSpacing.md),
            KeyedSubtree(
              key: _toField,
              child: _countryField(l10n.aroundWorldToLabel, _to, origin: false),
            ),
            const SizedBox(height: AppSpacing.xl),
            ..._answer(context),
            const SizedBox(height: AppSpacing.xl),
            // Always there, with or without an answer (docs/compliance/17 A.11, level 1).
            TravelNotice(text: l10n.aroundWorldNotice),
            const SizedBox(height: AppSpacing.md),
            for (final text in [
              l10n.aroundWorldNotATrip,
              l10n.aroundWorldTransport,
              l10n.aroundWorldLocalCustoms,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(text, style: AppTextStyles.caption),
              ),
            _InfoTile(title: l10n.aroundWorldInfoTitle, body: l10n.aroundWorldInfoBody),
          ],
        ),
      ),
    );
  }

  List<Widget> _answer(BuildContext context) {
    final l10n = context.l10n;
    final from = _from;
    final to = _to;
    final data = _data;
    final travellers = _travellers;
    if (from == null || to == null || travellers.isEmpty) {
      final missing = [
        if (travellers.isEmpty) l10n.aroundWorldMissingWho,
        if (from == null) l10n.aroundWorldMissingFrom,
        if (to == null) l10n.aroundWorldMissingTo,
      ].join(', ');
      return [
        Semantics(
          liveRegion: true,
          child: Text(l10n.aroundWorldPickHint(missing), style: AppTextStyles.bodySmall),
        ),
      ];
    }
    if (from.code == to.code) {
      return [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.aroundWorldSameCountry,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.dangerStrong),
          ),
        ),
      ];
    }
    if (data == null) return const [Center(child: CircularProgressIndicator())];
    final language = Localizations.localeOf(context).languageCode;
    final canReport = (AgeStore.instance.status.supportContactEmail ?? '').isNotEmpty;
    final cards = [
      for (final traveller in travellers)
        if (resolveTravel(
          cards: _cards,
          fromCode: from.code,
          toCode: to.code,
          species: traveller.species,
        )
            case final answer?)
          TravelResultSection(
            title: l10n.aroundWorldResultHeader(
                traveller.label, from.nameIn(language), to.nameIn(language)),
            answer: answer,
          ),
    ];
    return [
      TravelBriefingView(
        data: data,
        covered: [for (final t in travellers) if (t.species != null) t.label],
        others: [for (final t in travellers) if (t.species == null) t.label],
        briefing: travelBriefing(
          data: data,
          fromCode: from.code,
          toCode: to.code,
          species: {for (final traveller in travellers) traveller.species},
        ),
        from: from,
        to: to,
        today: widget.today ?? DateTime.now(),
      ),
      if (cards.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        TravelResultView(sections: cards, onReportError: canReport ? _reportError : null),
      ],
    ];
  }

  Widget _countryField(String label, TravelCountry? country, {required bool origin}) {
    return AppField(
      label: label,
      child: PickerField(
        text: country == null
            ? context.l10n.aroundWorldToHint
            : '${country.flag}  ${country.nameIn(Localizations.localeOf(context).languageCode)}',
        placeholder: country == null,
        onTap: () => _pickCountry(origin: origin),
        trailing: Icon(Icons.search, color: AppColors.mutedText),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        title: Text(title, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700)),
        children: [Text(body, style: AppTextStyles.bodySmall)],
      ),
    );
  }
}
