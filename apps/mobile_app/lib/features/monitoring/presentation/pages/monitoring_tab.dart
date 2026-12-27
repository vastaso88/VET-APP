import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/auth/current_owner.dart';
import '../../../dog_walks/data/dog_walks_repository.dart';
import '../../../dog_walks/domain/walk_eligibility.dart';
import '../../../dog_walks/domain/walk_session.dart';
import '../../../dog_walks/presentation/walk_labels.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_format.dart';
import '../../../pets/domain/pet_details.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_sections.dart';
import '../../../settings/data/unit_settings_store.dart';
import '../../../settings/domain/unit_conversion.dart';
import '../../../settings/domain/unit_system.dart';
import '../../data/growth_reference_repository.dart';
import '../../data/weight_measurements_repository.dart';
import '../../domain/body_condition_guide.dart';
import '../../domain/growth_reference.dart';
import '../../domain/weekly_activity.dart';
import '../../domain/weight_chart.dart';
import '../../domain/weight_measurement.dart';
import '../../domain/weight_units.dart';
import '../widgets/activity_chart_view.dart';
import '../widgets/body_condition_bar.dart';
import '../widgets/body_condition_guide_dialog.dart';
import '../widgets/growth_reference_notes.dart';
import '../widgets/measurement_sheet.dart';
import '../widgets/weight_chart_view.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';

/// "Monitoraggio" tab of one pet: current weight and body condition, the
/// weight chart (a growth curve for a pet under a year), the history of
/// weighings and, for a dog, the weekly activity drawn from its saved walks.
class MonitoringTab extends StatefulWidget {
  const MonitoringTab({
    required this.pet,
    this.repository,
    this.walksRepository,
    this.growthRepository,
    this.now,
    super.key,
  });

  final PetProfile pet;
  final WeightMeasurementsRepository? repository;
  final DogWalksRepository? walksRepository;
  final GrowthReferenceRepository? growthRepository;

  /// Today, for tests.
  final DateTime Function()? now;

  @override
  State<MonitoringTab> createState() => _MonitoringTabState();
}

class _MonitoringTabState extends State<MonitoringTab> {
  late final WeightMeasurementsRepository _repository =
      widget.repository ?? WeightMeasurementsRepository();
  late final DogWalksRepository _walksRepository =
      widget.walksRepository ?? DogWalksRepository();

  late final GrowthReferenceRepository _growthRepository =
      widget.growthRepository ?? GrowthReferenceRepository();

  GrowthBands? _bands;

  /// The expected adult size class the owner chose for this dog.
  AdultSizeClass? _chosenSizeClass;

  List<WeightMeasurement>? _measurements;
  List<WeeklyActivity>? _activity;
  ActivityMetric _metric = ActivityMetric.distance;
  int _loadToken = 0;

  late final Listenable _reloadTriggers = Listenable.merge([
    WeightMeasurementsRepository.changes,
    DogWalksRepository.changes,
  ]);

  bool get _showsActivity => isDogSpecies(widget.pet.species);
  DateTime get _now => widget.now?.call() ?? DateTime.now();

  /// The pet as it is now (its birth date may have been edited meanwhile).
  PetProfile get _pet =>
      PetDemoStore.instance.byId(widget.pet.id) ?? widget.pet;

  @override
  void initState() {
    super.initState();
    _reloadTriggers.addListener(_load);
    unawaited(_load());
  }

