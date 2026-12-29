import 'dart:async';

import 'package:flutter/material.dart';

import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../../shared/auth/current_owner.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/date_formats.dart';
import '../../../chat/data/chat_demo_store.dart';
import '../../../chat/domain/chat_models.dart';
import '../../../chat/presentation/pages/chat_conversation_detail_page.dart';
import '../../../chat/presentation/start_chat.dart';
import '../../../dog_walks/data/active_walk_controller.dart';
import '../../../dog_walks/data/dog_walks_repository.dart';
import '../../../dog_walks/data/walk_history_controller.dart';
import '../../../dog_walks/domain/walk_eligibility.dart';
import '../../../dog_walks/domain/walk_photo_pins.dart';
import '../../../dog_walks/domain/walk_retention.dart';
import '../../../dog_walks/domain/walk_session.dart';
import '../../../dog_walks/presentation/pages/active_walk_page.dart';
import '../../../dog_walks/presentation/pages/walk_detail_page.dart';
import '../../../dog_walks/presentation/walk_labels.dart';
import '../../../location/domain/coordinates.dart';
import '../../../dog_walks/presentation/widgets/badge_gallery_dialog.dart';
import '../../../dog_walks/presentation/widgets/walk_mini_map.dart';
import '../../../medical_records/data/medical_records_repository.dart';
import '../../../medical_records/presentation/pet_medical_records_tab.dart';
import '../../../monitoring/domain/weight_measurement.dart';
import '../../../monitoring/domain/weekly_activity.dart';
import '../../../monitoring/data/weight_measurements_repository.dart';
import '../../../monitoring/domain/weight_units.dart';
import '../../domain/pet_details.dart';
import '../../../monitoring/presentation/pages/monitoring_tab.dart';
import '../../../reminders/data/reminders_repository.dart';
import '../../../reminders/domain/reminder_calendar.dart';
import '../../../reminders/domain/reminder_completion.dart';
import '../../../reminders/domain/reminder_presentation.dart';
import '../../../reminders/presentation/pages/reminders_pages.dart';
import '../../../reminders/presentation/widgets/reminder_menu_button.dart';
import '../../data/pet_demo_store.dart';
import '../../data/pet_photo_repository.dart';
import '../../domain/pet_format.dart';
import '../../domain/pet_models.dart';
import '../../../chat/presentation/widgets/chat_conversation_menu.dart';
import '../../../../app/launch/route_restoration.dart';
import '../../../notifications/presentation/notifications_off_banner.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/pet_tab_bar.dart';
import '../widgets/pets_scaffold.dart';
import 'pet_data_page.dart';
import 'pet_edit_page.dart';
import 'pet_gallery_page.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';

class PetDetailPage extends StatefulWidget {
  const PetDetailPage({
    super.key,
    this.pet,
    this.initialTab = 0,
    this.remindersRepository,
    this.recordsRepository,
    this.measurementsRepository,
    this.monitoringNow,
    this.remindersNow,
  });

  final PetProfile? pet;
  final RemindersRepository? remindersRepository;
  final MedicalRecordsRepository? recordsRepository;
  final WeightMeasurementsRepository? measurementsRepository;
  final DateTime Function()? monitoringNow;
  final DateTime Function()? remindersNow;

  /// Which card opens first (reminders, chat, records...): used when the page
  /// is restored after the app was killed in the background.
  final int initialTab;

  @override
  State<PetDetailPage> createState() => _PetDetailPageState();
}

class _PetDetailPageState extends State<PetDetailPage> {
  PetProfile? _pet;
  late final MedicalRecordsRepository _recordsRepository =
      widget.recordsRepository ?? MedicalRecordsRepository();
  late final RemindersRepository _remindersRepository = widget.remindersRepository ?? RemindersRepository();
  final DogWalksRepository _walksRepository = DogWalksRepository();

  late int _openTab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    _pet = widget.pet ?? PetDemoStore.instance.list().firstOrNull;
    PetDemoStore.changes.addListener(_refresh);
  }

  @override
  void dispose() {
    PetDemoStore.changes.removeListener(_refresh);
    super.dispose();
  }

  /// The pet as it is now: a weighing rewrites its weight while the page is open, and
  /// "Modifica" started from the old copy would have put the old weight back.
  void _refresh() {
    final pet = _pet;
    final updated = pet == null ? null : PetDemoStore.instance.byId(pet.id);
    if (!mounted || updated == null || identical(updated, pet)) return;
    setState(() => _pet = updated);
  }

  // Remembered while open, so it can be reopened on the same card (restoration).
  @override
  Widget build(BuildContext context) {
    return RestorationMarker(
      kind: 'pet_detail',
      args: () => {
        'petId': (_pet ?? widget.pet)?.id,
        'tab': _openTab,
      },
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final pet = _pet ?? widget.pet ?? PetDemoStore.instance.list().firstOrNull;

    return PetsScaffold(
      title: pet == null ? context.l10n.petsDetailTitleFallback :
          pet.isAquarium ? context.l10n.petsHabitatAquarium : '',
      onBack: () => Navigator.of(context).maybePop(),
      actions: [
        OutlineIconButton(
          tooltip: context.l10n.petsDetailGalleryTooltip,
          onPressed: pet == null
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PetGalleryPage(pet: pet),
                    ),
                  ),
          icon: Icons.photo_library_outlined,
        ),
        OutlineIconButton(
          tooltip: context.l10n.commonEdit,
          onPressed: pet == null ? null : () => _openEdit(context, pet),
          icon: Icons.edit_outlined,
        ),
      ],
      body: pet == null
          ? CenteredPageState(
              child: EmptyState(
                title: context.l10n.petsDetailEmptyTitle,
                text: context.l10n.petsDetailEmptySubtitle,
                padding: EmptyState.insidePage,
                action: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(context.l10n.petsDetailBackToList),
                ),
              ),
            )
          : _PetDetailContent(
              pet: pet,
              recordsRepository: _recordsRepository,
              measurementsRepository: widget.measurementsRepository,
              monitoringNow: widget.monitoringNow,
              remindersNow: widget.remindersNow,
              remindersRepository: _remindersRepository,
              walksRepository: _walksRepository,
              initialTab: _openTab,
              onEdit: () => _openEdit(context, pet),
              onTabChanged: (index) {
                _openTab = index;
                RouteRestoration.instance.touch();
              },
            ),
    );
  }

  Future<void> _openEdit(BuildContext context, PetProfile pet) async {
    final updated = await Navigator.of(context).push<PetProfile>(
      MaterialPageRoute<PetProfile>(builder: (_) => PetEditPage(pet: pet)),
    );

    if (!mounted) return;
    if (updated != null) {
      setState(() => _pet = updated);
    }
  }
}

