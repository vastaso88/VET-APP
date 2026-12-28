import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/launch/route_restoration.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/files/attachment_media_type.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../pets/domain/pet_models.dart';
import '../../data/medical_records_repository.dart';
import '../../domain/record_category.dart';
import '../medical_records_controller.dart';
import '../record_category_labels.dart';
import '../record_file_actions.dart';
import 'medical_record_upload_page.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';

/// The entries of one category (e.g. all the visits) of a pet, newest event
/// first, with "Aggiungi" and the same actions as before on each entry: open,
/// send, rename, delete (plus editing its details). A long press selects
/// entries to send together.
class RecordCategoryPage extends StatefulWidget {
  const RecordCategoryPage({
    required this.pet,
    required this.category,
    required this.repository,
    super.key,
  });

  final PetProfile pet;
  final RecordCategory category;
  final MedicalRecordsRepository repository;

  @override
  State<RecordCategoryPage> createState() => _RecordCategoryPageState();
}

class _RecordCategoryPageState extends State<RecordCategoryPage> {
  /// Reloads by itself on every save/edit/delete, so an entry added from
  /// here (or from the tab behind) shows up at once.
  late final MedicalRecordsController _controller = MedicalRecordsController(
    repository: widget.repository,
  );

  /// Entries picked for a group share. A non-empty set means selection mode:
  /// taps toggle instead of opening the actions sheet.
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    await Navigator.of(context).push(
      MaterialPageRoute<MedicalRecordEntry>(
        builder: (_) => MedicalRecordUploadPage(
          petName: widget.pet.name,
          petId: widget.pet.id,
          initialCategory: widget.category,
        ),
      ),
    );
  }

  /// A pet in Ricordi: entries can be opened, sent and exported, never
  /// added, changed or deleted here (docs/product/17_ricordi_animali.md).
  bool get _readOnly => widget.pet.isMemorial;

  void _onTap(MedicalRecordEntry record) {
    if (_selectedIds.isNotEmpty) {
      _toggleSelected(record);
      return;
    }
    showRecordActions(
      context,
      record: record,
      onChanged: () => unawaited(_controller.reload()),
      readOnly: _readOnly,
    );
  }

  void _toggleSelected(MedicalRecordEntry record) {
    setState(() {
      if (!_selectedIds.remove(record.id)) _selectedIds.add(record.id);
    });
  }

  // Remembered while open, so it can be reopened after a restart (restoration).
  @override
  Widget build(BuildContext context) {
    return RestorationMarker(
      kind: 'record_category',
      args: () => {'petId': widget.pet.id, 'category': widget.category.key},
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final l10n = context.l10n;
    final category = widget.category;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final records =
            (_controller.records ?? const <MedicalRecordEntry>[])
                .where(
                  (record) =>
                      recordIsOfPet(record, widget.pet) &&
                      record.category == category,
                )
                .toList()
              ..sort((a, b) => b.sortDate.compareTo(a.sortDate));

        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: PageHeader(title: category.tileLabel(l10n), actions: [
            if (!_readOnly && records.isNotEmpty)
              OutlineIconButton(
                tonal: true,
                tooltip: l10n.medAddAction,
                icon: Icons.add_rounded,
                onPressed: _add,
              ),
          ]),
          // Keep the original sole floating action for an empty category.
          floatingActionButton: _readOnly || records.isNotEmpty
              ? null
              : FloatingActionButton.extended(
                  key: const ValueKey('record-category-add'),
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.medAddAction),
                ),
          body: SafeArea(
            child: Builder(builder: (context) {
              if (_controller.records == null && !_controller.recordsFailed) {
              return const Center(child: PetLoader());
            }
            if (_controller.recordsFailed) {
              return CenteredPageState(
                child: EmptyState.icon(
                  icon: Icons.cloud_off_outlined,
                  text: l10n.petsDetailRecordsLoadError,
                  action: OutlinedButton(
                    onPressed: () => unawaited(_controller.retry()),
                    child: Text(l10n.commonRetry),
                  ),
                ),
              );
            }

            if (records.isEmpty) {
              return CenteredPageState(
                child: EmptyState.icon(
                  icon: category.icon,
                  title: category.emptyTitle(l10n),
                  text: category.emptyBody(l10n, widget.pet.name),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  '${widget.pet.name} · ${l10n.medCatCount(records.length)}',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_selectedIds.isNotEmpty) ...[
                  _SelectionBar(
                    count: _selectedIds.length,
                    onCancel: () => setState(_selectedIds.clear),
                    onSend: () => shareRecords(
                      context,
                      records
                          .where((r) => _selectedIds.contains(r.id))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                for (final record in records) ...[
                  _EntryRow(
                    record: record,
                    selected: _selectedIds.contains(record.id),
                    onTap: () => _onTap(record),
                    onLongPress: () => _toggleSelected(record),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (!_readOnly)
                  FilledButton.tonalIcon(
                    key: const ValueKey('record-category-add'),
                    onPressed: _add,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primarySoft, foregroundColor: AppColors.primary),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.medicalUploadAction),
                  ),
              ],
            );
            }),
          ),
        );
      },
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.record,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final MedicalRecordEntry record;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtype = record.subtype;
    // Upload stores extension and size in subtitle. Do not claim a file
    // format (or availability) from a free-form document title.
    final format = RegExp(
      r'^(PDF|JPG|JPEG|PNG|WEBP)\s+(?:·|-)\s',
      caseSensitive: false,
    ).firstMatch(record.subtitle.trim())?.group(1)?.toUpperCase();
    final subtitle = [
      formatAppDate(record.sortDate, 'd MMM y'),
      if (subtype != null) recordSubtypeLabel(l10n, subtype),
      if (format != null) format,
    ].join(' · ');
    // Only a proposal, shown for a plain document whose title says more.
    final suggestion = record.category == RecordCategory.document
        ? suggestCategoryFromTitle(record.title)
        : null;

    return AppCard(
      canvasStyle: CanvasCardStyle.row,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Icon(
              selected
                  ? Icons.check_circle_rounded
                  : format == 'PDF' || (format == null && isPdfFileName(record.title))
                  ? Icons.picture_as_pdf_outlined
                  : format != null
                  ? Icons.image_outlined
                  : record.category.icon,
              size: 17,
              color: AppColors.secondaryStrong,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(subtitle, key: ValueKey('record-category-meta-${record.id}'),
                  style: AppTextStyles.caption),
                if (suggestion != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      l10n.medSuggestPill(suggestion.singularLabel(l10n)),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.mutedText,
          ),
        ],
      ),
    );
  }
}

/// Shown while entries are selected for a group share.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onCancel,
    required this.onSend,
  });

  final int count;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondarySoft,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.petsDetailSelectedCount(count),
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onCancel,
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton.icon(
            onPressed: onSend,
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(context.l10n.petsDetailRecordsSend),
          ),
        ],
      ),
    );
  }
}
