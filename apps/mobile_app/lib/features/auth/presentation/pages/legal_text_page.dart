import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../data/legal_texts_remote_data_source.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';
import '../../../../shared/widgets/app_card.dart';

/// Shows a legal text (terms of service / privacy policy) from the public
/// consent catalog, so the wording is maintained in one place.
class LegalTextPage extends StatefulWidget {
  const LegalTextPage({
    super.key,
    required this.consentKey,
    required this.title,
    this.shareable = false,
    this.loadText,
  });

  final String consentKey;
  final String title;

  /// Adds a share/download action and the "in preparazione" notice while the
  /// catalog still holds only the short consent sentence, not the full text.
  final bool shareable;

  /// Read-only text loader; production uses the existing public catalog.
  final Future<String?> Function(String consentKey)? loadText;

  /// Below this length the catalog entry is the short consent-checkbox
  /// sentence, not a full legal document.
  static const fullTextMinLength = 600;

  @override
  State<LegalTextPage> createState() => _LegalTextPageState();
}

class _LegalTextPageState extends State<LegalTextPage> {
  late Future<String?> _text =
      (widget.loadText ?? LegalTextsRemoteDataSource().fetchText)(widget.consentKey);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PageHeader(
        title: widget.title,
        actions: [
          if (widget.shareable)
            FutureBuilder<String?>(
              future: _text,
              builder: (context, snapshot) {
                final text = snapshot.data;
                final ready = text != null &&
                    text.length >= LegalTextPage.fullTextMinLength;
                return OutlineIconButton(
                  tooltip: context.l10n.authLegalShareTooltip,
                  icon: Icons.ios_share_rounded,
                  onPressed: ready
                      ? () => SharePlus.instance.share(
                            ShareParams(text: text, subject: widget.title),
                          )
                      : null,
                );
              },
            ),
        ],
      ),
      body: FutureBuilder<String?>(
        future: _text,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final text = snapshot.data;
          if (text == null || text.trim().isEmpty) {
            return CenteredPageState(
              child: EmptyState.icon(
                icon: Icons.cloud_off_outlined,
                text: context.l10n.authLegalLoadError,
                action: OutlinedButton(
                  onPressed: () => setState(() => _text =
                      (widget.loadText ?? LegalTextsRemoteDataSource().fetchText)(widget.consentKey)),
                  child: Text(context.l10n.commonRetry),
                ),
              ),
            );
          }
          final preparing =
              widget.shareable && text.length < LegalTextPage.fullTextMinLength;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (preparing) ...[
                  AppCard(
                    canvasStyle: CanvasCardStyle.mint,
                    child: Text(
                      context.l10n.authLegalPreparingNotice,
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AppCard(
                  canvasStyle: CanvasCardStyle.paper,
                  child: SelectableText.rich(legalReadingSpan(text)),
                ),
                if (Navigator.of(context).canPop()) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(context.l10n.commonBack),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Style only explicit Markdown or numbered section headings. Do not remove
/// markers, insert a summary or change anything supplied by the catalog.
/// The exact original text remains selectable and separately shareable.
TextSpan legalReadingSpan(String original) {
  final lines = original.split('\n');
  final heading = RegExp(r'^\s*(?:#{1,6}\s+\S|(?:\d+\.)+\s+\S)');
  return TextSpan(
    style: AppTextStyles.body.copyWith(height: 1.55, color: AppColors.text),
    children: [
      for (var index = 0; index < lines.length; index++)
        TextSpan(
          text: lines[index] + (index + 1 < lines.length ? '\n' : ''),
          style: heading.hasMatch(lines[index]) && lines[index].length <= 100
              ? AppTextStyles.title.copyWith(height: 1.45)
              : null,
        ),
    ],
  );
}