/// "Cane · Labrador · 3 anni" - what sits under the pet's name. Whatever is
/// missing is simply left out: no breed (or the bare "Altro") and no readable
/// birth date leave just the species. An aquarium shows its population
/// instead of a breed and has no age.
String petHeaderSubtitle(PetProfile pet, {DateTime? now, bool canvas=false}) {
  final breed = pet.breed.trim();
  final age = pet.isAquarium ? null : petAgeLabel(pet.birthDateLabel, now: now);
  final parts = <String>[
    if (!canvas || breed.isEmpty || breed == 'Altro') pet.speciesDisplayLabel,
    if (pet.isAquarium)
      pet.breedLabel
    else if (breed.isNotEmpty && breed != 'Altro')
      pet.breedLabel
    else if (breed == 'Altro' && (pet.dogSizeCategory ?? '').isNotEmpty)
      pet.breedLabel,
    if (age != null) age,
  ];
  return parts.join(' · ');
}

class _PetDetailContent extends StatefulWidget {
  const _PetDetailContent({
    required this.pet,
    required this.recordsRepository,
    required this.remindersRepository,
    required this.walksRepository,
    this.measurementsRepository,
    this.monitoringNow,
    this.remindersNow,
    this.initialTab = 0,
    this.onTabChanged,
    this.onEdit,
  });

  final PetProfile pet;
  final MedicalRecordsRepository recordsRepository;
  final RemindersRepository remindersRepository;
  final DogWalksRepository walksRepository;
  final WeightMeasurementsRepository? measurementsRepository;
  final DateTime Function()? monitoringNow;
  final DateTime Function()? remindersNow;
  final int initialTab;
  final ValueChanged<int>? onTabChanged;
  final VoidCallback? onEdit;

  @override
  State<_PetDetailContent> createState() => _PetDetailContentState();
}

class _PetDetailContentState extends State<_PetDetailContent>
    with SingleTickerProviderStateMixin {
  /// "Passeggiate" is offered for dogs only (owner request, 2026-10-03) -
  /// for any other species the tab (and so the start button, badges and
  /// history) simply isn't there. A non-dog that still has historic walks
  /// stored just never loads them.
  bool get _showsWalks => isDogSpecies(widget.pet.species);

  /// "Monitoraggio" (weight, growth, activity) has its own tab for every
  /// species but fish and aquariums.
  bool get _showsMonitoring => supportsWeightMonitoring(widget.pet);

  int get _tabCount =>
      3 + (_showsMonitoring ? 1 : 0) + (_showsWalks ? 1 : 0);

  // The restored tab index is clamped to the tabs this pet actually has.
  late TabController _tabController = TabController(
    length: _tabCount,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, _tabCount - 1),
  );

  void _reportTab() {
    if (!_tabController.indexIsChanging) widget.onTabChanged?.call(_tabController.index);
  }

  @override
  void initState() {
    super.initState();
    _tabController.addListener(_reportTab);
  }

  @override
  void didUpdateWidget(covariant _PetDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Editing the species while this page is open can add/remove a tab;
    // a TabController's length is fixed, so it has to be rebuilt.
    final expectedLength = _tabCount;
    if (_tabController.length != expectedLength) {
      final previousIndex = _tabController.index;
      _tabController.dispose();
      _tabController = TabController(
        length: expectedLength,
        vsync: this,
        initialIndex: previousIndex < expectedLength ? previousIndex : 0,
      )..addListener(_reportTab);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitat = widget.pet.habitat;
    final header = Column(
      children: [
        ValueListenableBuilder<int>(
          valueListenable: PetDemoStore.changes,
          builder: (context, _, __) => PetDemoStore.instance.isUnsynced(widget.pet.id)
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _UnsyncedPetBanner(petId: widget.pet.id),
                )
              : const SizedBox.shrink(),
        ),
        if (widget.pet.isAquarium)
          AppCard(
            key: const ValueKey('canvas-pet-identity'),
            canvasStyle: CanvasCardStyle.mint,
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.pet.name, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.xs),
                Text(petHeaderSubtitle(widget.pet, canvas: true), style: AppTextStyles.bodySmall),
                if (habitat?.volumeLiters case final liters?)
                  Text(formatVolumeIn(liters, UnitSettingsStore.instance.system), style: AppTextStyles.bodySmall),
                TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) =>
                    PetDataPage(petId: widget.pet.id, initialPet: widget.pet))),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                  child: Text(context.l10n.petsDataTitle),
                ),
              ])),
              const SizedBox(width: AppSpacing.sm),
              PetRingAvatar(pet: widget.pet, size: 78, showRing: false),
            ]),
          )
        else Container(
          key: const ValueKey('canvas-pet-identity'),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.pet.name, style: AppTextStyles.display.copyWith(fontSize:36)),
              const SizedBox(height: 4),
              Text([
                petHeaderSubtitle(widget.pet, canvas: true),
                if (speciesHasWeight(widget.pet.species) && widget.pet.weightLabel.trim().isNotEmpty)
                  weightLabelIn(widget.pet.weightLabel, UnitSettingsStore.instance.system,
                    alwaysKg: isAlwaysWeighedInKg(widget.pet.species, widget.pet.breed)),
              ].where((part) => part.isNotEmpty).join(' · '), style: AppTextStyles.bodySmall),
              const SizedBox(height:4),
              TextButton(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>PetDataPage(petId:widget.pet.id,initialPet:widget.pet))),style:TextButton.styleFrom(padding:EdgeInsets.zero,alignment:Alignment.centerLeft,minimumSize:const Size(0,40)),child:Row(mainAxisSize:MainAxisSize.min,children:[Text(context.l10n.petsDataTitle,style:AppTextStyles.bodySmall.copyWith(color:AppColors.primary,fontWeight:FontWeight.w700)),Icon(Icons.arrow_forward_rounded,size:16,color:AppColors.primary)])),
            ])),
            const SizedBox(width: 12),
            PetRingAvatar(pet: widget.pet, size: 100, showRing:false),
          ]),
        ),
        SizedBox(height: widget.pet.isAquarium || MediaQuery.textScalerOf(context).scale(14)>19 ? 16 : 6),
        if (habitat != null && !habitat.isEmpty) ...[
          _HabitatSummaryRow(pet: widget.pet, habitat: habitat),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.pet.isAquarium) ...[
          _AquariumStockCard(stock: widget.pet.aquariumStock, onEdit: widget.onEdit),
          const SizedBox(height: AppSpacing.md),
        ],
        // Tab order and count: the restored tab is saved by index.
        PetTabBar(
          controller: _tabController,
          labels: [
            context.l10n.petsDetailTabReminders,
            context.l10n.petsDetailTabChat,
            context.l10n.petsDetailTabRecords,
            if (_showsMonitoring) context.l10n.petsDetailTabMonitoring,
            if (_showsWalks) context.l10n.petsDetailTabWalks,
          ],
        ),
        SizedBox(height: MediaQuery.textScalerOf(context).scale(14)>19 ? AppSpacing.md : AppSpacing.xs),
      ],
    );
    final tabs = TabBarView(
      controller: _tabController,
      children: [
        _RemindersTab(
          pet: widget.pet,
          repository: widget.remindersRepository,
          now: widget.remindersNow,
          walkSummary: _showsWalks ? _DogWalkSummary(
            key: ValueKey(widget.pet.id),
            petId: widget.pet.id,
            repository: widget.walksRepository,
            now: widget.monitoringNow,
            onTap: () => _tabController.animateTo(_tabCount - 1),
          ) : null,
        ),
        _ChatTab(pet: widget.pet),
        PetMedicalRecordsTab(pet: widget.pet, repository: widget.recordsRepository),
        if (_showsMonitoring) MonitoringTab(pet: widget.pet, repository: widget.measurementsRepository, now: widget.monitoringNow),
        if (_showsWalks) _WalksTab(pet: widget.pet, repository: widget.walksRepository,
          now: widget.monitoringNow),
      ],
    );
    // The card fills what the header leaves. Only when that is too little to be
    // used (large text on a small phone) it takes a screen of its own and the
    // header scrolls away above it.
    return CustomScrollView(
      key: const ValueKey('pet-detail-scroll'),
      primary: false,
      slivers: [
        SliverToBoxAdapter(child: header),
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final screen = constraints.viewportMainAxisExtent;
            final left = screen - constraints.precedingScrollExtent;
            final smallest = MediaQuery.textScalerOf(context).scale(_smallestCard);
            return SliverToBoxAdapter(
              child: SizedBox(height: left >= smallest ? left : screen, child: tabs),
            );
          },
        ),
      ],
    );
  }
}