  @override
  void dispose() {
    _reloadTriggers.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final token = ++_loadToken;
    // The four reads do not depend on each other: started together they cost
    // the slowest one, not their sum (they used to run one after another).
    final (loaded, walks, bands, sizeClass) = await (
      _repository.load(widget.pet.id),
      _showsActivity
          ? _walksRepository
              .loadWalkSummaries(resolveCurrentOwnerId())
              .then<List<WalkSession>?>((walks) => walks)
          : Future<List<WalkSession>?>.value(),
      _growthRepository.loadBands(),
      _growthRepository.loadSizeClass(widget.pet.id),
    ).wait;

    var measurements = loaded;
    if (!supportsBodyCondition(_pet)) {
      // No published guide for this species: no body condition, whatever an
      // older version of the app stored.
      measurements = [
        for (final m in measurements)
          m.bodyCondition == null ? m : m.copyWith(clearBodyCondition: true),
      ];
    }
    final activity = walks == null
        ? null
        : aggregateWeeklyActivity(
            walks.where((walk) => walk.petId == widget.pet.id),
            now: _now,
          );
    if (!mounted || token != _loadToken) return;
    setState(() {
      _measurements = measurements;
      _activity = activity;
      _bands = bands;
      _chosenSizeClass = sizeClass;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addMeasurement() async {
    final draft = await showMeasurementSheet(
      context,
      pet: _pet,
      system: UnitSettingsStore.instance.system,
      now: _now,
    );
    if (draft == null || !mounted) return;
    final saved = await _repository.add(
      _repository.create(
        petId: widget.pet.id,
        measuredOn: draft.measuredOn,
        weightKg: draft.weightKg,
        bodyCondition: draft.bodyCondition,
        note: draft.note,
      ),
    );
    if (!saved && mounted) _showMessage(context.l10n.monitoringSaveFailed);
  }

  Future<void> _editMeasurement(WeightMeasurement measurement) async {
    final draft = await showMeasurementSheet(
      context,
      pet: _pet,
      system: UnitSettingsStore.instance.system,
      initial: measurement,
      now: _now,
    );
    if (draft == null || !mounted) return;
    final saved = await _repository.update(
      measurement.copyWith(
        measuredOn: draft.measuredOn,
        weightKg: draft.weightKg,
        bodyCondition: draft.bodyCondition,
        clearBodyCondition: draft.bodyCondition == null,
        note: draft.note,
      ),
    );
    if (!saved && mounted) _showMessage(context.l10n.monitoringSaveFailed);
  }

  /// "Valuta la corporatura" from the weight card: the guide, then the level
  /// goes on today's weighing (or on a new one, with the latest weight).
  Future<void> _assessBodyCondition() async {
    final guide = bodyConditionGuideFor(_pet);
    final measurements = _measurements;
    final latest = measurements == null ? null : latestMeasurement(measurements);
    if (guide == null || latest == null) return;
    final withCondition = latestWithBodyCondition(measurements!);
    final choice = await showBodyConditionGuide(
      context,
      kind: guide,
      petName: _pet.name,
      current: withCondition?.bodyCondition,
    );
    if (choice == null || !mounted) return;
    final level = choice.condition;
    final now = _now;
    final today = DateTime(now.year, now.month, now.day);
    bool saved;
    if (level == null) {
      if (withCondition == null) return;
      saved = await _repository
          .update(withCondition.copyWith(clearBodyCondition: true));
    } else if (latest.measuredOn == today) {
      saved = await _repository.update(latest.copyWith(bodyCondition: level));
    } else {
      saved = await _repository.add(
        _repository.create(
          petId: widget.pet.id,
          measuredOn: today,
          weightKg: latest.weightKg,
          bodyCondition: level,
        ),
      );
    }
    if (!saved && mounted) _showMessage(context.l10n.monitoringSaveFailed);
  }

  Future<void> _chooseSizeClass() async {
    final pet = _pet;
    final choice = await showAdultSizeSheet(
      context,
      petName: pet.name,
      system: UnitSettingsStore.instance.system,
      current: _sizeClassOf(pet),
    );
    if (choice == null || !mounted) return;
    await _growthRepository.saveSizeClass(pet.id, choice.sizeClass);
    if (mounted) setState(() => _chosenSizeClass = choice.sizeClass);
  }

  /// The adult size class of a dog: the owner's choice, else the one a "Toy"
  /// size implies, else unknown.
  AdultSizeClass? _sizeClassOf(PetProfile pet) =>
      _chosenSizeClass ?? AdultSizeClass.impliedBy(pet.dogSizeCategory);

  Future<void> _deleteMeasurement(WeightMeasurement measurement) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.large)),
        title: Text(l10n.monitoringDeleteTitle),
        content: Text(
          l10n.monitoringDeleteMessage(
              formatAppDate(measurement.measuredOn, 'd MMM y')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await _repository.delete(measurement);
    if (!deleted && mounted) _showMessage(context.l10n.monitoringDeleteFailed);
  }

  @override
  Widget build(BuildContext context) {
    if (_measurements == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListenableBuilder(
      listenable: UnitSettingsStore.instance,
      builder: (context, _) =>
          _buildBody(context, _pet, UnitSettingsStore.instance.system),
    );
  }

  Widget _buildBody(BuildContext context, PetProfile pet, UnitSystem system) {
    final measurements = _measurements!;
    final birthDate = parsePetBirthDateLabel(pet.birthDateLabel);
    final reference = _bands?.forPet(
      pet,
      birthDate: birthDate,
      now: _now,
      sizeClass: _sizeClassOf(pet),
    );
    // A young dog may be given bands by choosing its expected adult weight.
    final canChooseSize = _bands != null &&
        isDogSpecies(pet.species) &&
        birthDate != null &&
        isGrowthCurvePet(birthDate, _now, months: puppyBandsMonths);
    final chart = buildWeightChart(
      measurements: measurements,
      birthDate: birthDate,
      now: _now,
      system: system,
      reference: reference,
      alwaysKg: isAlwaysWeighedInKg(pet.species, pet.breed),
    );
    final byAge = chart?.mode == WeightChartMode.byAge;
    final l10n = context.l10n;

    final addButton = FilledButton.icon(
      key: const ValueKey('monitoring-add'),
      onPressed: _addMeasurement,
      icon: const Icon(Icons.add_rounded, size: 20),
      label: Text(l10n.monitoringAddMeasurement),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (measurements.isEmpty) ...[
          addButton,
          const SizedBox(height: AppSpacing.md),
        ],
        _CurrentWeightCard(
          pet: pet,
          measurements: measurements,
          system: system,
          chart: chart,
        ),
        if (measurements.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          addButton,
          if (supportsBodyCondition(pet)) ...[
            const SizedBox(height: AppSpacing.md),
            _CurrentConditionCard(measurements: measurements, onAssess: _assessBodyCondition),
          ],
        ],
        if (chart != null) ...[
          const SizedBox(height: AppSpacing.md),
          PetSection(
            title: byAge
                ? l10n.monitoringChartTitleGrowth
                : l10n.monitoringChartTitleWeight,
            subtitle: byAge
                ? (reference != null
                    ? l10n.monitoringChartGrowthHintReference(pet.name)
                    : l10n.monitoringChartGrowthHint(pet.name))
                : null,
            children: [
              WeightChartView(
                  key: const ValueKey('weight-chart'),
                  data: chart,
                  system: system),
              GrowthReferenceNotes(
                petName: pet.name,
                system: system,
                reference: reference,
                sizeClass: _sizeClassOf(pet),
                canChooseSize: canChooseSize,
                onChooseSize: _chooseSizeClass,
              ),
              if (chart.points.length == 1) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.monitoringChartSinglePoint,
                    style: AppTextStyles.bodySmall),
              ],
            ],
          ),
        ],
        if (_showsActivity) ...[
          const SizedBox(height: AppSpacing.md),
          _ActivityCard(
            pet: pet,
            weeks: _activity,
            metric: _metric,
            system: system,
            onMetric: (metric) => setState(() => _metric = metric),
          ),
        ],
        if (measurements.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          PetSection(
            title: l10n.monitoringHistoryTitle,
            children: [
              for (final measurement in sortedByDate(measurements).reversed)
                _HistoryRow(
                  measurement: measurement,
                  system: system,
                  alwaysKg: isAlwaysWeighedInKg(pet.species, pet.breed),
                  onEdit: () => _editMeasurement(measurement),
                  onDelete: () => _deleteMeasurement(measurement),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The latest weight with its date, how much it changed, and the body
/// condition bar.
class _CurrentWeightCard extends StatelessWidget {
  const _CurrentWeightCard({
    required this.pet,
    required this.measurements,
    required this.system,
    this.chart,
  });

  final WeightChartData? chart;
  final PetProfile pet;
  final List<WeightMeasurement> measurements;
  final UnitSystem system;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latest = latestMeasurement(measurements);
    final change = weightChangeKg(measurements);
    final sorted = sortedByDate(measurements);
    final alwaysKg = isAlwaysWeighedInKg(pet.species, pet.breed);

    // Nothing weighed yet: the app's one empty state, with the animal's face.
    if (latest == null) {
      return EmptyState.figure(
        figure: PetRingAvatar(pet: pet, size: 64),
        title: l10n.monitoringEmptyTitle,
        text: l10n.monitoringEmptyBody(pet.name),
        padding: EdgeInsets.zero,
      );
    }

    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.monitoringCurrentWeight, style: AppTextStyles.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Text(formatMeasuredWeight(latest.weightKg, system, alwaysKg: alwaysKg), key: const ValueKey('current-weight'), style: AppTextStyles.display),
                  ])),
                  const SizedBox(width: 8),
                  const CanvasArtwork(CanvasArt.scale, size: 62),
                ]),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.monitoringMeasuredOn(
                      formatAppDate(latest.measuredOn, 'd MMM y')),
                  style: AppTextStyles.bodySmall,
                ),
                if (change != null && change != 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      l10n.monitoringChangeSince(
                        formatWeightChange(change, system, alwaysKg: alwaysKg),
                        formatAppDate(
                            sorted[sorted.length - 2].measuredOn, 'd MMM'),
                      ),
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                if (chart case final preview? when preview.mode == WeightChartMode.overTime && preview.points.length > 1) ...[
                  const SizedBox(height: AppSpacing.md),
                  ExcludeSemantics(child: SizedBox(
                    key: const ValueKey('weight-trend-preview'),
                    height: 74,
                    width: double.infinity,
                    child: CustomPaint(painter: _WeightTrendPreview(preview, AppColors.primary)),
                  )),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(formatAppDate(sorted.first.measuredOn, 'd MMM'), style: AppTextStyles.caption)),
                    Flexible(child: Text(formatAppDate(sorted.last.measuredOn, 'd MMM'), textAlign: TextAlign.end, style: AppTextStyles.caption)),
                  ]),
                ],
              ],
            ),
    );
  }
}

