import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/atoms/whole_words_text.dart';
import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_radii.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/pet_loader.dart';
import '../../pets/domain/pet_models.dart';
import '../../pets/presentation/widgets/medical_record_consent_card.dart';
import '../data/medical_records_repository.dart';
import '../domain/history_event.dart';
import '../domain/pet_condition.dart';
import '../domain/record_category.dart';
import 'history_export.dart';
import 'history_period_sheet.dart';
import 'medical_records_controller.dart';
import 'pages/medical_record_upload_page.dart';
import 'pages/pet_condition_form_page.dart';
import 'pages/pet_conditions_page.dart';
import 'pages/record_category_page.dart';
import 'pet_history_section.dart';
import 'record_category_labels.dart';
import 'record_file_actions.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';

/// The "Cartella clinica" tab of a pet: the consent switch for the chat, an
/// "Aggiungi" button and a grid with one tile per category (Visite, Esami,
/// Vaccini, Terapie, Documenti, Patologie), each with how many entries it
/// holds. A tile opens that category's list.
class PetMedicalRecordsTab extends StatefulWidget {
  const PetMedicalRecordsTab({
    required this.pet,
    required this.repository,
    super.key,
  });

  final PetProfile pet;
  final MedicalRecordsRepository repository;

  @override
  State<PetMedicalRecordsTab> createState() => _PetMedicalRecordsTabState();
}

class _PetMedicalRecordsTabState extends State<PetMedicalRecordsTab> {
  /// Records and illnesses, reloaded on every save/edit/delete anywhere in
  /// the app, so the tiles, the lists and the Storico never show old numbers.
  late final MedicalRecordsController _controller = MedicalRecordsController(
    repository: widget.repository,
    conditionsPetId: widget.pet.id,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A pet in Ricordi: everything can be read, sent and exported as PDF,
  /// nothing added or changed (docs/product/17_ricordi_animali.md). No
  /// consent card either: the chat never reads a memory's records.
  bool get _readOnly => widget.pet.isMemorial;

  void _open(Widget page) {
    unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
    );
  }

  void _openCategory(RecordCategory category) => _open(
        RecordCategoryPage(
          pet: widget.pet,
          category: category,
          repository: widget.repository,
        ),
      );

  void _openConditions() => _open(PetConditionsPage(pet: widget.pet));