/// Under this height (it grows with the text) a card of the animal's page is not
/// worth showing.
const _smallestCard = 200.0;

/// Shared "sure you want to delete this?" prompt — reused by the
/// Promemoria, Chat and Referti tabs so the confirmation reads the same
/// everywhere.
Future<bool> _confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.large)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(context.l10n.commonDelete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// A single-line summary, tap to see the full habitat details — kept to
/// one line so it doesn't eat into the space the tabs below need.
class _HabitatSummaryRow extends StatelessWidget {
  const _HabitatSummaryRow({required this.pet, required this.habitat});

  final PetProfile pet;
  final HabitatDetails habitat;

  String _summary(BuildContext context) {
    final system = UnitSettingsStore.instance.system;
    final parts = <String>[
      if (habitat.hasDimensions) habitat.dimensionsLabelIn(system),
      if (habitat.volumeLiters != null)
        system.usesUsGallons
            ? formatVolumeIn(habitat.volumeLiters!, system)
            : '${habitat.volumeLiters} L',
      if (habitat.temperatureLabel.isNotEmpty) temperatureLabelIn(habitat.temperatureLabel, system),
    ];
    return parts.isEmpty ? context.l10n.petsDetailHabitatTapForDetails : parts.join(' · ');
  }

  void _openDetails(BuildContext context) {
    final system = UnitSettingsStore.instance.system;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * .8),
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(petHabitatLabel(pet.species, sheetContext.l10n), style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.md),
              if (habitat.hasDimensions)
                _HabitatDetailRow(
                    sheetContext.l10n.petsDetailHabitatDimensions, habitat.dimensionsLabelIn(system)),
              if (habitat.volumeLiters != null)
                _HabitatDetailRow(sheetContext.l10n.petsDetailHabitatVolume,
                    formatVolumeIn(habitat.volumeLiters!, system)),
              if (habitat.temperatureLabel.isNotEmpty)
                _HabitatDetailRow(sheetContext.l10n.petsFormHabitatTemperature,
                    temperatureLabelIn(habitat.temperatureLabel, system)),
              if (habitat.substrate.isNotEmpty)
                _HabitatDetailRow(sheetContext.l10n.petsFormHabitatSubstrate, habitat.substrate),
              if (habitat.notes.isNotEmpty)
                _HabitatDetailRow(sheetContext.l10n.petsFormHabitatEquipment, habitat.notes),
            ],
          ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (pet.isAquarium) {
      final system = UnitSettingsStore.instance.system;
      return AppCard(
        key: const ValueKey('aquarium-habitat-preview'),
        canvasStyle: CanvasCardStyle.row,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        onTap: () => _openDetails(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Semantics(header: true, child: Text(context.l10n.petsHabitatGeneric, style: AppTextStyles.title))),
            Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
          ]),
          if (habitat.hasDimensions)
            _HabitatPreviewRow(context.l10n.petsDetailHabitatDimensions, habitat.dimensionsLabelIn(system)),
          if (habitat.temperatureLabel.isNotEmpty)
            _HabitatPreviewRow(context.l10n.petsFormHabitatTemperature, temperatureLabelIn(habitat.temperatureLabel, system)),
          if (habitat.notes.trim().isNotEmpty)
            _HabitatPreviewRow(context.l10n.petsFormHabitatEquipment, habitat.notes, maxLines: 2),
          if (habitat.substrate.trim().isNotEmpty)
            _HabitatPreviewRow(context.l10n.petsFormHabitatSubstrate, habitat.substrate, maxLines: 2),
        ]),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      width: double.infinity,
      onTap: () => _openDetails(context),
      child: Row(
        children: [
          Icon(Icons.water_outlined,
              size: 16, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${petHabitatLabel(pet.species, context.l10n)} · ${_summary(context)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                  color: AppColors.text, fontWeight: FontWeight.w600),
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              size: 16, color: AppColors.mutedText),
        ],
      ),
    );
  }
}

class _HabitatPreviewRow extends StatelessWidget {
  const _HabitatPreviewRow(this.label, this.value, {this.maxLines});
  final String label;
  final String value;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Divider(height: 1, color: AppColors.border),
      const SizedBox(height: AppSpacing.xs),
      LayoutBuilder(builder: (context, constraints) {
      final stacked = constraints.maxWidth < 240 || MediaQuery.textScalerOf(context).scale(14) > 20;
      final title = Text(label, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700));
      final detail = Text(value, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textAlign: stacked ? TextAlign.start : TextAlign.end, style: AppTextStyles.bodySmall);
      return stacked
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, detail])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: title), const SizedBox(width: AppSpacing.sm), Expanded(child: detail),
          ]);
      }),
    ]),
  );
}

