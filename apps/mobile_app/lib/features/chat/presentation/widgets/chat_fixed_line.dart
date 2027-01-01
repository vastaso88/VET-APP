import 'package:flutter/material.dart';
import 'chat_compact_scope.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/data/legal_site_pages.dart';

/// The fixed line under the writing field: an AI answers and can be wrong, with the page that
/// says the rest (it does not replace the vet, the app does not handle emergencies). The only
/// notice of the conversation, always there and never dismissed: no label under each answer
/// (owner, 31 December 2026). The first chat has its own screen, and what is exported carries
/// the whole notice (`chatExportNotice`).
class ChatFixedLine extends StatelessWidget {
  const ChatFixedLine({super.key, this.openPage = openLegalSitePage});

  final Future<bool> Function(Uri page) openPage;

  @override
  Widget build(BuildContext context) {
    // With the keyboard open the line is a little smaller, never hidden and never under
    // 12 sp, on the narrowest phone too: it is an obligation.
    final compact = ChatCompactScope.of(context);
    return Semantics(
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openPage(aiNoticeSitePage),
        child: Padding(
          padding: EdgeInsets.only(top: compact ? 0 : AppSpacing.sm),
          child: Text.rich(
            TextSpan(
              text: '${context.l10n.chatFixedLine} ',
              children: [
                TextSpan(
                  text: context.l10n.chatFixedLineMore,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ],
            ),
            key: const ValueKey('chat-fixed-line'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: compact ? 13 : 14,
              height: compact ? 1.15 : 1.25,
            ),
          ),
        ),
      ),
    );
  }
}
