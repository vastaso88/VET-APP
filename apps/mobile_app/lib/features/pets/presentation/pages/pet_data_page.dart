import 'package:flutter/material.dart';

import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/date_formats.dart';
import '../../../medical_records/presentation/pages/pet_conditions_page.dart';
import '../../../monitoring/domain/weight_measurement.dart';
import '../../../monitoring/presentation/pages/monitoring_tab.dart';
import '../../../monitoring/data/weight_measurements_repository.dart';
import '../../../monitoring/domain/body_condition.dart';
import '../../../monitoring/domain/body_condition_guide.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../monitoring/domain/weight_units.dart';
import '../../data/pet_demo_store.dart';
import '../../domain/pet_details.dart';
import '../../domain/pet_format.dart';
import '../../domain/pet_models.dart';
import '../../domain/pet_value_labels.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/pet_sections.dart';
import '../widgets/pets_scaffold.dart';
import 'pet_edit_page.dart';
import 'pet_portrait_page.dart';
import '../../../../shared/widgets/app_card.dart';

/// One line under the pet's header that opens [PetDataPage]: sex, weight and
/// whether the microchip is on file, at a glance.
class PetDataSummaryRow extends StatelessWidget {
  const PetDataSummaryRow({required this.pet, super.key});

  final PetProfile pet;

  String _summary(BuildContext context) {
    final t = context.l10n;
    final weight = pet.weightLabel.trim();
    final parts = <String>[
      // "Sconosciuto" here read as if the pet's data were unknown (test round 2):
      // the line names a sex only when there is one; Dati animale still says it.
      if (pet.species != 'Pesce' && pet.sex.trim().isNotEmpty && pet.sex.trim() != sexUnknown)
        localizedSexLabel(pet.sex),
      if (weight.isNotEmpty && speciesHasWeight(pet.species))
        weightLabelIn(
          weight,
          UnitSettingsStore.instance.system,
          alwaysKg: isAlwaysWeighedInKg(pet.species, pet.breed),
        ),
      if (pet.isSterilized == true && speciesHasNeutering(pet.species, breed: pet.breed))
        t.petsDataSummarySterilized,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final missingChip = isMicrochipMissingForDog(pet);
    final summary = _summary(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      width: double.infinity,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PetDataPage(petId: pet.id, initialPet: pet)),
      ),
      child: Row(
        children: [
          Icon(Icons.badge_outlined, size: 16, color: AppColors.secondaryStrong),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              summary.isEmpty
                  ? context.l10n.petsDataTitle
                  : '${context.l10n.petsDataTitle} · $summary',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (missingChip) ...[
            Icon(Icons.info_outline_rounded, size: 14, color: AppColors.warning),
            const SizedBox(width: AppSpacing.xs),
          ],
          Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.mutedText),
        ],
      ),
    );
  }
}

/// "Dati animale": the profile in three blocks — who the animal is, what it is
/// like, and its documents (microchip, neutering).
class PetDataPage extends StatefulWidget {
  const PetDataPage({required this.petId, required this.initialPet, this.measurementsRepository, super.key});

  final String petId;
  final PetProfile initialPet;
  final WeightMeasurementsRepository? measurementsRepository;

  @override
  State<PetDataPage> createState() => _PetDataPageState();
}

class _PetDataPageState extends State<PetDataPage> {
  late PetProfile _pet = widget.initialPet;
  bool _portraitBusy = false;

  /// Body condition of the latest weighing that recorded one: it wins over
  /// the profile's own value, so the app shows a single corporatura.
  BodyCondition? _measuredCondition;
  WeightMeasurement? _latestWeight;
  late final _measurements = widget.measurementsRepository ?? WeightMeasurementsRepository();

  @override
  void initState() {
    super.initState();
    PetDemoStore.changes.addListener(_refresh);
    WeightMeasurementsRepository.changes.addListener(_loadMeasuredCondition);
    _loadMeasuredCondition();
  }

  @override
  void dispose() {
    PetDemoStore.changes.removeListener(_refresh);
    WeightMeasurementsRepository.changes.removeListener(_loadMeasuredCondition);
    super.dispose();
  }

  Future<void> _loadMeasuredCondition() async {
    final rows = await _measurements.load(widget.petId);
    if (!mounted) return;
    setState(() {
      _measuredCondition = latestWithBodyCondition(rows)?.bodyCondition;
      _latestWeight = latestMeasurement(rows);
    });
  }

  void _refresh() {
    final updated = PetDemoStore.instance.byId(widget.petId);
    if (!mounted || updated == null) return;
    setState(() => _pet = updated);
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<PetProfile>(
      MaterialPageRoute<PetProfile>(builder: (_) => PetEditPage(pet: _pet)),
    );
    if (!mounted || updated == null) return;
    setState(() => _pet = updated);
  }