class _HabitatDetailRow extends StatelessWidget {
  const _HabitatDetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 2),
          Text(value,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
        ],
      ),
    );
  }
}

class _AquariumStockCard extends StatelessWidget {
  const _AquariumStockCard({required this.stock, this.onEdit});

  final List<FishStock> stock;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      canvasStyle: CanvasCardStyle.row,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Expanded(child: Semantics(header: true, child: Text(context.l10n.petsDetailPopulation, style: AppTextStyles.title))),
            if (onEdit != null) IconButton(key: const ValueKey('aquarium-stock-edit'),
              onPressed: onEdit, tooltip: context.l10n.commonEdit, icon: const Icon(Icons.edit_outlined)),
          ]),
          const SizedBox(height: AppSpacing.xs),
          // Capped so a big population can't push the tabs below off
          // screen — scrolls internally instead once there are more than
          // ~3 species.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.textScalerOf(context).scale(108).clamp(108, 216).toDouble()),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              itemCount: stock.length,
              separatorBuilder: (_, __) =>
                  Divider(height: AppSpacing.sm, color: AppColors.border),
              itemBuilder: (context, index) {
                final item = stock[index];
                return Row(
                  children: [
                    ExcludeSemantics(child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.pets_outlined, color: AppColors.primary, size: 18),
                    )),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        item.species,
                        style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.text, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '× ${item.count}',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.text, fontWeight: FontWeight.w700),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Promemoria tab
// ---------------------------------------------------------------------------

class _RemindersTab extends StatefulWidget {
  const _RemindersTab({required this.pet, required this.repository, this.walkSummary, this.now});

  final PetProfile pet;
  final RemindersRepository repository;
  final Widget? walkSummary;
  final DateTime Function()? now;

  @override
  State<_RemindersTab> createState() => _RemindersTabState();
}

class _RemindersTabState extends State<_RemindersTab> {
  Future<void> _reload() async {
    // The list already rebuilds on its own via RemindersRepository.changes
    // (see the ValueListenableBuilder in build()) — kept for the explicit
    // reload-after-navigation-return calls below.
    await widget.repository.loadReminders();
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
          builder: (_) =>
              ReminderCreatePage(petName: widget.pet.name, petId: widget.pet.id)),
    );
    if (!mounted) return;
    await _reload();
  }

  Future<void> _openDetail(ReminderEntry reminder) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
          builder: (_) => ReminderDetailPage(reminder: reminder)),
    );
    if (!mounted) return;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final dense = MediaQuery.textScalerOf(context).scale(14)<=19;
    return Column(
      children: [
        // Shown only while the phone does not let reminders ring.
        const NotificationsOffBanner(),
        Expanded(
          child: ValueListenableBuilder<int>(
            valueListenable: RemindersRepository.changes,
            builder: (context, _, __) => FutureBuilder<List<ReminderEntry>>(
              future: widget.repository.loadReminders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: PetLoader());
                }

                // Only the open ones, by the same rule as the reminders list
                // and the calendars (isOpenReminder).
                final reminders = openReminders(snapshot.data ?? const <ReminderEntry>[])
                    .where((reminder) => reminderIsOfPet(reminder, widget.pet))
                    .toList(growable: false);

                if (reminders.isEmpty) {
                  if (widget.walkSummary != null) {
                    return ListView(key: const ValueKey('pet-reminders-list'), children: [
                      widget.walkSummary!,
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(onPressed: _openCreate, icon: const Icon(Icons.add_rounded),
                        label: Text(context.l10n.petsDetailRemindersNew)),
                      const SizedBox(height: AppSpacing.lg),
                      EmptyState.figure(
                        figure: PetRingAvatar(pet: widget.pet, size: 64),
                        text: context.l10n.petsDetailRemindersEmpty(widget.pet.name),
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      ),
                    ]);
                  }
                  return Column(children:[
                    SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:_openCreate,icon:const Icon(Icons.add_rounded),label:Text(context.l10n.petsDetailRemindersNew))),
                    Expanded(child:_PetEmptyTab(pet:widget.pet,text:context.l10n.petsDetailRemindersEmpty(widget.pet.name))),
                  ]);
                }
                // The same calendar reference drives the grouping and the row's label.
                final now = (widget.now ?? DateTime.now)();
                final start = DateTime(now.year, now.month, now.day);
                final tomorrow = DateTime(now.year, now.month, now.day + 1);
                final dayOrder = reminders.toList()..sort((a, b) => a.dueAt.compareTo(b.dueAt));
                final previous = dayOrder.where((r) => r.dueAt.isBefore(start));
                final today = dayOrder.where((r) => !r.dueAt.isBefore(start) && r.dueAt.isBefore(tomorrow));
                final upcoming = dayOrder.where((r) => !r.dueAt.isBefore(tomorrow));
                return ListView(key: const ValueKey('pet-reminders-list'), children:[
                  if (widget.walkSummary != null) ...[
                    widget.walkSummary!,
                    SizedBox(height: dense ? AppSpacing.xs : AppSpacing.md),
                  ],
                  Row(children:[
                    Expanded(child:Text(previous.isNotEmpty
                        ? context.l10n.remindersPreviousDays
                        : today.isNotEmpty
                            ? context.l10n.remindersTodayCapitalized
                            : context.l10n.remindersTitle, style:AppTextStyles.heading)),
                    TextButton.icon(onPressed:_openCreate,icon:const Icon(Icons.add,size:16),label:Text(context.l10n.commonAdd)),
                  ]),
                  for (final r in previous) _ReminderRow(reminder:r,repository:widget.repository,now:now,onTap:()=>_openDetail(r)),
                  if (previous.isNotEmpty && today.isNotEmpty) ...[
                    SizedBox(height:dense?8:18),
                    Text(context.l10n.remindersTodayCapitalized,style:AppTextStyles.heading),
                    SizedBox(height:dense?4:8),
                  ],
                  for(final r in today) _ReminderRow(reminder:r,repository:widget.repository,now:now,onTap:()=>_openDetail(r)),
                  if(upcoming.isNotEmpty)...[
                    SizedBox(height:dense?8:18),
                    Text(context.l10n.sharedComingSoon,style:AppTextStyles.heading),
                    SizedBox(height:dense?4:8),
                    for(final r in upcoming) _ReminderRow(reminder:r,repository:widget.repository,now:now,onTap:()=>_openDetail(r)),
                  ],
                  SizedBox(height:dense?4:10),
                  FilledButton.tonalIcon(key:const ValueKey('pet-reminders-calendar'),onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const RemindersListPage())),style:FilledButton.styleFrom(backgroundColor:AppColors.primarySoft,foregroundColor:AppColors.primary),icon:const Icon(Icons.calendar_today_outlined),label:Text(context.l10n.commonOpenCalendar)),
                ]);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Read-only summary of this dog's actual completed activity. The existing
