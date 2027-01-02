import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/island/island_band.dart';
import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../../shared/widgets/pill_row.dart';
import '../../../dog_walks/data/walk_home_widget.dart';
import '../../data/pet_demo_store.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_value_labels.dart';
import '../widgets/pet_presence.dart';
import '../../../reminders/presentation/widgets/reminder_page_parts.dart';
import '../pet_create_refused_message.dart';
import 'pet_detail_page.dart';
import 'pet_memories_page.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../widgets/species_figure.dart';
import '../../../notifications/presentation/notice_mark.dart';

class PetsListPage extends StatefulWidget {
  const PetsListPage({super.key});

  @override
  State<PetsListPage> createState() => _PetsListPageState();
}

class _PetsListPageState extends State<PetsListPage> {
  String _selectedSpecies = 'Tutti';
  List<PetProfile> _pets = PetDemoStore.instance.list();

  @override
  void initState() {
    super.initState();
    PetDemoStore.changes.addListener(_onPetsChanged);
    _reload();
  }

  @override
  void dispose() {
    PetDemoStore.changes.removeListener(_onPetsChanged);
    super.dispose();
  }

  void _onPetsChanged() {
    if (!mounted) return;
    setState(() {
      _pets = PetDemoStore.instance.list(species: _selectedSpecies);
    });
  }

  Future<void> _reload() async {
    await PetDemoStore.instance.ensureHydrated();
    if (!mounted) return;
    setState(() {
      _pets = PetDemoStore.instance.list(species: _selectedSpecies);
    });
    unawaited(syncPetsToHomeWidget(PetDemoStore.instance.list()));
  }

  @override
  Widget build(BuildContext context) {
    final all = PetDemoStore.instance.list();
    return IslandPage(
      header: PageHeader(
        title: context.l10n.petsListTitle,
        root: true,
        showBack: false,
        actions: [
          // Ricordi is NOT up here on purpose: it sits quietly at the bottom of
          // the list (docs/product/17_ricordi_animali.md §2).
          OutlineIconButton(
            tooltip: context.l10n.petsListEmptyOnlyMemoriesAction,
            onPressed: () => _openCreate(context),
            icon: Icons.add_rounded,
          ),
        ],
        // The first animal's band starts under the header, when no filter is between.
        waveColor: _pets.isEmpty || _showsFilter(all)
            ? null
            : IslandBand.groundOf(AppBandColors.animals.first),
      ),
      padding: EdgeInsets.zero,
      child: _PetsListContent(
        pets: _pets,
        showsFilter: _showsFilter(all),
        selectedSpecies: _selectedSpecies,
        onSpeciesChanged: (species) {
          setState(() {
            _selectedSpecies = species;
            _pets = PetDemoStore.instance.list(species: _selectedSpecies);
          });
        },
        onOpenPet: (pet) => _openDetail(context, pet),
        memorialCount: PetDemoStore.instance.memorialPets().length,
        onOpenMemories: () => _openMemories(context),
        onCreate: () => _openCreate(context),
      ),
    );
  }

  /// Nothing to filter with animals of one species only.
  bool _showsFilter(List<PetProfile> all) =>
      _selectedSpecies != 'Tutti' || all.map((pet) => pet.species).toSet().length > 1;

  Future<void> _openCreate(BuildContext context) async {
    await openPetCreateChecked(context);
    if (!mounted) return;
    _reload();
  }

  Future<void> _openDetail(BuildContext context, PetProfile pet) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PetDetailPage(pet: pet)),
    );
    if (!mounted) return;
    _reload();
  }

  Future<void> _openMemories(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PetMemoriesPage()),
    );
    if (!mounted) return;
    setState(() {});
  }
}

class _PetsListContent extends StatelessWidget {
  const _PetsListContent({
    required this.pets,
    required this.showsFilter,
    required this.selectedSpecies,
    required this.onSpeciesChanged,
    required this.onOpenPet,
    required this.memorialCount,
    required this.onOpenMemories,
    required this.onCreate,
  });

  final List<PetProfile> pets;
  final bool showsFilter;
  final String selectedSpecies;
  final ValueChanged<String> onSpeciesChanged;
  final ValueChanged<PetProfile> onOpenPet;

