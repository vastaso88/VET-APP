import 'package:flutter/material.dart';
import 'chat_compact_scope.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';

/// The fixed line under the writing field (docs/compliance/22 §2): an AI answers and
/// can be wrong, it does not replace the vet, the app does not handle emergencies, and
/// nobody writes about their own health (docs/compliance/08 point 57, art. 9 GDPR). The
/// only notice of the conversation (the first chat has its own screen; every answer says
/// "Generato da IA"): always there, never dismissed, and at the top of what is exported.
class ChatFixedLine extends StatelessWidget {
  const ChatFixedLine({super.key});

  @override
  Widget build(BuildContext context) {
    // With the keyboard open the line is a little smaller, never hidden and never under
    // 12 sp, on the narrowest phone too: it is an obligation.
    final compact = ChatCompactScope.of(context);
    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : AppSpacing.sm),
      child: Text(
        context.l10n.chatFixedLine,
        key: const ValueKey('chat-fixed-line'),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.secondaryText,
          fontSize: compact ? 13 : 14,
          height: compact ? 1.15 : 1.25,
        ),
      ),
    );
  }
}