/// Walks tab remains the single place to start, edit or manage walks.
class _DogWalkSummary extends StatefulWidget {
  const _DogWalkSummary({super.key, required this.petId, required this.repository,
    required this.onTap, this.now});

  final String petId;
  final DogWalksRepository repository;
  final VoidCallback onTap;
  final DateTime Function()? now;

  @override
  State<_DogWalkSummary> createState() => _DogWalkSummaryState();
}

class _DogWalkSummaryState extends State<_DogWalkSummary> {
  late Future<List<WalkSession>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.loadWalkSummaries(resolveCurrentOwnerId());
    DogWalksRepository.changes.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() {
        _future = widget.repository.loadWalkSummaries(resolveCurrentOwnerId());
      });
    }
  }

  @override
  void dispose() {
    DogWalksRepository.changes.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<WalkSession>>(
    future: _future,
    builder: (context, snapshot) {
      final walks = snapshot.data;
      final week = walks == null ? null : aggregateWeeklyActivity(
        walks.where((walk) => walk.petId == widget.petId),
        now: (widget.now ?? DateTime.now)(), weeks: 1,
      ).single;
      return AppCard(
        key: const ValueKey('dog-walk-summary'),
        canvasStyle: CanvasCardStyle.mint,
        onTap: widget.onTap,
        child: LayoutBuilder(builder: (context, constraints) {
          final showArt = constraints.maxWidth >= 250 &&
            MediaQuery.textScalerOf(context).scale(14) <= 20;
          return Row(
            children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text(context.l10n.petsDetailTabWalks,
                    style: AppTextStyles.title)),
                  if (week != null && week.walkCount > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${context.l10n.monitoringActivityWalkCount(week.walkCount)} · ${walkDistanceLabel(week.distanceMeters)}',
                      key: const ValueKey('dog-walk-summary-metrics'),
                      style: AppTextStyles.bodySmall,
                    ),
                    Text(context.l10n.monitoringActivityWeekOf(formatAppDate(week.weekStart,'d MMM')),
                      style: AppTextStyles.caption),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(children: [
                    Expanded(child: Text(context.l10n.petsDetailWalksOpen,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700))),
                    Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
                  ]),
                ],
              )),
              if (showArt) ...[
                const SizedBox(width: AppSpacing.md),
                const CanvasArtwork(CanvasArt.walk, size: 76),
              ],
            ],
          );
        }),
      );
    },
  );
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow(
      {required this.reminder, required this.repository, required this.onTap, required this.now});

  final ReminderEntry reminder;
  final RemindersRepository repository;
  final VoidCallback onTap;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final presentation = ReminderPresentation.of(reminder, now: now);
    return _CompactRow(
      onTap: onTap,
      dense: MediaQuery.textScalerOf(context).scale(14) <= 19,
      leading: CanvasArtwork(switch(reminder.effectiveCategory.key) {
        'grooming' => CanvasArt.brush,
        'other' => CanvasArt.calendar,
        _ => CanvasArt.med,
      }, size: 40),
      title: reminder.title,
      subtitle: presentation.listKindLabel ?? '',
      trailingText: presentation.dateLabel,
      // Edit / mark done / delete live in the three-dot menu; the list
      // rebuilds by itself through RemindersRepository.changes.
      trailingAction: ReminderMenuButton(reminder: reminder, repository: repository),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat tab
// ---------------------------------------------------------------------------

class _ChatTab extends StatefulWidget {
  const _ChatTab({required this.pet});

  final PetProfile pet;

  @override
  State<_ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<_ChatTab> {
  final ChatDemoStore _store = ChatDemoStore.instance;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    // Restores the owner's stored conversations from the backend (no-op
    // once loaded, or without a backend).
    _store.ensureHydrated();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final conversations = _store.conversations
            .where((c) => c.petId == widget.pet.id)
            .toList(growable: false);

        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                // Busy from the tap until the chat is open: no second tap, and a sign.
                onPressed: _starting ? null : () => unawaited(_startConversation(context)),
                icon: _starting
                    ? PetLoader.small(color: AppColors.onPrimary)
                    : const Icon(Icons.add_comment_outlined, size: 18),
                label: Text(context.l10n.petsDetailChatNew),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: conversations.isEmpty
                  ? _PetEmptyTab(
                      pet: widget.pet,
                      text: context.l10n.petsDetailChatEmpty(widget.pet.name),
                    )
                  : ListView.separated(
                      itemCount: conversations.length + 1,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, index) {
                        if (index == 0) {
                          return Semantics(
                            header: true,
                            child: Text(context.l10n.petsDetailChatRecent, style: AppTextStyles.title),
                          );
                        }
                        final conversation = conversations[index - 1];
                        return Dismissible(
                          key: ValueKey(conversation.id),
                          direction: DismissDirection.endToStart,
                          background: const _DeleteSwipeBackground(),
                          confirmDismiss: (_) =>
                              _confirmDeleteChat(context, conversation),
                          onDismissed: (_) =>
                              _deleteConversation(conversation.id),
                          child: _ChatRow(
                            conversation: conversation,
                            onTap: () =>
                                _openConversation(context, conversation),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteConversation(String id) async {
    final result = await _store.deleteConversation(id);
    result.fold(
      onSuccess: (_) {},
      onFailure: (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.l10n.petsDetailChatDeleteFailed(error.message))),
        );
      },
    );
  }

  Future<bool> _confirmDeleteChat(
      BuildContext context, ChatConversationSummary conversation) {
    return _confirmDelete(
      context,
      title: context.l10n.petsDetailChatDeleteTitle,
      message: context.l10n.petsDetailChatDeleteMessage(conversation.title),
    );
  }

  void _openConversation(
      BuildContext context, ChatConversationSummary conversation) {
    final detail = _store.conversationById(conversation.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatConversationDetailPage(
          conversationId: conversation.id,
          initialConversation: detail,
        ),
      ),
    );
  }

  Future<void> _startConversation(BuildContext context) async {
    setState(() => _starting = true);
    try {
      await startChatWithPet(context, petId: widget.pet.id, petName: widget.pet.name);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow(
      {required this.conversation,
      required this.onTap,
      });

  final ChatConversationSummary conversation;
  final VoidCallback onTap;


  @override
  Widget build(BuildContext context) {
    return _CompactRow(
      onTap: onTap,
      trailingAction: ChatConversationMenuButton(
        conversationId: conversation.id,
        title: conversation.title,
        petName: conversation.activePetName,
      ),
      leading: const _RowIcon(icon: Icons.chat_bubble_outline_rounded),
      title: conversation.title,
      subtitle: conversation.previewMessage,
      trailingText: conversation.updatedAtLabel,
      badgeCount: conversation.unreadCount,
    );
  }
}

class _DeleteSwipeBackground extends StatelessWidget {
  const _DeleteSwipeBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Icon(Icons.delete_outline_rounded, color: AppColors.danger),
    );
  }
}

// ---------------------------------------------------------------------------
// Passeggiate tab
// ---------------------------------------------------------------------------

class _WalksTab extends StatefulWidget {
  const _WalksTab({required this.pet, required this.repository, this.now});

  final PetProfile pet;
  final DogWalksRepository repository;
  final DateTime Function()? now;

  @override
  State<_WalksTab> createState() => _WalksTabState();
}

class _WalksTabState extends State<_WalksTab> {
  // History, records, favorites and recents all hang off this controller: it
  // reloads on any change (walk just finished, favorite toggled, a walk
  // deleted) without ever blanking the list, and applies star/trash taps
  // optimistically (owner reports, 2026-10-03 and 2026-10-05).
  late final WalkHistoryController _history = WalkHistoryController(
    petId: widget.pet.id,
    repository: widget.repository,
  )..refresh();

  /// This pet photos (rows only, no image bytes): the places they were taken
  /// on each walk show as dots on the history thumbnails.
  List<PetPhotoEntry> _photos = const [];

  @override
  void initState() {
    super.initState();
    PetPhotoRepository.changes.addListener(_loadPhotos);
    _loadPhotos();
  }

  @override
  void dispose() {
    PetPhotoRepository.changes.removeListener(_loadPhotos);
    _history.dispose();
    super.dispose();
  }

  Future<void> _loadPhotos() async {
    try {
      final photos = await PetPhotoRepository().list(widget.pet.id);
      if (!mounted) return;
      setState(() => _photos = [for (final photo in photos) if (!photo.isVideo) photo]);
    } catch (_) {
      // Dots are an extra: the thumbnails are the same without them.
    }
  }

  List<Coordinates> _photoPointsFor(WalkSession walk) => [
        for (final pin in walkPhotoPins(
          walk,
          [for (final photo in _photos) (id: photo.id, takenAt: photo.takenAt)],
        ))
          pin.at,
      ];

  /// Pushes the live/paused/fresh-start page - ActiveWalkPage itself already
  /// knows whether to resume the singleton's in-progress walk or start a
  /// new one, so this is the only navigation this tab needs regardless of
  /// which button triggered it (owner request, 2026-09-30: "Avvia
  /// passeggiata" no longer shows at all once a walk is active for this
  /// pet, so there's nothing left for a separate "already active" branch
  /// here to guard against).
  Future<void> _openWalkPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(builder: (_) => ActiveWalkPage(pet: widget.pet)),
    );
    if (!mounted) return;
    unawaited(_history.refresh());
  }

  Future<void> _showBadges() async {
    await _history.settled;
    if (!mounted) return;
    await showBadgeGalleryDialog(context,
        petId: widget.pet.id, petName: widget.pet.name, walksForPet: _history.walks ?? const <WalkSession>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: ActiveWalkController.instance,
          builder: (context, _) {
            final controller = ActiveWalkController.instance;
            final activeForThisPet =
                controller.isActive && controller.walk?.petId == widget.pet.id;
            // Keep the live status full width, with no second start action.
            final start = FilledButton.icon(
              key: const ValueKey('walks-start-action'),
              onPressed: _openWalkPage,
              icon: Icon(
                activeForThisPet && controller.walk!.isPaused
                    ? Icons.pause_circle_filled_rounded
                    : Icons.directions_walk_rounded,
                size: 18,
              ),
              label: activeForThisPet
                  ? _WalkStatusLabel(walk: controller.walk!)
                  : Text(context.l10n.petsDetailWalksStart),
            );
            final badges = OutlinedButton.icon(
              key: const ValueKey('walks-badges-action'),
              onPressed: _showBadges,
              icon: const Icon(Icons.emoji_events_outlined, size: 18),
              label: Text(context.l10n.petsDetailWalksBadges),
            );
            return LayoutBuilder(builder: (context, constraints) {
              final together = !activeForThisPet && constraints.maxWidth >= 340 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 16;
              if (together) {
                return Row(key: const ValueKey('walks-compact-actions'), children: [
                  Expanded(flex: 2, child: start),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: badges),
                ]);
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                start,
                const SizedBox(height: AppSpacing.sm),
                badges,
              ]);
            });
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: AnimatedBuilder(
            animation: _history,
            builder: (context, _) {
              // Only the very first load shows the loader; later reloads
              // keep the walks on screen until the new ones arrive.
              final walks = _history.walks;
              if (walks == null) {
                return const Center(child: PetLoader());
              }
              if (walks.isEmpty) {
                return _PetEmptyTab(
                  pet: widget.pet,
                  text: context.l10n.petsDetailWalksEmpty(widget.pet.name),
                );
              }

              final history = buildWalkHistoryView(walks);
              // Same owner/pet-scoped aggregation used by Monitoraggio. No
              // second store or synthetic statistics; retained routes are not required.
              final week = aggregateWeeklyActivity(walks,
                now: (widget.now ?? DateTime.now)(), weeks: 1).single;
              return ListView(
                children: [
                  _WalkWeekCard(week: week),
                  const SizedBox(height: AppSpacing.md),
                  if (history.longestDistance != null || history.longestDuration != null) ...[
                    _WalksSectionLabel(context.l10n.petsDetailWalksRecords),
                    if (history.longestDistance != null)
                      _WalkCard(
                        key: ValueKey('record-distance-${history.longestDistance!.id}'),
                        walk: history.longestDistance!,
                        petName: widget.pet.name,
                        history: _history,
                        photoPoints: _photoPointsFor(history.longestDistance!),
                        recordLabel: history.longestDuration?.id == history.longestDistance!.id
                            ? context.l10n.petsDetailWalkLongestAndDuration
                            : context.l10n.petsDetailWalkLongest,
                      ),
                    if (history.longestDuration != null &&
                        history.longestDuration!.id != history.longestDistance?.id) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _WalkCard(
                        key: ValueKey('record-duration-${history.longestDuration!.id}'),
                        walk: history.longestDuration!,
                        petName: widget.pet.name,
                        history: _history,
                        photoPoints: _photoPointsFor(history.longestDuration!),
                        recordLabel: context.l10n.petsDetailWalkLongestDuration,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (walks.any((walk) => walk.isFavorite)) ...[
                    TextButton(
                      key: const ValueKey('walks-open-favorites'),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: AlignmentDirectional.centerStart),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => _WalkFavoritesPage(petName: widget.pet.name, history: _history),
                      )),
                      child: Row(children: [
                        const Icon(Icons.star_rounded),
                        const SizedBox(width: 8),
                        Expanded(child: Semantics(header: true, child: Text(context.l10n.petsDetailWalksFavoritesTitle, style: AppTextStyles.title))),
                        const Icon(Icons.chevron_right_rounded),
                      ]),
                    ),
                    for (final walk in history.favorites) ...[
                      _WalkCard(
                          key: ValueKey('favorite-${walk.id}'),
                          walk: walk,
                          petName: widget.pet.name,
                          history: _history,
                          photoPoints: _photoPointsFor(walk)),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (history.recent.isNotEmpty) ...[
                    _WalksSectionLabel(context.l10n.petsDetailWalksRecent),
                    for (final walk in history.recent) ...[
                      _WalkCard(
                          key: ValueKey('recent-${walk.id}'),
                          walk: walk,
                          petName: widget.pet.name,
                          history: _history,
                          photoPoints: _photoPointsFor(walk),
                          recordLabel: history.highlightLabelFor(walk)),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// All actual favorites for the selected pet, including a favorite that is
/// also a record. No extra storage or independent filter; the existing history
/// controller remains the source of truth and the existing detail opens on tap.
class _WalkFavoritesPage extends StatelessWidget {
  const _WalkFavoritesPage({required this.petName, required this.history});
  final String petName;
  final WalkHistoryController history;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PageHeader(title: t.petsDetailWalksFavoritesTitle),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: history,
          builder: (context, _) {
            final favorites = (history.walks ?? const <WalkSession>[])
              .where((walk) => walk.isFavorite).toList();
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                Text(petName, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.md),
                for (final walk in favorites) ...[
                  ListTile(
                    key: ValueKey('walk-favorite-row-${walk.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.secondarySoft,
                      child: Icon(Icons.favorite_border_rounded, color: AppColors.primary),
                    ),
                    title: Text(walkDateLabel(walk.startedAt),
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.text)),
                    subtitle: Text([
                      walkDistanceLabel(walk.distanceMeters),
                      if (walk.durationSeconds != null) walkDurationLabel(walk.durationSeconds),
                    ].join(' · '), style: AppTextStyles.bodySmall),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => WalkDetailPage(walk: walk, petName: petName),
                    )),
                  ),
                  const Divider(height: 1),
                ],
                if (favorites.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text(t.walksFavoritesEmpty, style: AppTextStyles.bodySmall),
                  ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  key: const ValueKey('walk-favorites-back'),
                  style: OutlinedButton.styleFrom(backgroundColor: AppColors.secondarySoft,
                    foregroundColor: AppColors.text, side: BorderSide.none),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(t.commonBack),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Compact real summary, using the same week boundary and unit settings as
/// the monitoring chart. Wrap instead of truncating at large text sizes.
class _WalkWeekCard extends StatelessWidget {
  const _WalkWeekCard({required this.week});

  final WeeklyActivity week;

  @override
  Widget build(BuildContext context) {
    final metrics = <(String, String)>[
      (walkDistanceLabel(week.distanceMeters), context.l10n.walksStatDistance),
      (walkDurationLabel(week.durationSeconds), context.l10n.walksStatDuration),
      (week.walkCount.toString(), context.l10n.petsDetailTabWalks),
    ];
    final compactSummary = MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(
            context.l10n.monitoringActivityWeekOf(formatAppDate(week.weekStart, 'd MMM')),
            style: AppTextStyles.title,
          )),
          SizedBox(height: compactSummary ? AppSpacing.xs : AppSpacing.sm),
          LayoutBuilder(builder: (context, constraints) {
            final compact = constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            final width = compact ? constraints.maxWidth : (constraints.maxWidth - 2 * AppSpacing.sm) / 3;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (index, metric) in metrics.indexed)
                  SizedBox(width: width, child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metric.$1, key: index == 2 ? const ValueKey('walk-week-count') : null,
                        style: AppTextStyles.body.copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
                      Text(metric.$2, style: AppTextStyles.caption),
                    ],
                  )),
              ],
            );
          }),
        ],
      );
    // The standard weekly summary shares the unframed metric hierarchy of
    // the completed walk. Keep the roomy card and wrapped metrics at large text.
    return compactSummary
        ? Padding(key: const ValueKey('walk-week-flat-summary'),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: content)
        : AppCard(canvasStyle: CanvasCardStyle.mint, child: content);
  }
}