/// Separate real body-condition panel; keep body condition and date independent
/// of the decorative weight trend. The guide and existing save flow are unchanged.
class _CurrentConditionCard extends StatelessWidget {
  const _CurrentConditionCard({required this.measurements, required this.onAssess});
  final List<WeightMeasurement> measurements;
  final VoidCallback onAssess;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final withCondition = latestWithBodyCondition(measurements);
    return AppCard(
      canvasStyle: CanvasCardStyle.mint,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(l10n.monitoringBcsTitle.toUpperCase(),
                            style: AppTextStyles.caption),
                      ),
                      if (withCondition != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            '${withCondition.bodyCondition!.score}/5 · ${withCondition.bodyCondition!.label}',
                            key: const ValueKey('current-bcs'),
                            textAlign: TextAlign.end,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  BodyConditionBar(selected: withCondition?.bodyCondition),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    withCondition == null
                        ? l10n.monitoringBcsNone
                        : l10n.monitoringBcsAsOf(
                            formatAppDate(withCondition.measuredOn, 'd MMM y')),
                    style: AppTextStyles.caption
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    key: const ValueKey('monitoring-assess-bcs'),
                    onPressed: onAssess,
                    icon: const Icon(Icons.straighten_rounded, size: 18),
                    label: Text(l10n.monitoringBcsAssess),
                  ),

      ]),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.measurement,
    required this.system,
    required this.alwaysKg,
    required this.onEdit,
    required this.onDelete,
  });

  final WeightMeasurement measurement;
  final UnitSystem system;
  final bool alwaysKg;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final condition = measurement.bodyCondition;
    final detail = [
      if (condition != null) '${condition.score}/5 · ${condition.label}',
      if (measurement.note.isNotEmpty) measurement.note,
    ].join('\n');

    // The whole row opens the correction (a wrong weighing is fixed by tapping
    // it); the menu keeps "Modifica" and "Elimina" in plain sight.
    return InkWell(
      key: ValueKey('history-row-${measurement.id}'),
      onTap: onEdit,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Text(
                  formatAppDate(measurement.measuredOn, 'd'),
                  style: AppTextStyles.title.copyWith(fontSize: 18),
                ),
                Text(
                  formatAppDate(measurement.measuredOn, 'MMM').toUpperCase(),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (condition != null)
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        decoration: BoxDecoration(
                            color: condition.color, shape: BoxShape.circle),
                      ),
                    Flexible(
                      child: Text(
                        formatMeasuredWeight(measurement.weightKg, system, alwaysKg: alwaysKg),
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (detail.isNotEmpty)
                  Text(detail, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          PopupMenuButton<bool>(
            key: ValueKey('history-menu-${measurement.id}'),
            icon: Icon(Icons.more_vert_rounded,
                size: 20, color: AppColors.mutedText),
            onSelected: (edit) => edit ? onEdit() : onDelete(),
            itemBuilder: (context) => [
              PopupMenuItem(value: true, child: Text(context.l10n.commonEdit)),
              PopupMenuItem(
                  value: false, child: Text(context.l10n.commonDelete)),
            ],
          ),
        ],
      ),
    ),
    );
  }
}

