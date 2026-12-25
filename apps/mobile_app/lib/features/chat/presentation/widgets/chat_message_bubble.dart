import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/atoms/ai_disclosure_badge.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/chat_models.dart';
import '../../../settings/data/layout_settings_store.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    this.onLongPress,
    this.onNotHelpful,
  });

  final ChatMessage message;

  /// «Non mi ha aiutato» under a health answer: true when the signal reached
  /// the backend. Null where the button must not appear.
  final Future<bool> Function()? onNotHelpful;

  /// Opens the message's actions (on the owner's own messages: "Modifica").
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    if (message.isLimitNotice) return ChatLimitNotice(message: message);
    return ListenableBuilder(
      listenable: LayoutSettingsStore.instance,
      builder: (context, _) => _build(context, LayoutSettingsStore.instance.settings.chatTextSize),
    );
  }

  Widget _build(BuildContext context, ChatTextSize textSize) {
    final bodyStyle = AppTextStyles.bodySmall.copyWith(
      fontSize: (AppTextStyles.bodySmall.fontSize ?? 14) * textSize.scale,
    );
    final isUser = message.author == ChatMessageAuthor.user;
    final backgroundColor = isUser ? AppColors.primary : AppColors.secondarySoft;
    final foregroundColor = isUser ? AppColors.onPrimary : AppColors.text;
    final showAiDisclosure = !isUser && message.aiGenerated;

    final sender = isUser ? context.l10n.chatSenderYou : context.l10n.chatSenderAssistant;
    final bubble = Row(
      mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isUser)
          // Room on the other side: whose turn it is shows without reading.
          const SizedBox(width: AppSpacing.xxxl)
        else if (MediaQuery.sizeOf(context).width >= 350) ...[
          const _QuokkaSpeaks(),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          // The reader says who is speaking before the text.
          child: Semantics(
            label: sender,
            container: true,
            child: GestureDetector(
            onLongPress: onLongPress,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppRadii.xl).copyWith(
                  topLeft: isUser ? null : _corner,
                  bottomRight: isUser ? _corner : null,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.attachmentImageBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                      child: Image.memory(
                        message.attachmentImageBytes!,
                        width: 160,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  isUser
                      ? Text(
                          message.text,
                          style: bodyStyle.copyWith(
                            color: foregroundColor,
                          ),
                        )
                      : _MarkdownLiteText(
                          text: message.text,
                          style: bodyStyle.copyWith(
                            color: foregroundColor,
                          ),
                        ),
                  // A reply says only that an AI wrote it: no date, no time (owner decision
                  // of 25 November 2026).
                  if (showAiDisclosure) ...[
                    const SizedBox(height: AppSpacing.xs),
                    const AiDisclosureBadge(),
                  ],
                  if (isUser) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.timeLabel,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.onPrimary.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                          size: 14,
                          color: AppColors.onPrimary.withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            ),
          ),
        ),
      ],
    );

    if (!message.canReportNotHelpful || (onNotHelpful == null && !message.notHelpful)) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bubble,
        NotHelpfulFeedback(message: message, onNotHelpful: onNotHelpful),
      ],
    );
  }
}

/// The corner towards who speaks.
const _corner = Radius.circular(8);

/// The quokka beside its answers: a picture, the sender is said by the bubble.
class _QuokkaSpeaks extends StatelessWidget {
  const _QuokkaSpeaks();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: CircleAvatar(
          radius: 20,
          backgroundColor: AppBandColors.lagoon,
          child: QuokkaFace(width: 28),
        ),
      );
}