// Deleted the inline "always-visible earned badges" row here (owner
// request, 2026-09-30: badges should only be visible on demand, via the
// "Badge" button's gallery - see badge_gallery_dialog.dart).

/// The status button's content next to the walk-tracking button: live
/// "Passeggiata in corso · distanza · mm:ss" or "In pausa · ..." while
/// paused. Owns its own ticker (rather than relying on the parent's
/// AnimatedBuilder, which only fires on an accepted GPS point) so the time
/// actually counts up once a second, and stops ticking while paused since
/// walkActiveDurationSeconds freezes anyway (owner request, 2026-09-30).
class _WalkStatusLabel extends StatefulWidget {
  const _WalkStatusLabel({required this.walk});

  final WalkSession walk;

  @override
  State<_WalkStatusLabel> createState() => _WalkStatusLabelState();
}

class _WalkStatusLabelState extends State<_WalkStatusLabel> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant _WalkStatusLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  void _syncTicker() {
    if (widget.walk.isPaused) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeSeconds = walkActiveDurationSeconds(widget.walk);
    final distance = walkDistanceLabel(widget.walk.distanceMeters);
    final elapsed = walkElapsedLabel(activeSeconds);
    return Text(
      widget.walk.isPaused
          ? context.l10n.petsDetailWalkStatusPaused(distance, elapsed)
          : context.l10n.petsDetailWalkStatusActive(distance, elapsed),
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Bumped up from AppTextStyles.caption (owner report, 2026-09-30: section
/// titles were too small to notice) - body-sized and bold instead. No
/// explicit appScaleOf multiplication here: unlike icon/avatar sizes, text
/// is already scaled once for screen width by the ambient TextScaler set
/// up in app.dart's MaterialApp.builder - multiplying the fontSize by
/// appScaleOf too would scale it a second time.
class _WalksSectionLabel extends StatelessWidget {
  const _WalksSectionLabel(this.text);

  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: text.contains('🏆')
          ? Semantics(header: true, label: text, child: ExcludeSemantics(child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Text(text.replaceAll('🏆', '').trim(), style: AppTextStyles.title),
                Icon(Icons.emoji_events_outlined, size: 20, color: AppColors.primary),
              ],
            )))
          : Semantics(header: true, child: Text(text, style: AppTextStyles.title)),
    );
  }
}

