import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/did_you_know.dart';

/// The whole note, inside the app, with where it comes from and the link to it.
Future<void> showDidYouKnowSheet(BuildContext context, DidYouKnowCard card) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => DidYouKnowSheet(card: card),
    );

/// «Fonte: ente, titolo, letta il …; fatti riassunti da Quokka» (docs/compliance/20 §23.13,
/// condition 11); for a text under an open licence, what that licence asks as well.
String didYouKnowSourceLine(AppLocalizations l10n, DidYouKnowSource source) {
  final date = formatAppDate(source.readOn, 'd MMMM y');
  if (source.kind != 'cc_by') {
    return l10n.didYouKnowSource(source.publisher, source.title, date);
  }
  return l10n.didYouKnowSourceArticle(
    source.authors.join(', '),
    '${source.year}',
    source.title,
    source.publisher,
    date,
    source.licence ?? '',
  );
}

class DidYouKnowSheet extends StatelessWidget {
  const DidYouKnowSheet({super.key, required this.card});

  final DidYouKnowCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = card.source;
    final small = AppTextStyles.bodySmall.copyWith(fontSize: 13, height: 1.4);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.didYouKnowLabel} · ${card.animalName}',
              style: small.copyWith(fontWeight: FontWeight.w700, color: AppColors.infoStrong),
            ),
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              header: true,
              child: Text(card.title, style: AppTextStyles.title.copyWith(fontSize: 20)),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(card.text, style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
            Text(
              didYouKnowSourceLine(l10n, source),
              key: const ValueKey('did-you-know-source-line'),
              style: small,
            ),
            for (final line in [source.notice, source.attribution].nonNulls) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(line, style: small),
            ],
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              key: const ValueKey('did-you-know-open-source'),
              onPressed: () => _open(source.url),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.didYouKnowOpenSource, textAlign: TextAlign.center),
            ),
            if (source.licenceUrl case final url?)
              TextButton(
                key: const ValueKey('did-you-know-open-licence'),
                onPressed: () => _open(url),
                child: Text(l10n.didYouKnowOpenLicence, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  void _open(String url) => launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
}
