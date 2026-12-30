import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../data/legal_site_pages.dart';
import '../../data/legal_texts_remote_data_source.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

/// Shows a legal text (terms of service / privacy policy) from the public
/// consent catalog, so the wording is maintained in one place.
class LegalTextPage extends StatefulWidget {
  const LegalTextPage({
    super.key,
    required this.consentKey,
    required this.title,
    this.shareable = false,
    this.loadText,
    this.siteOnline,
    this.openSite = openLegalSitePage,
  });

  /// Shows «Leggi il testo completo» (off until the site pages are online).
  final bool? siteOnline;

  bool get _siteOnline => siteOnline ?? legalSitePageOnline(consentKey);
  final Future<bool> Function(Uri page) openSite;

  /// Reads the text; the public catalog by default. A test passes its own.
  final Future<String?> Function(String consentKey)? loadText;

  final String consentKey;
  final String title;

  /// Adds a share/download action and the "in preparazione" notice while the
  /// catalog still holds only the short consent sentence, not the full text.
  final bool shareable;

  /// Below this length the catalog entry is the short consent-checkbox
  /// sentence, not a full legal document.
  static const fullTextMinLength = 600;

  @override
  State<LegalTextPage> createState() => _LegalTextPageState();
}

class _LegalTextPageState extends State<LegalTextPage> {
  late final Future<String?> _text =
      (widget.loadText ?? LegalTextsRemoteDataSource().fetchText)(widget.consentKey);

  Future<void> _openFullText() async {
    final page = legalSitePage(widget.consentKey);
    if (page == null) return;
    final opened = await widget.openSite(page);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.authLegalReadFullTextError)));
    }
  }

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
              ),
            );
          }
          // The notice goes once the full text is on the site (the button is there).
          final preparing = widget.shareable &&
              text.length < LegalTextPage.fullTextMinLength &&
              !widget._siteOnline;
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
                  Text(
                    context.l10n.authLegalPreparingNotice,
                    style: AppTextStyles.body
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(text, style: AppTextStyles.body),
                if (widget._siteOnline && legalSitePage(widget.consentKey) != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    key: const ValueKey('legal-read-full-text'),
                    onPressed: _openFullText,
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(context.l10n.authLegalReadFullText),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