/// A retained walk (record / favorite / recent - see walk_retention.dart),
/// shown with its map so "in evidenza" actually means something visual, not
/// just a number. Walks pruned outside retention have an empty route and
/// never reach this widget (buildWalkHistoryView only surfaces retained
/// ones).
class _WalkCard extends StatelessWidget {
  const _WalkCard({
    super.key,
    required this.walk,
    required this.petName,
    required this.history,
    this.photoPoints = const [],
    this.recordLabel,
  });

  final WalkSession walk;
  final String petName;

  /// Star and trash go through it: the card changes at once, the write
  /// follows behind and is undone with a message if it is refused.
  final WalkHistoryController history;

  /// Where photos were taken on this walk, for the thumbnail dots.
  final List<Coordinates> photoPoints;

  /// "Più lunga" / "Più duratura" / both, when this card is shown under the
  /// Record section (owner request, 2026-09-30: distance and duration are
  /// tracked as separate records, possibly the same walk or two different
  /// ones - walk_retention.dart). Null everywhere else.
  final String? recordLabel;

  Future<void> _toggleFavorite(BuildContext context) async {
    if (walk.isFavorite) {
      // Un-starring can hand the walk back to the "outside retention" pool,
      // where it may lose its route on the next prune if it's no longer the
      // record or among the last 3 (walk_retention.dart) - the owner should
      // know that before it happens (owner request, 2026-09-30).
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.petsDetailWalkUnfavoriteTitle),
          content: Text(context.l10n.petsDetailWalkUnfavoriteMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.petsDetailWalkUnfavoriteConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await history.setFavorite(walk, !walk.isFavorite);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.petsDetailWalkDeleteTitle),
        content: Text(
          context.l10n.petsDetailWalkDeleteMessage(
            walkDateLabel(walk.startedAt),
            walkDistanceLabel(walk.distanceMeters),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await history.delete(walk);
  }

  Future<void> _openDetail(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WalkDetailPage(walk: walk, petName: petName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      walkDistanceLabel(walk.distanceMeters),
      if (walk.durationSeconds != null) walkDurationLabel(walk.durationSeconds),
      if (walk.stepCountEstimate != null)
        context.l10n.petsDetailWalkSteps(walk.stepCountEstimate!),
    ];
    return AppCard(
      onTap: () => _openDetail(context),
      padding: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (walk.route.isNotEmpty)
              SizedBox(
                height: 150,
                child: WalkMiniMap(walk: walk, photoPoints: photoPoints),
              ) else
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
                child: Row(children: [
                  Icon(Icons.map_outlined, size: 18, color: AppColors.mutedText),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(context.l10n.walksMapUnavailable, style: AppTextStyles.caption)),
                ]),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (recordLabel != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              recordLabel!,
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          walkDateLabel(walk.startedAt),
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(subtitleParts.join(' · '), style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: walk.isFavorite
                        ? context.l10n.petsDetailWalkUnfavoriteConfirm
                        : context.l10n.petsDetailWalkFavoriteTooltip,
                    onPressed: () => _toggleFavorite(context),
                    icon: Icon(
                      walk.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: walk.isFavorite ? AppColors.warning : AppColors.mutedText,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.commonDelete,
                    onPressed: () => _delete(context),
                    icon: Icon(Icons.delete_outline_rounded, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared compact primitives
// ---------------------------------------------------------------------------

class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Icon(icon, size: 17, color: AppColors.secondaryStrong),
    );
  }
}

class _CompactRow extends StatelessWidget {
  const _CompactRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailingText,
    this.trailingAction,
    this.badgeCount = 0,
    this.dense = false,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final String? trailingText;
  final Widget? trailingAction;
  final int badgeCount;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      canvasStyle: CanvasCardStyle.row,
      padding: EdgeInsets.symmetric(vertical: dense ? 5 : 13),
      onTap: onTap,
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle.isNotEmpty || (trailingText?.isNotEmpty ?? false))
                  Text([if(subtitle.isNotEmpty)subtitle,if(trailingText?.isNotEmpty??false)trailingText!].join(' · '),maxLines:2,overflow:TextOverflow.ellipsis,style:AppTextStyles.bodySmall),
              ],
            ),
          ),
          if (badgeCount > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (trailingAction != null) ...[
            const SizedBox(width: 2),
            trailingAction!,
          ],
          if (onTap != null && trailingAction == null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.mutedText),
          ],
        ],
      ),
    );
  }
}