/// The server's daily-limit message (`user_limit_reached`): a calm notice
/// across the thread, not an answer bubble. No sender «Assistente», no AI mark:
/// nobody answered. The text is the server's own (it says when and where the
/// owner can go on).
class ChatLimitNotice extends StatelessWidget {
  const ChatLimitNotice({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LayoutSettingsStore.instance,
      builder: (context, _) {
        final scale = LayoutSettingsStore.instance.settings.chatTextSize.scale;
        return Semantics(
          key: ValueKey('chat-limit-notice-${message.id}'),
          label: context.l10n.chatLimitNoticeLabel,
          container: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.infoSoft,
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule_rounded, size: 20, color: AppColors.infoStrong),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message.text,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.text,
                      fontSize: (AppTextStyles.bodySmall.fontSize ?? 14) * scale,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Under a health answer: a quiet «Non mi ha aiutato». After the tap the
/// button gives way, for 5 seconds with «Annulla» beside it, to a short note that invites the owner to say what was
/// missing; the owner then writes it as a normal message (this does not add a
/// message and does not use up a question). If the signal cannot be sent the
/// button stays and a short error appears.
class NotHelpfulFeedback extends StatefulWidget {
  const NotHelpfulFeedback({super.key, required this.message, required this.onNotHelpful});

  final ChatMessage message;
  final Future<bool> Function()? onNotHelpful;

  @override
  State<NotHelpfulFeedback> createState() => _NotHelpfulFeedbackState();
}

class _NotHelpfulFeedbackState extends State<NotHelpfulFeedback> {
  /// How long «Annulla» stays before the signal leaves.
  static const undoWindow = Duration(seconds: 5);

  bool _sending = false;
  bool _failed = false;
  bool _sent = false;
  Timer? _pending;

  /// A tap waits [undoWindow] with «Annulla» on screen; the signal leaves only after it.
  void _tap() {
    if (widget.onNotHelpful == null || _sending || _pending != null) return;
    setState(() {
      _failed = false;
      _pending = Timer(undoWindow, _send);
    });
  }

  void _undo() {
    _pending?.cancel();
    setState(() => _pending = null);
  }

  Future<void> _send() async {
    _pending = null;
    final send = widget.onNotHelpful;
    if (send == null || _sending) return;
    if (mounted) {
      setState(() {
        _sending = true;
        _failed = false;
      });
    }
    final ok = await send();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failed = !ok;
      _sent = ok;
    });
  }

  @override
  void dispose() {
    // Leaving the chat inside the window is not an «Annulla»: the signal still leaves.
    final send = widget.onNotHelpful;
    if (_pending != null && send != null) {
      _pending!.cancel();
      unawaited(send());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pending = _pending != null || _sending;
    if (widget.message.notHelpful || _sent || pending) {
      final note = Semantics(
        liveRegion: true,
        child: Text(
          l10n.chatNotHelpfulRetry,
          key: ValueKey('chat-not-helpful-note-${widget.message.id}'),
          style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
        ),
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, 0),
        child: _pending == null
            ? note
            : Row(
                children: [
                  Expanded(child: note),
                  TextButton(
                    key: ValueKey('chat-not-helpful-undo-${widget.message.id}'),
                    onPressed: _undo,
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    child: Text(l10n.commonCancel),
                  ),
                ],
              ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              label: l10n.chatNotHelpfulButton,
              hint: l10n.chatNotHelpfulSemantics,
              excludeSemantics: true,
              onTap: _tap,
              child: TextButton.icon(
                key: ValueKey('chat-not-helpful-${widget.message.id}'),
                onPressed: _tap,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: AppColors.secondaryText,
                  textStyle: AppTextStyles.caption,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                ),
                icon: const Icon(Icons.thumb_down_alt_outlined, size: 16),
                label: Text(l10n.chatNotHelpfulButton),
              ),
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.chatNotHelpfulFailed,
                    key: ValueKey('chat-not-helpful-error-${widget.message.id}'),
                    style: AppTextStyles.caption.copyWith(color: AppColors.danger),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Minimal Markdown renderer for assistant replies: bold (`**text**`) and
/// bullet lines (`* `/`- `) are the only Markdown a real LLM reply tends to
/// use, so this covers just that instead of pulling in a full Markdown
/// package and remapping its own styles onto ours.
class _MarkdownLiteText extends StatelessWidget {
  const _MarkdownLiteText({required this.text, required this.style});

  final String text;
  final TextStyle style;

  static final _boldPattern = RegExp(r'\*\*(.+?)\*\*');
  static final _bulletPattern = RegExp(r'^[*-]\s+(.*)');
  static final _numberedPattern = RegExp(r'^(\d{1,2})[.)]\s+(.*)');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final line in text.split('\n')) _buildLine(line)],
    );
  }

  Widget _buildLine(String line) {
    if (line.trim().isEmpty) {
      return const SizedBox(height: AppSpacing.xs);
    }

    final bulletMatch = _bulletPattern.firstMatch(line);
    if (bulletMatch != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: style),
            Expanded(child: _richText(bulletMatch.group(1)!)),
          ],
        ),
      );
    }

    // "1. Do this": the number is its own column and the lines that wrap stay
    // under the text, not under the number; a little air between the steps.
    final numberedMatch = _numberedPattern.firstMatch(line);
    if (numberedMatch != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The column widens with the text: a number of two digits stays on a line.
            Container(
              constraints: const BoxConstraints(minWidth: 26),
              padding: const EdgeInsetsDirectional.only(end: 2),
              child: Text(
                '${numberedMatch.group(1)}.',
                style: style.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(child: _richText(numberedMatch.group(2)!)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: _richText(line),
    );
  }

  Widget _richText(String line) {
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _boldPattern.allMatches(line)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: line.substring(cursor, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ));
      cursor = match.end;
    }
    if (cursor < line.length) {
      spans.add(TextSpan(text: line.substring(cursor)));
    }
    // Text.rich, not RichText: only the first follows the phone's text size.
    return Text.rich(TextSpan(children: spans), style: style);
  }
}
