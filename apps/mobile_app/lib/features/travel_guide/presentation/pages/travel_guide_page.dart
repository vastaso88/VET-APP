import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../age/data/age_store.dart';
import '../../../location/data/home_country.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../data/travel_cards_repository.dart';
import '../../data/travel_trips_store.dart';
import '../../domain/travel_card.dart';
import '../../domain/travel_countries.dart';
import '../../domain/travel_guide_data.dart';
import '../../domain/travel_resolver.dart';
import '../../domain/travel_trip.dart';
import '../widgets/travel_briefing_view.dart';
import '../widgets/travel_country_sheet.dart';
import '../widgets/travel_result_view.dart';
import '../widgets/travel_trips_list.dart';
import 'travel_trip_page.dart';

/// «Stai partendo?»: the rules for travelling with a pet (docs/product/18).
///
/// Three choices (who comes along, where from, where to) and, under them, the main
/// points and the official pages, with the approved cards when there are any. A trip can
/// be kept, with its checklist ([TravelTripPage]). All of it stays on the phone: nothing
/// about a trip is sent to the server.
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

class _TravelGuidePageState extends State<TravelGuidePage> {
  late final TravelCardsRepository _repository =
      widget.repository ?? BackendTravelCardsRepository();

  late TravelGuideData? _data = widget.data;
  TravelCountry? _from;
  TravelCountry? _to;
  final Set<String> _petIds = {};
  final _toField = GlobalKey();
  final _scroll = ScrollController();
  bool _saving = false;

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
    unawaited(TravelTripsStore.instance.ensureLoaded());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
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
    // The residence is only where the trip starts from, unless the person changes it.
    setState(() => _from = country);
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

  List<TripTraveller> get _travellers => [
        for (final pet in _pets)
          if (_petIds.contains(pet.id)) TripTraveller.ofPet(pet),
        for (final species in _species) TripTraveller(species: species),
      ];

  DateTime get _today => widget.today ?? DateTime.now();

  Future<void> _openTrip(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TravelTripPage(tripId: id, data: _data, today: widget.today),
      ),
    );
    // The trip may have been deleted: the button offers to keep it again.
    if (mounted) setState(() {});
  }

  Future<void> _saveTrip(TravelCountry from, TravelCountry to) async {
    if (_saving) return;
    _saving = true;
    final trip = await TravelTripsStore.instance
        .add(fromCode: from.code, toCode: to.code, travellers: _travellers);
    _saving = false;
    if (!mounted) return;
    if (trip == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.travelTripsFull)));
      return;
    }
    final opened = _openTrip(trip.id);
    // Behind, the page is ready for another trip, with this one in the list.
    setState(() => _to = null);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await opened;
  }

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

  /// Who goes: the chips wrap while they are few; with more pets they scroll sideways, in
  /// one row, saying how many are chosen.
  Widget _whoChips(AppLocalizations l10n) {
    final chips = <Widget>[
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
          onSelected: (on) => setState(() => on ? _petIds.add(pet.id) : _petIds.remove(pet.id)),
        ),
      if (_pets.isEmpty)
        for (final species in <TravelSpecies?>[...TravelSpecies.values, null])
          FilterChip(
            label: Text(travelSpeciesName(l10n, species)),
            selected: _species.contains(species),
            onSelected: (on) =>
                setState(() => on ? _species.add(species) : _species.remove(species)),
          ),
    ];
    if (_pets.length <= 3) {
      return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: chips);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          key: const ValueKey('travel-who-scroll'),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final chip in chips)
                Padding(padding: const EdgeInsets.only(right: AppSpacing.sm), child: chip),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          liveRegion: true,
          child: Text(l10n.aroundWorldWhoCount(_petIds.length, _pets.length),
              style: AppTextStyles.bodySmall),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(title: l10n.aroundWorldTitle),
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          children: [
            TravelTripsList(data: _data, pets: _pets, today: _today, onOpen: _openTrip),
            FieldLabel(l10n.aroundWorldWhoLabel),
            _whoChips(l10n),
            const SizedBox(height: AppSpacing.lg),
            _countryField(l10n.aroundWorldFromLabel, _from, origin: true),
            const SizedBox(height: AppSpacing.md),
            KeyedSubtree(
              key: _toField,
              child: _countryField(l10n.aroundWorldToLabel, _to, origin: false),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Always there, with or without an answer (docs/compliance/17 A.11, level 1).
            TravelShortNotice(rulesCheckedOn: _data?.rulesCheckedOn),
            const SizedBox(height: AppSpacing.lg),
            ..._answer(context),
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
    if (data == null) return const [Center(child: PetLoader())];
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
                travellerName(l10n, traveller), from.nameIn(language), to.nameIn(language)),
            answer: answer,
          ),
    ];
    return [
      TravelBriefingView(
        data: data,
        travellers: travellers,
        nameOf: (one) => travellerName(l10n, one),
        briefing: briefingFor(
          data: data,
          fromCode: from.code,
          toCode: to.code,
          travellers: travellers,
          today: _today,
        ),
        from: from,
        to: to,
        today: _today,
        save: _saveButtons(from, to, travellers),
      ),
      if (cards.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        TravelResultView(sections: cards, onReportError: canReport ? _reportError : null),
      ],
    ];
  }

  Widget _saveButtons(TravelCountry from, TravelCountry to, List<TripTraveller> travellers) {
    final l10n = context.l10n;
    final same = TravelTripsStore.instance.trips
        .where((trip) => trip.sameTripAs(from.code, to.code, travellers))
        .firstOrNull;
    if (same == null) {
      return FilledButton.icon(
        onPressed: () => _saveTrip(from, to),
        icon: const Icon(Icons.checklist_rounded),
        label: Text(l10n.travelTripSave),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => _openTrip(same.id),
          icon: const Icon(Icons.checklist_rounded),
          label: Text(l10n.travelTripOpen),
        ),
        TextButton(
          onPressed: () => _saveTrip(from, to),
          child: Text(l10n.travelTripSaveAnother),
        ),
      ],
    );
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
