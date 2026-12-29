import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/listing_content.dart';

/// Shows the notices the backend asked for, each with its own box, never
/// pre-ticked. True only when the seller ticked every box and chose to publish.
Future<bool> confirmListingContent(
  BuildContext context,
  ListingConfirmationRequiredException required,
) async {
  // The form's keyboard must not cover the moderation actions.
  FocusManager.instance.primaryFocus?.unfocus();
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    showDragHandle: false,
    backgroundColor: AppColors.background,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.large)),
    ),
    builder: (_) => ListingContentDialog(required: required),
  );
  return confirmed ?? false;
}

class ListingContentDialog extends StatefulWidget {
  const ListingContentDialog({super.key, required this.required});

  final ListingConfirmationRequiredException required;

  @override
  State<ListingContentDialog> createState() => _ListingContentDialogState();
}

class _ListingContentDialogState extends State<ListingContentDialog> {
  final Set<ListingContentNotice> _ticked = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notices = widget.required.notices;
    final allTicked = notices.every(_ticked.contains);
    // The moderation preflight is a bottom sheet, but remains an explicit
    // decision: neither tapping the scrim nor dragging can confirm it.
    // Keep every real disclosure and both equal-weight actions scrollable.
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final notice in notices) ...[
                  Semantics(
                    header: true,
                    child: Text(_title(l10n, notice), style: AppTextStyles.title),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(_body(l10n, notice), style: AppTextStyles.bodySmall),
                  if (widget.required.words[notice] case final words?) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.warningSoft,
                          borderRadius: BorderRadius.circular(AppRadii.small),
                        ),
                        child: Text(
                          l10n.marketplaceContentFoundWords(words.join(', ')),
                          style: AppTextStyles.caption.copyWith(color: AppColors.text),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  CheckboxListTile(
                    key: ValueKey('marketplace-content-${notice.wire}'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _ticked.contains(notice),
                    onChanged: (value) => setState(() {
                      if (value ?? false) {
                        _ticked.add(notice);
                      } else {
                        _ticked.remove(notice);
                      }
                    }),
                    title: Text(_confirm(l10n, notice), style: AppTextStyles.bodySmall),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                // Same weight for both, and no default/pre-ticked confirmation.
                OutlinedButton(
                  key: const ValueKey('marketplace-content-edit'),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.marketplaceContentEdit),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  key: const ValueKey('marketplace-content-publish'),
                  onPressed: allTicked ? () => Navigator.of(context).pop(true) : null,
                  child: Text(l10n.marketplaceContentPublish),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n, ListingContentNotice notice) => switch (notice) {
        ListingContentNotice.food => l10n.marketplaceContentFoodTitle,
        ListingContentNotice.activeSubstance => l10n.marketplaceContentActiveTitle,
      };

  String _body(AppLocalizations l10n, ListingContentNotice notice) => switch (notice) {
        ListingContentNotice.food => l10n.marketplaceContentFoodBody,
        ListingContentNotice.activeSubstance => l10n.marketplaceContentActiveBody,
      };

  String _confirm(AppLocalizations l10n, ListingContentNotice notice) => switch (notice) {
        ListingContentNotice.food => l10n.marketplaceContentFoodConfirm,
        ListingContentNotice.activeSubstance => l10n.marketplaceContentActiveConfirm,
      };
}