/// Weekly walks of the last three months, as distance or as time.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.pet,
    required this.weeks,
    required this.metric,
    required this.system,
    required this.onMetric,
  });

  final PetProfile pet;

  /// Null while the walks are still loading.
  final List<WeeklyActivity>? weeks;
  final ActivityMetric metric;
  final UnitSystem system;
  final ValueChanged<ActivityMetric> onMetric;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weeks = this.weeks;
    return PetSection(
      title: l10n.monitoringActivityTitle,
      subtitle: l10n.monitoringActivitySubtitle(pet.name),
      children: [
        if (weeks == null)
          const Center(child: CircularProgressIndicator())
        else if (hasNoActivity(weeks))
          Text(
            l10n.monitoringActivityEmpty(pet.name),
            key: const ValueKey('activity-empty'),
            style: AppTextStyles.bodySmall,
          )
        else ...[
          SegmentedButton<ActivityMetric>(
            key: const ValueKey('activity-metric'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ActivityMetric.distance,
                label: Text(l10n.monitoringActivityDistance),
              ),
              ButtonSegment(
                  value: ActivityMetric.time,
                  label: Text(l10n.monitoringActivityTime)),
            ],
            selected: {metric},
            onSelectionChanged: (selection) => onMetric(selection.first),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            canvasStyle: CanvasCardStyle.mint,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric == ActivityMetric.distance
                    ? formatDistanceIn(weeks.last.distanceMeters, system)
                    : walkDurationLabel(weeks.last.durationSeconds),
                  key: const ValueKey('activity-current-week'),
                  style: AppTextStyles.display,
                ),
                Text(l10n.monitoringActivityWeekOf(formatAppDate(weeks.last.weekStart, 'd MMM')),
                  style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.sm),
                ActivityChartView(
                  key: const ValueKey('activity-chart'),
                  weeks: weeks,
                  metric: metric,
                  system: system,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.monitoringActivityPeriodTotal, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          _ActivityTotals(weeks: weeks, system: system),
        ],
      ],
    );
  }
}