/// A card of the animal with nothing in it yet: the animal's own face.
class _PetEmptyTab extends StatelessWidget {
  const _PetEmptyTab({required this.pet, required this.text});

  final PetProfile pet;
  final String text;

  @override
  Widget build(BuildContext context) {
    return CenteredPageState(
      child: EmptyState.figure(
        figure: PetRingAvatar(pet: pet, size: 64),
        text: text,
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
      ),
    );
  }
}

extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

/// Shown while a pet change is only on this device. "Riprova" tries the
/// server again; the pet keeps its local data either way.
class _UnsyncedPetBanner extends StatefulWidget {
  const _UnsyncedPetBanner({required this.petId});

  final String petId;

  @override
  State<_UnsyncedPetBanner> createState() => _UnsyncedPetBannerState();
}

class _UnsyncedPetBannerState extends State<_UnsyncedPetBanner> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final ok = await PetDemoStore.instance.retrySync(widget.petId);
    if (!mounted) return;
    setState(() => _retrying = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.petsDetailUnsyncedRetryFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: AppColors.danger,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.petsDetailUnsyncedBanner,
              style: AppTextStyles.caption.copyWith(color: AppColors.danger, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _retrying
              ? const PetLoader.small()
              : TextButton(onPressed: _retry, child: Text(context.l10n.commonRetry)),
        ],
      ),
    );
  }
}