  // Saving, editing or deleting anything bumps the repositories' `changes`,
  // which the controller listens to: no reload is needed when coming back.
  Future<void> _addEntry(RecordCategory category, {DateTime? day}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<MedicalRecordEntry>(
        builder: (_) => MedicalRecordUploadPage(
          petName: widget.pet.name,
          petId: widget.pet.id,
          initialCategory: category,
          initialDate: day,
        ),
      ),
    );
  }

  void _openEvent(HistoryEvent event) {
    final record = event.record;
    if (record != null) {
      unawaited(
        showRecordActions(
          context,
          record: record,
          onChanged: () => unawaited(_controller.reload()),
          readOnly: _readOnly,
        ),
      );
      return;
    }
    _open(PetConditionFormPage(pet: widget.pet, existing: event.condition));
  }

  List<MedicalRecordEntry> get _petRecords =>
      (_controller.records ?? const <MedicalRecordEntry>[])
          .where((record) => recordIsOfPet(record, widget.pet))
          .toList(growable: false);

  Future<void> _exportHistory({bool includeDocuments = false}) async {
    final period = await askHistoryPeriod(context);
    if (period == null || !mounted) return;
    await exportPetHistory(
      context,
      pet: widget.pet,
      records: _petRecords,
      conditions: _controller.conditions,
      period: period,
      includeDocuments: includeDocuments,
    );
  }

  Future<void> _addCondition({DateTime? day}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PetConditionFormPage(pet: widget.pet, initialDate: day),
      ),
    );
  }

  /// [day] is when it happened, when it was already chosen in the Storico.
  Future<void> _showAddSheet({DateTime? day}) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Text(l10n.medAddTitle, style: AppTextStyles.title),
              ),
              for (final category in RecordCategory.values)
                if (category.isOfferedFor(widget.pet.species,
                    breed: widget.pet.breed))
                  ListTile(
                    leading: Icon(category.icon, color: AppColors.secondaryStrong),
                    title: Text(category.singularLabel(l10n)),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_addEntry(category, day: day));
                    },
                  ),
              ListTile(
                leading: Icon(conditionIcon, color: AppColors.secondaryStrong),
                title: Text(l10n.medCatCondition),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(_addCondition(day: day));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSendSheet(List<MedicalRecordEntry> records) async {
    final withFiles = records.where(recordHasFile).toList(growable: false);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sheetContext.l10n.petsDetailRecordsSendTitle,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.picture_as_pdf_outlined,
                  color: AppColors.secondaryStrong,
                ),
                title: Text(sheetContext.l10n.medHistorySendAll),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(_exportHistory());
                },
              ),
              if (withFiles.isNotEmpty)
                ListTile(
                  key: const ValueKey('send-history-with-documents'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.folder_copy_outlined,
                    color: AppColors.secondaryStrong,
                  ),
                  title: Text(sheetContext.l10n.medHistorySendAllDocs),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(_exportHistory(includeDocuments: true));
                  },
                ),
              if (withFiles.isNotEmpty) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    sheetContext.l10n.medHistorySendFiles,
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
              for (final record in withFiles)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    record.category.icon,
                    color: AppColors.secondaryStrong,
                  ),
                  title: Text(
                    record.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(shareRecords(context, [record]));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildContent(context),
    );
  }

  /// «Aggiungi» and «Invia» side by side, or one under the other when a word would
  /// be cut in two.
  Widget _actions(List<MedicalRecordEntry> records) {
    final l10n = context.l10n;
    final send = OutlinedButton.icon(
      onPressed: () => _showSendSheet(records),
      icon: const Icon(Icons.ios_share_rounded, size: _actionIcon),
      label: Text(l10n.petsDetailRecordsSend),
    );
    if (_readOnly) return SizedBox(width: double.infinity, child: send);
    final add = FilledButton.icon(
      onPressed: _showAddSheet,
      icon: const Icon(Icons.add_rounded, size: _actionIcon),
      label: Text(l10n.medAddAction),
    );
    return WordsFitBuilder(
      texts: [
        (l10n.medAddAction, AppTextStyles.button),
        (l10n.petsDetailRecordsSend, AppTextStyles.button),
      ],
      // Half the line, less the margins of a button, its icon and the gap after it.
      room: (width) =>
          (width - AppSpacing.sm) / 2 - 2 * AppSpacing.xl - _actionIcon - AppSpacing.sm,
      builder: (context, fits) => fits
          ? Row(
              children: [
                Expanded(child: add),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: send),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [add, const SizedBox(height: AppSpacing.sm), send],
            ),
    );
  }

  static const _actionIcon = 18.0;

  Widget _buildContent(BuildContext context) {
    final l10n = context.l10n;
    if (_controller.recordsFailed) {
      return CenteredPageState(
        child: EmptyState.icon(
          icon: Icons.cloud_off_outlined,
          text: l10n.petsDetailRecordsLoadError,
          padding: EmptyState.insidePage,
          action: OutlinedButton(
            onPressed: () => unawaited(_controller.retry()),
            child: Text(l10n.commonRetry),
          ),
        ),
      );
    }
    if (_controller.records == null) {
      return const Center(child: PetLoader());
    }

    final records = _petRecords;
    int countOf(RecordCategory category) =>
        records.where((record) => record.category == category).length;
    final conditions = _controller.conditions;
    final tiles = <_CategoryTile>[
      // A species that is never vaccinated has no Vaccini tile, unless it
      // already has entries there (nothing saved is ever hidden).
      for (final category in RecordCategory.values)
        if (category.isOfferedFor(widget.pet.species,
                breed: widget.pet.breed) ||
            countOf(category) > 0)
          _CategoryTile(
            icon: category.icon,
            label: category.tileLabel(l10n),
            countText: l10n.medCatCount(countOf(category)),
            onTap: () => _openCategory(category),
          ),
      _CategoryTile(
        icon: conditionIcon,
        label: l10n.medCatCondition,
        countText:
            conditions == null ? '—' : l10n.medCatCount(conditions.length),
        onTap: _openConditions,
      ),
    ];

    // The consent card, the actions and the tiles scroll together: with the page of
    // the animal, or by themselves in a page of a fixed height.
    return ListView(
      shrinkWrap: true,
      primary: false,
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (!_readOnly) ...[
          MedicalRecordConsentCard(pet: widget.pet),
          const SizedBox(height: AppSpacing.md),
        ],
        _actions(records),
        const SizedBox(height: AppSpacing.md),
        // Two by two, or one under the other when a word would be cut in two.
        WordsFitBuilder(
          texts: [
            for (final tile in tiles) ...[
              (tile.label, _CategoryTile.labelStyle),
              (tile.countText, AppTextStyles.caption),
            ],
          ],
          room: (width) => (width - AppSpacing.sm) / 2 - _CategoryTile.besideWords,
          builder: (context, fits) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rows sized by their tallest tile (not a fixed ratio), so a
              // larger text size makes the tiles taller instead of overflowing.
              for (var i = 0; i < tiles.length; i += fits ? 2 : 1) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                if (!fits)
                  tiles[i]
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tiles[i]),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PetHistorySection(
          events: buildHistoryEvents(
            records: records,
            conditions: conditions ?? const <PetConditionEntry>[],
          ),
          onOpenEvent: _openEvent,
          onExport: _exportHistory,
          onAdd: _readOnly ? null : (day) => unawaited(_showAddSheet(day: day)),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  /// The sign and the margins: what a tile takes before its words.
  static const besideWords = _sign + AppSpacing.sm + 2 * AppSpacing.md;
  static const _sign = 40.0;

  static TextStyle get labelStyle =>
      AppTextStyles.bodySmall.copyWith(color: AppColors.text, fontWeight: FontWeight.w700);

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.countText,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String countText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: _sign,
            height: _sign,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Icon(icon, size: 20, color: AppColors.secondaryStrong),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
                Text(
                  countText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