class _ActivityTotals extends StatelessWidget {
  const _ActivityTotals({required this.weeks, required this.system});

  final List<WeeklyActivity> weeks;
  final UnitSystem system;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final walks = weeks.fold<int>(0, (sum, week) => sum + week.walkCount);
    final meters =
        weeks.fold<double>(0, (sum, week) => sum + week.distanceMeters);
    final seconds =
        weeks.fold<int>(0, (sum, week) => sum + week.durationSeconds);

    Widget tile(String label, String value) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );

    return Row(
      key: const ValueKey('activity-totals'),
      children: [
        tile(l10n.monitoringActivityStatWalks, '$walks'),
        tile(l10n.monitoringActivityDistance, formatDistanceIn(meters, system)),
        tile(l10n.monitoringActivityTime, walkDurationLabel(seconds)),
      ],
    );
  }
}


/// A compact preview of the same real adult-weight points in the detailed chart.
/// Uses its actual time and weight domains (including padding), never inferred
/// or interpolated trend data. The accessible full history remains below.
class _WeightTrendPreview extends CustomPainter {
  const _WeightTrendPreview(this.data, this.ink);
  final WeightChartData data;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final xSpan = data.maxX - data.minX;
    final ySpan = data.maxY - data.minY;
    if (size.width <= 8 || size.height <= 8 || xSpan <= 0 || ySpan <= 0) {
      return;
    }
    final rect = (Offset.zero & size).deflate(4);
    final points = [
      for (final p in data.points)
        Offset(
          rect.left + rect.width * ((p.x - data.minX) / xSpan),
          rect.bottom - rect.height * ((p.y - data.minY) / ySpan),
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final area = Path.from(path)
      ..lineTo(points.last.dx, rect.bottom)
      ..lineTo(points.first.dx, rect.bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = ink.withValues(alpha: .13));
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in points) {
      canvas.drawCircle(p, 2.6, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_WeightTrendPreview oldDelegate) =>
      data != oldDelegate.data || ink != oldDelegate.ink;
}