  /// Reuse the same static portrait editor and the profile's existing identity
  /// colour. Read the latest owner-scoped profile after the route returns, so a
  /// concurrent profile edit is not overwritten by an older draft.
  Future<void> _editPortrait() async {
    if (_portraitBusy || _pet.isMemorial) return;
    setState(() => _portraitBusy = true);
    final store = PetDemoStore.instance;
    try {
      await store.ensureHydrated();
      if (!mounted) return;
      final current = store.byId(widget.petId);
      if (current == null || current.isMemorial) return;
      final color = await Navigator.of(context).push<Color>(
        MaterialPageRoute(builder: (_) => PetPortraitPage(
          species: current.species,
          breed: current.breed,
          initialColor: current.identityColor,
        )),
      );
      if (!mounted || color == null) return;
      final latest = store.byId(widget.petId);
      if (latest == null || latest.isMemorial || latest.identityColor == color) return;
      final updated = await store.upsert(latest.copyWith(identityColor: color));
      if (!mounted) return;
      setState(() => _pet = updated);
      if (store.isUnsynced(updated.id)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.petsEditUnsyncedSnack)),
        );
      }
    } finally {
      if (mounted) setState(() => _portraitBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    final t = context.l10n;
    return PetsScaffold(
      background: AppColors.surface,
      title: t.petsDataTitle,
      onBack: () => Navigator.of(context).maybePop(),
      // A pet in Ricordi: the profile is shown as it was, never edited
      // (docs/product/17_ricordi_animali.md).
      actions: [
        if (!pet.isMemorial)
          OutlineIconButton(
            key: const ValueKey('pet-data-edit'),
            tonal: true,
            tooltip: t.commonEdit,
            onPressed: _edit,
            icon: Icons.edit_outlined,
          ),
      ],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              canvasStyle: CanvasCardStyle.mint,
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pet.name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text([
                    pet.breed.trim().isNotEmpty ? pet.breedLabel : pet.speciesDisplayLabel,
                    if (pet.species != 'Pesce' && pet.sex.trim().isNotEmpty && pet.sex.trim() != sexUnknown)
                      localizedSexLabel(pet.sex),
                  ].join(' · '), style: AppTextStyles.bodySmall),
                  if (!pet.isMemorial) TextButton(
                    key: const ValueKey('pet-data-portrait'),
                    onPressed: _portraitBusy ? null : _editPortrait,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Flexible(child: Text(t.canvasPortraitTitle)), const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ]),
                  ),
                ])),
                PetRingAvatar(pet: pet, size: 92, showRing: false),
              ]),
            ),
            const SizedBox(height: 22),
            PetSection(flat: true, title: t.canvasIdentity, children: [
              ..._identityRows(context, pet),
              ..._documentRows(context, pet),
            ]),
            const SizedBox(height: AppSpacing.md),
            PetSection(flat: true, title: t.canvasHealth, children: _physicalRows(context, pet)),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  String _orNotProvided(BuildContext context, String? value) =>
      value == null || value.trim().isEmpty ? context.l10n.petsDataNotProvided : value.trim();

  List<Widget> _identityRows(BuildContext context, PetProfile pet) {
    final t = context.l10n;
    final fish = pet.species == 'Pesce';
    return [
      if (!fish)
        PetInfoRow(flat: true, 
          label: t.petsFormSexLabel,
          value: _orNotProvided(context, localizedSexLabel(pet.sex)),
        ),
      if (!pet.isAquarium)
        PetInfoRow(flat: true, 
          label: t.petsFormBirthDateLabel,
          value: _orNotProvided(context, petBirthDateDisplayLabel(pet.birthDateLabel)),
        ),
      if (speciesHasSize(pet.species))
        PetInfoRow(flat: true, 
          label: t.petsFormDogSizeLabelShort,
          value: _orNotProvided(
            context,
            (pet.dogSizeCategory ?? '').isEmpty ? null : localizedDogSizeLabel(pet.dogSizeCategory!),
          ),
        ),
      if (speciesHasCoatColor(pet.species))
        PetInfoRow(flat: true, 
          label: speciesHasCoat(pet.species, breed: pet.breed) ? t.petsFormCoatColorLabel : t.petsFormColorLabel,
          value: _orNotProvided(context, pet.coatColor),
        ),
    ];
  }

  List<Widget> _physicalRows(BuildContext context, PetProfile pet) {
    final t = context.l10n;
    final latest = _latestWeight;
    final weight = latest == null ? pet.weightLabel.trim() : formatPetWeight(latest.weightKg);
    final weightValue = _orNotProvided(
      context,
      weight.isEmpty ? null : weightLabelIn(weight, UnitSettingsStore.instance.system,
        alwaysKg: isAlwaysWeighedInKg(pet.species, pet.breed)),
    );
    final bodyCondition = _measuredCondition ?? BodyCondition.fromCode(pet.bodyCondition);
    final activity = pet.activityLevel;
    return [
      if (speciesHasWeight(pet.species))
        if (supportsWeightMonitoring(pet) && !pet.isMemorial)
          _HealthLinkRow(
            key: const ValueKey('pet-data-weight'),
            icon: Icons.show_chart_rounded,
            label: t.petsDataWeightLabel,
            value: weightValue,
            detail: latest == null ? null : formatAppDate(latest.measuredOn, 'd MMMM'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => PetsScaffold(
                title: t.petsDetailTabMonitoring,
                subtitle: pet.name,
                badge: PetRingAvatar(pet: pet, size: PetRingAvatar.headerSize),
                onBack: () => Navigator.of(context).maybePop(),
                body: MonitoringTab(pet: pet, repository: _measurements),
              ),
            )),
          )
        else
          PetInfoRow(flat: true, label: t.petsDataWeightLabel, value: weightValue),
      if (!pet.isMemorial)
        _HealthLinkRow(
          key: const ValueKey('pet-data-conditions'),
          icon: Icons.description_outlined,
          label: t.medCatCondition,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => PetConditionsPage(pet: pet),
          )),
        ),
      // Corporatura exists only for species with a published guide.
      if (supportsBodyCondition(pet))
        PetInfoRow(flat: true, 
          label: t.petsFormBodyConditionLabel,
          value: _orNotProvided(
            context,
            bodyCondition?.label,
          ),
        ),
      if (speciesHasActivity(pet.species, breed: pet.breed))
        PetInfoRow(flat: true, 
          label: t.petsFormActivityLabel,
          value: _orNotProvided(
            context,
            activity == null ? null : localizedActivityLevelLabel(activity),
          ),
        ),

    ];
  }

  // Keep the unique identifier out of the default profile overview. The owner
  // can still inspect and select the complete stored number on demand.
  Future<void> _showMicrochip(String chip) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(dialogContext.l10n.petsFormMicrochipLabel),
        content: SelectableText(
          formatMicrochip(chip),
          key: const ValueKey('pet-data-microchip-full'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.commonClose),
          ),
        ],
      ),
    );
  }

  String _maskedMicrochip(String chip) {
    final normalized = normalizeMicrochip(chip);
    return normalized.length > 4
        ? '•••• ${normalized.substring(normalized.length - 4)}'
        : '••••';
  }

  List<Widget> _documentRows(BuildContext context, PetProfile pet) {
    final t = context.l10n;
    final chip = (pet.microchipNumber ?? '').trim();
    return [
      if (speciesHasMicrochip(pet.species, breed: pet.breed))
        chip.isNotEmpty
            ? PetInfoRow(
                key: const ValueKey('pet-data-microchip'),
                flat: true,
                label: t.petsFormMicrochipLabel,
                value: _maskedMicrochip(chip),
                onTap: () => _showMicrochip(chip),
              )
            // No "mandatory, add it" nudge for a pet that passed away.
            : pet.isMemorial
            ? PetInfoRow(flat: true, label: t.petsFormMicrochipLabel, value: t.petsDataNotProvided)
            : _MissingMicrochipRow(
                dog: pet.species == 'Cane',
                onAdd: _edit,
              ),
      if (speciesHasNeutering(pet.species, breed: pet.breed))
        PetInfoRow(flat: true, 
          label: t.petsFormSterilized,
          value: switch (pet.isSterilized) {
            true => t.commonYes,
            false => t.commonNo,
            null => t.petsDataNotProvided,
          },
        ),
    ];
  }
}

/// Native health destinations; no fabricated count or date for unrecorded data.
class _HealthLinkRow extends StatelessWidget {
  const _HealthLinkRow({
    required this.icon, required this.label, required this.onTap,
    this.value, this.detail, super.key,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.secondaryStrong),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700)),
            if (value != null) Text(value!, style: AppTextStyles.bodySmall),
            if (detail != null) Text(detail!, style: AppTextStyles.caption),
          ])),
          Icon(Icons.chevron_right_rounded, color: AppColors.secondaryStrong),
        ]),
      ),
    ),
  );
}

/// No microchip on file: for a dog it is flagged (mandatory in Italy) with a
/// shortcut to add it; for any other animal it is just "not provided".
class _MissingMicrochipRow extends StatelessWidget {
  const _MissingMicrochipRow({required this.dog, required this.onAdd});

  final bool dog;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    if (!dog) {
      return PetInfoRow(flat: true, label: t.petsFormMicrochipLabel, value: t.petsDataNotProvided);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  t.petsFormMicrochipLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  t.petsDataMicrochipMissing,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(t.petsDataMicrochipMissingDogHint, style: AppTextStyles.caption),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: Text(t.petsDataAddMicrochip),
            ),
          ),
        ],
      ),
    );
  }
}