  /// Pets in Ricordi: when there is at least one, a quiet row closes the list.
  final int memorialCount;
  final VoidCallback onOpenMemories;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final memories = memorialCount == 0
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
            child: MemoriesListRow(count: memorialCount, onTap: onOpenMemories),
          );
    Color band(int index) =>
        AppBandColors.animals[index % AppBandColors.animals.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showsFilter)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 0),
            child: PillRow(
              bleeds: true,
              children: [
                ReminderChoicePill(
                  label: localizedSpeciesLabel('Tutti'),
                  selected: selectedSpecies == 'Tutti',
                  onTap: () => onSpeciesChanged('Tutti'),
                ),
                for (final option in PetDemoStore.speciesOptions) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ReminderChoicePill(
                    label: localizedSpeciesLabel(option.label),
                    selected: selectedSpecies == option.label,
                    onTap: () => onSpeciesChanged(option.label),
                  ),
                ],
              ],
            ),
          ),
        if (pets.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.xxxl, AppSpacing.page, AppSpacing.lg),
            child: _empty(context),
          )
        else ...[
          if (showsFilter)
            IslandWave(color: IslandBand.groundOf(band(0)), height: IslandBand.fullWave),
          for (final (index, pet) in pets.indexed)
            IslandBand(
              key: ValueKey('pets-band-${pet.id}'),
              color: band(index),
              on: AppBandColors.on,
              next: index + 1 < pets.length ? band(index + 1) : AppColors.background,
              waveSecond: index.isOdd,
              // Few animals, more room for each.
              minHeight: pets.length <= 3 ? 168 : 128,
              titleSize: 32,
              title: pet.name,
              subtitle: '${pet.speciesDisplayLabel} · ${pet.breedLabel}',
              onTap: () => onOpenPet(pet),
              trailing: NoticeMarked(
                count: (notices) => notices.ofPet(pet.id),
                offset: Offset(pets.length <= 3 ? -10 : -4, pets.length <= 3 ? 6 : 2),
                child: PetPresence(
                  pet: pet,
                  size: pets.length <= 3 ? 108 : 76,
                  moving: pets.length <= 3,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.lg, AppSpacing.page, 0),
            child: ContentWidth(
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.commonAdd),
              ),
            ),
          ),
        ],
        if (memories != null) memories,
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    if (selectedSpecies != 'Tutti') {
      return EmptyState.figure(
        figure: SpeciesFigure(species: selectedSpecies, size: EmptyState.figureSize),
        title: l10n.petsListFilterEmpty,
        padding: EmptyState.insidePage,
        action: FilledButton(
          onPressed: onCreate,
          child: Text(l10n.petsListEmptyOnlyMemoriesAction),
        ),
      );
    }
    if (memorialCount > 0) {
      // No active pet left, only memories: no mascot and no push, a new profile
      // is offered softly, for whenever the owner wants it.
      return EmptyState.icon(
        icon: Icons.auto_awesome_outlined,
        title: l10n.petsListEmptyOnlyMemoriesTitle,
        text: l10n.petsListEmptyOnlyMemoriesSubtitle,
        padding: EmptyState.insidePage,
        action: TextButton(
          onPressed: onCreate,
          child: Text(l10n.petsListEmptyOnlyMemoriesAction),
        ),
      );
    }
    return EmptyState(
      title: l10n.petsListEmptyTitle,
      text: l10n.petsListEmptySubtitle,
      padding: EmptyState.insidePage,
      action: FilledButton(onPressed: onCreate, child: Text(l10n.petsListEmptyAction)),
    );
  }
}

/// The entry to Ricordi at the very bottom of Animali: muted colours, the count in
/// plain grey (doc 17 §2); a small dot only while a memory of today is unopened.
class MemoriesListRow extends StatelessWidget {
  const MemoriesListRow({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('memories-row'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.large),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
          child: Row(
            children: [
              NoticeMarked(
                count: (notices) => [
                  for (final pet in PetDemoStore.instance.memorialPets()) notices.ofPet(pet.id),
                ].fold(0, (sum, count) => sum + count),
                dot: true,
                child: Icon(Icons.auto_awesome_outlined, size: 20, color: AppColors.mutedText),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  context.l10n.petsMemoriesTitle,
                  style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
                ),
              ),
              Text(
                '$count',
                style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
