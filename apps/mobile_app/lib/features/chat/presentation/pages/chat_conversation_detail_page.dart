import '../../../pets/presentation/widgets/medical_record_consent_card.dart';
import '../../../../shared/config/app_runtime_config_loader.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/date_formats.dart';
import '../../../../l10n/l10n.dart';
import '../../../../app/launch/route_restoration.dart';
import '../../../../shared/widgets/pet_loader.dart';


import '../../../../design_system/app_text_scaler.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../account_consents/application/chat_notice.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/domain/pet_models.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../data/chat_demo_store.dart';
import '../../../billing/presentation/widgets/usage_meter_card.dart';
import '../../data/chat_seed_data.dart';
import '../../domain/chat_models.dart';
import '../example_questions.dart';
import '../widgets/chat_fixed_line.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_conversation_menu.dart';
import '../widgets/chat_message_bubble.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../design_system/atoms/outline_icon_button.dart';

class ChatConversationDetailPage extends StatefulWidget {
  const ChatConversationDetailPage({
    super.key,
    required this.conversationId,
    this.initialConversation,
    this.state = ChatScreenState.success,
    this.onRetry,
    this.serverConfigured,
    this.noticeGate = ChatNotice.ensure,
  });

  final String conversationId;
  final ChatConversationDetail? initialConversation;
  final ChatScreenState state;
  final VoidCallback? onRetry;

  /// Whether a server is configured; by default read from the app's config. With one,
  /// a conversation that does not exist is "not found"; without one (the demo) the
  /// sample conversation stands in. Overridable for tests.
  final bool? serverConfigured;

  /// The one screen of the first chat (the AI provider, the emergencies); overridable for tests.
  final Future<bool> Function(BuildContext context) noticeGate;

  @override
  State<ChatConversationDetailPage> createState() =>
      _ChatConversationDetailPageState();
}

/// The limit line above the field: with a weekly or monthly notice it names when the count
/// starts over. The field itself stays open (the server refuses while the cap holds).
@visibleForTesting
String limitClosedText(BuildContext context, DateTime? until) {
  if (until == null) return context.l10n.chatLimitComposerClosed;
  final local = until.toLocal();
  appDateFormat('d'); // Loads the locale's data when nothing did yet.
  final day = DateFormat.MMMMEEEEd(appIntlLocale).format(local);
  return context.l10n.chatLimitComposerClosedUntil(day, _limitTime(local));
}

/// Same shapes as the «Si azzera» texts: «6:00 am», «6 h», «6:00» (the German text adds «Uhr»).
String _limitTime(DateTime t) {
  final lang = AppLocaleHolder.current.languageCode;
  if (lang == 'en') return appDateFormat('h:mm a').format(t).toLowerCase();
  if (lang == 'fr') return t.minute == 0 ? '${t.hour} h' : appDateFormat("H 'h' mm").format(t);
  return appDateFormat('H:mm').format(t);
}

class _ChatConversationDetailPageState extends State<ChatConversationDetailPage> {
  final ChatDemoStore _store = ChatDemoStore.instance;
  final ScrollController _scrollController = ScrollController();

  /// What is in the writing field: an example question is written here too.
  final TextEditingController _composerController = TextEditingController();

  bool _isSending = false;

  /// False until the notice has been accepted (at once when it already was): nothing of the
  /// chat can be used before. With no server (the demo) there is nothing to ask.
  late bool _noticeAccepted = !_serverConfigured;
  int _lastRenderedMessageCount = 0;

  bool get _serverConfigured =>
      widget.serverConfigured ?? const AppRuntimeConfigLoader().load().hasApiBaseUrl;

  /// The conversation this page is about, or null when there is none to show.
  ChatConversationDetail? get _known =>
      _store.conversationById(widget.conversationId) ?? widget.initialConversation;

  /// The reply that just arrived: the list keeps its start in view (at a
  /// third from the top) instead of jumping to its end, until the owner
  /// sends the next message.
  String? _anchoredReplyId;
  final GlobalKey _anchoredReplyKey = GlobalKey();

  /// The owner's message being edited (its text is in the composer).
  ChatMessage? _editingMessage;

  /// True while the list shows its last message: when the keyboard opens and the list gets
  /// shorter, it goes on showing it (owner's phone, 13/12: the reply was there, out of view).
  bool _atEnd = true;
  double? _listHeight;

  void _onListScroll() {
    final position = _scrollController.position;
    _atEnd = position.pixels >= position.maxScrollExtent - 24;
  }

  /// Called while the list lays out, with the height it has.
  void _listHeightIs(double height) {
    final before = _listHeight;
    _listHeight = height;
    if (before != null && height < before && _atEnd) _scrollToBottom();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onListScroll);
    // Deferred to after this frame: marking the conversation as opened
    // notifies ChatDemoStore listeners, which must not happen while this
    // page itself is still being built during a route transition.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  Future<void> _open() async {
    // With a server, an id nobody knows is "not found": nothing is invented in the
    // store and the first-use notice has no chat to belong to.
    if (!mounted || (_known == null && _serverConfigured)) return;
    final accepted = await widget.noticeGate(context);
    if (!mounted) return;
    if (!accepted) {
      // Not accepted: only the chat closes, the rest of the app stays available.
      await Navigator.of(context).maybePop();
      return;
    }
    setState(() => _noticeAccepted = true);
    _store.openConversation(widget.conversationId, fallback: widget.initialConversation);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  /// Remembered while open: after a restart only conversations the server
  /// knows can be reopened, so the backend id is what is saved when there is one.
  @override
  Widget build(BuildContext context) {
    return RestorationMarker(
      kind: 'chat_conversation',
      args: () => {
        'conversationId':
            _store.conversationById(widget.conversationId)?.backendConversationId ??
                widget.conversationId,
      },
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    // The chat has its own text size (Layout): the phone's one stops earlier here.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxChatTextScale,
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) {
            final known = _known;
            if (known == null && _serverConfigured) return const _ConversationNotFound();
            if (!_noticeAccepted) return const Center(child: PetLoader.small());
            final conversation = known ?? ChatSeedData.detail;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: _Header(conversation: conversation),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: switch (widget.state) {
                      ChatScreenState.loading => CenteredPageState(
                          key: const ValueKey('loading'),
                          child: EmptyState.figure(
                            figure: const PetLoader(),
                            title: context.l10n.chatLoadingTitle,
                            text: context.l10n.chatLoadingSubtitle,
                          ),
                        ),
                      ChatScreenState.empty => Column(
                          key: const ValueKey('empty'),
                          children: [
                            Expanded(
                              child: CenteredPageState(
                                child: EmptyState.icon(
                                  icon: Icons.forum_outlined,
                                  title: context.l10n.chatEmptyTitle,
                                  text: context.l10n.chatEmptySubtitle,
                                  action: FilledButton(
                                    onPressed: () => _sendMessage(
                                      context.l10n.chatEmptyGreeting(conversation.petName),
                                    ),
                                    child: Text(context.l10n.chatEmptyAction),
                                  ),
                                ),
                              ),
                            ),
                            // The clinical-record switch of this pet, where the owner is
                            // about to ask: same decision as on the pet's page.
                            if (_petOfConversation(conversation) case final pet?)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                                child: MedicalRecordConsentCard(pet: pet),
                              ),
                          ],
                        ),
                      ChatScreenState.error => CenteredPageState(
                          key: const ValueKey('error'),
                          child: EmptyState.icon(
                            icon: Icons.cloud_off_outlined,
                            title: context.l10n.chatErrorTitle,
                            text: context.l10n.chatErrorSubtitle,
                            action: OutlinedButton(
                              onPressed:
                                  widget.onRetry ?? () => Navigator.of(context).maybePop(),
                              child: Text(context.l10n.chatErrorAction),
                            ),
                          ),
                        ),
                      ChatScreenState.success => _SuccessConversationView(
                          key: const ValueKey('success'),
                          conversation: conversation,
                          isSending: _isSending,
                          onSendMessage: _onComposerSend,
                          scrollController: _scrollController,
                          composerController: _composerController,
                          editingMessage: _editingMessage,
                          onRequestEdit: _showMessageActions,
                          onNotHelpful: (message) =>
                              _store.reportNotHelpful(widget.conversationId, message),
                          onCancelEditing: () => setState(() => _editingMessage = null),
                        ),
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendMessage(
    String message, {
    String? attachmentId,
    Uint8List? attachmentImageBytes,
    String? retryOfMessageId,
  }) async {
    if (_isSending) return;

    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    setState(() {
      _isSending = true;
      // The owner's own message and the typing indicator go to the bottom.
      _anchoredReplyId = null;
    });

    final result = await _store.sendMessage(
      widget.conversationId,
      cleanMessage,
      attachmentId: attachmentId,
      attachmentImageBytes: attachmentImageBytes,
      retryOfMessageId: retryOfMessageId,
    );

    if (!mounted) return;
    setState(() {
      _isSending = false;
    });

    result.fold(
      onSuccess: (_) {},
      onFailure: (error) {
        _scrollToBottom();
        // A reached conversation limit is expected, not a failure to
        // retry — retrying would just hit the same 400 again.
        // Same for a message over the length limit: it would be refused again.
        final isLimitReached = error.code == 'chat_conversation_limit_reached' ||
            error.code == 'chat_message_too_long';
        // A retry reuses the message already shown (and its attachment):
        // the backend recognises it and returns the answer it may already
        // have produced, so nothing is sent or shown twice.
        final failed = _store.lastUserMessage(widget.conversationId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            action: isLimitReached
                ? null
                : SnackBarAction(
                    label: context.l10n.commonRetry,
                    onPressed: () => _sendMessage(
                      cleanMessage,
                      attachmentId: attachmentId,
                      retryOfMessageId: failed?.text == cleanMessage ? failed?.id : null,
                    ),
                  ),
          ),
        );
      },
    );
  }

  void _onComposerSend(
    String text, {
    String? attachmentId,
    Uint8List? attachmentImageBytes,
  }) {
    final editing = _editingMessage;
    if (editing != null) {
      _editMessage(editing, text);
      return;
    }
    _sendMessage(text, attachmentId: attachmentId, attachmentImageBytes: attachmentImageBytes);
  }

  /// Long press on one of the owner's messages.
  Future<void> _showMessageActions(ChatMessage message) async {
    if (_isSending) return;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(context.l10n.chatMessageEditAction),
          subtitle: Text(context.l10n.chatMessageEditHint),
          onTap: () => Navigator.of(sheetContext).pop('edit'),
        ),
      ),
    );
    if (!mounted || choice != 'edit') return;
    setState(() => _editingMessage = message);
  }

  /// Replaces [original] with [text]: the thread is cut there and the
  /// assistant answers again (see ChatDemoStore.editMessage).
  Future<void> _editMessage(
    ChatMessage original,
    String text, {
    String? retryOfMessageId,
  }) async {
    if (_isSending) return;
    setState(() {
      _isSending = true;
      _anchoredReplyId = null;
      _editingMessage = null;
    });

    final result = await _store.editMessage(
      widget.conversationId,
      original.id,
      text,
      retryOfMessageId: retryOfMessageId,
    );

    if (!mounted) return;
    setState(() => _isSending = false);

    result.fold(
      onSuccess: (_) {},
      onFailure: (error) {
        _scrollToBottom();
        final canRetry = error.code != 'chat_edit_message_missing' &&
            error.code != 'chat_message_too_long';
        final edited = _store.lastUserMessage(widget.conversationId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            action: canRetry
                ? SnackBarAction(
                    label: context.l10n.commonRetry,
                    onPressed: () => _editMessage(
                      original,
                      text,
                      retryOfMessageId: edited?.text == text.trim() ? edited?.id : null,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  /// After a list change: a reply that just arrived is shown from its
  /// start (see [chatReplyScrollOffset]); anything else scrolls to the end.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      final reply = _anchoredReplyId == null ? null : _anchoredReplyKey.currentContext;
      final box = reply?.findRenderObject();
      if (box != null && box.attached) {
        final revealTop = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
        _scrollController.jumpTo(
          chatReplyScrollOffset(
            replyTop: revealTop,
            viewportExtent: position.viewportDimension,
            minScrollExtent: position.minScrollExtent,
            maxScrollExtent: position.maxScrollExtent,
          ),
        );
        return;
      }
      _scrollController.jumpTo(position.maxScrollExtent);
    });
  }

  /// Called while the list lays out a reply that just arrived.
  void _anchorFreshReply(String messageId) {
    _anchoredReplyId = messageId;
  }

  void _scheduleScrollIfNeeded(int messageCount) {
    if (_lastRenderedMessageCount == messageCount) {
      return;
    }

    _lastRenderedMessageCount = messageCount;
    _scrollToBottom();
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.conversation,
  });

  final ChatConversationDetail conversation;

  @override
  Widget build(BuildContext context) {
    // Capped at 2 lines total (title + pet name) — this header doesn't
    // scroll away, so every extra line here is a line the message list
    // below permanently loses.
    final pet = _petOfConversation(conversation);
    final newDefault = conversation.messagesLoaded && conversation.messages.length <= 2 &&
        (conversation.title == context.l10n.chatNewConversationTitle(conversation.petName) ||
            (conversation.messages.isEmpty && conversation.title == conversation.petName));
    return Row(
      children: [
        OutlineIconButton(
          tooltip: context.l10n.commonBack,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icons.arrow_back_rounded,
        ),
        const SizedBox(width: AppSpacing.sm),
        if (pet != null) ...[
          PetRingAvatar(pet: pet, size: 40, showRing: false),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                newDefault ? conversation.petName : _headerTitle(context, conversation),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                // Two lines of its own, the typeface of every header.
                style: AppTextStyles.title.copyWith(fontSize: 18, height: 1.2),
              ),
              Text(
                newDefault ? context.l10n.petsDetailChatNew : conversation.petName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(height: 1.3),
              ),
            ],
          ),
        ),
        ChatConversationMenuButton(
          conversationId: conversation.id,
          title: conversation.title,
          petName: conversation.petName,
        ),
      ],
    );
  }
}

class _SuccessConversationView extends StatelessWidget {
  const _SuccessConversationView({
    super.key,
    required this.conversation,
    required this.isSending,
    required this.onSendMessage,
    required this.scrollController,
    required this.composerController,
    required this.editingMessage,
    required this.onRequestEdit,
    required this.onNotHelpful,
    required this.onCancelEditing,
  });

  final ChatConversationDetail conversation;
  final bool isSending;
  final void Function(String text, {String? attachmentId, Uint8List? attachmentImageBytes})
      onSendMessage;
  final ScrollController scrollController;
  final TextEditingController composerController;
  final ChatMessage? editingMessage;
  final void Function(ChatMessage message) onRequestEdit;

  /// «Non mi ha aiutato» on a health answer; true when the backend got it.
  final Future<bool> Function(ChatMessage message) onNotHelpful;
  final VoidCallback onCancelEditing;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final totalItems = conversation.messages.length + (isSending ? 1 : 0);
        // A pet in Ricordi: its past chats stay to reread, nothing new is
        // written (the backend refuses it too: pet_in_memories).
        final pet = _petOfConversation(conversation);
        final inMemories = pet?.isMemorial ?? false;
        // The server said the daily questions are used up (its notice is the
        // last message, from today): this chat cannot send again today. The
        // other chats are not touched.
        final closedByLimit = !inMemories && conversation.sendingClosedByLimit(DateTime.now());
        final firstExchange = !inMemories && !closedByLimit && !isSending &&
            conversation.messagesLoaded && conversation.messages.length == 2 &&
            conversation.title == context.l10n.chatNewConversationTitle(conversation.petName) &&
            conversation.messages.first.author == ChatMessageAuthor.user &&
            conversation.messages.last.author == ChatMessageAuthor.assistant &&
            conversation.messages.last.aiGenerated;
        final state = context
            .findAncestorStateOfType<_ChatConversationDetailPageState>();
        state?._scheduleScrollIfNeeded(totalItems);

        return Column(
          children: [
            Expanded(
              child: !conversation.messagesLoaded && conversation.messages.isEmpty
                  // A chat known only from the list: its messages are being fetched (QK-12).
                  ? (ChatDemoStore.instance.messagesLoadFailed(conversation.id)
                      ? CenteredPageState(
                          child: EmptyState.icon(
                            icon: Icons.cloud_off_outlined,
                            title: context.l10n.chatErrorListChats,
                            text: context.l10n.chatErrorGeneric,
                            action: OutlinedButton(
                              onPressed: () => unawaited(
                                ChatDemoStore.instance.ensureMessagesLoaded(conversation.id),
                              ),
                              child: Text(context.l10n.commonRetry),
                            ),
                          ),
                        )
                      : const Center(child: PetLoader()))
                  : totalItems == 0
                  ? _NewConversationPlaceholder(
                      petName: conversation.petName,
                      pet: pet,
                      // In Ricordi there is no field to write in.
                      field: inMemories ? null : composerController,
                    )
                  : LayoutBuilder(builder: (context, box) {
                      state?._listHeightIs(box.maxHeight);
                      return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      itemBuilder: (context, index) {
                        if (index < conversation.messages.length) {
                          final message = conversation.messages[index];
                          // The whole reply at once (build 26: no more
                          // letter-by-letter reveal); the page keeps its
                          // start in view.
                          if (message.author == ChatMessageAuthor.assistant &&
                              ChatDemoStore.instance.takeFreshReply(message.id)) {
                            state?._anchorFreshReply(message.id);
                          }
                          if (state != null && message.id == state._anchoredReplyId) {
                            return KeyedSubtree(
                              key: state._anchoredReplyKey,
                              child: ChatMessageBubble(
                                message: message,
                                onNotHelpful: message.canReportNotHelpful
                                    ? () => onNotHelpful(message)
                                    : null,
                              ),
                            );
                          }
                          final editable = message.author == ChatMessageAuthor.user &&
                              !isSending &&
                              !inMemories &&
                              !closedByLimit;
                          final bubble = ChatMessageBubble(
                            message: message,
                            onLongPress: editable ? () => onRequestEdit(message) : null,
                            onNotHelpful:
                                message.canReportNotHelpful ? () => onNotHelpful(message) : null,
                          );
                          // The first exchange remains in its actual new-chat
                          // context until the conversation has a title or a
                          // second user message. This is part of the scrollable
                          // history, never an overlay on an answer.
                          if (firstExchange && index == 0 &&
                              MediaQuery.textScalerOf(context).scale(14) <= 20) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FirstExchangeContext(petName: conversation.petName, dog: pet?.species == 'Cane'),
                                bubble,
                              ],
                            );
                          }
                          return bubble;
                        }

                        return const ChatTypingBubble();
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                      itemCount: totalItems,
                    );
                    }),
            ),
            Padding(
              // The line under the field closes the block: a small bottom margin keeps
              // the whole thing in view on short screens and large text.
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                inMemories ? AppSpacing.lg : AppSpacing.xs,
              ),
              child: inMemories
                  ? Text(
                      context.l10n.memorialChatReadOnly(conversation.petName),
                      key: const ValueKey('chat-memorial-read-only'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(color: AppColors.mutedText),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // At the cap the limit notice already sits in the conversation (the last
                        // message, with the date the count starts again and the plan above): a
                        // second line here would say the same twice, in another date format. The
                        // field stays open: the server refuses while the cap holds and accepts
                        // after an upgrade or the reset.
                        if (!closedByLimit) UsageNudge(refreshKey: conversation.messages.length),
                        ChatComposer(
                          hintText: context.l10n.chatComposerHint(conversation.petName),
                          petName: conversation.petName,
                          petId: conversation.petId,
                          onSend: onSendMessage,
                          draftKey: conversation.backendConversationId ?? conversation.id,
                          controller: composerController,
                          editingText: editingMessage?.text,
                          onCancelEditing: onCancelEditing,
                          // An edited message keeps its photo; the text may go.
                          allowEmptySend: editingMessage?.attachmentImageBytes != null,
                        ),
                        // Under the writing field, always (docs/compliance/22 §2).
                        const ChatFixedLine(),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FirstExchangeContext extends StatelessWidget {
  const _FirstExchangeContext({required this.petName, required this.dog});

  final String petName;
  final bool dog;

  @override
  Widget build(BuildContext context) => Padding(
    key: const ValueKey('chat-first-exchange-context'),
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Column(children: [
      CanvasArtwork(dog ? CanvasArt.walk : CanvasArt.chat, size: 68),
      const SizedBox(height: AppSpacing.md),
      Text(context.l10n.chatNewConversationOnPet(petName),
        textAlign: TextAlign.center, style: AppTextStyles.display.copyWith(fontSize: 28)),
      const SizedBox(height: AppSpacing.xs),
      Text(context.l10n.chatNewConversationPrompt, textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall),
    ]),
  );
}

/// The empty chat: whose it is and three questions to start from. A tap writes
/// the question in the field; the owner reads it again and sends it.
class _NewConversationPlaceholder extends StatelessWidget {
  const _NewConversationPlaceholder({required this.petName, this.pet, this.field});

  final String petName;
  final PetProfile? pet;

  /// Where a question is written; null when nothing can be written.
  final TextEditingController? field;

  @override
  Widget build(BuildContext context) {
    final pet = this.pet;
    final field = this.field;
    return Align(
      alignment: Alignment.topCenter,
      // Scrolls when the keyboard or a large text leaves little room.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(alignment: Alignment.centerLeft, child: CanvasArtwork(CanvasArt.chat, size: 72)),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.chatNewConversationOnPet(petName),
              style: AppTextStyles.display.copyWith(fontSize: 30),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.chatNewConversationPrompt,
              style: AppTextStyles.bodySmall.copyWith(height: 1.4),
            ),
            if (field != null) ...[
              const SizedBox(height: AppSpacing.md),
              _ExampleQuestions(
                questions: exampleQuestionsFor(context.l10n, petName: petName, pet: pet),
                field: field,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Out of the way as soon as the owner writes something of their own.
class _ExampleQuestions extends StatelessWidget {
  const _ExampleQuestions({required this.questions, required this.field});

  final List<String> questions;
  final TextEditingController field;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: field,
      builder: (context, value, _) {
        final text = value.text.trim();
        if (text.isNotEmpty && !questions.contains(text)) return const SizedBox.shrink();
        return Column(
          children: [
            for (final question in questions)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: _ExampleQuestion(
                  question: question,
                  onTap: () => field.value = TextEditingValue(
                    text: question,
                    selection: TextSelection.collapsed(offset: question.length),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ExampleQuestion extends StatelessWidget {
  const _ExampleQuestion({required this.question, required this.onTap});

  final String question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Container(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: AppTextStyles.body.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.north_west_rounded, size: 18, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown while the answer is being produced. After [slowAfter] it says so:
/// an answer can take longer than usual, and the owner should not think
/// the app has stopped (build 26).
class ChatTypingBubble extends StatefulWidget {
  const ChatTypingBubble({super.key, this.slowAfter = const Duration(seconds: 12)});

  final Duration slowAfter;

  static String get typingText => appL10n.chatTypingText;
  static String get slowText => appL10n.chatTypingSlowText;

  @override
  State<ChatTypingBubble> createState() => _ChatTypingBubbleState();
}

class _ChatTypingBubbleState extends State<ChatTypingBubble> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PetLoader.small(),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                _slow ? context.l10n.chatTypingSlowText : context.l10n.chatTypingText,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the list should stand once a reply has arrived: the reply's start
/// a third of the way down the screen, so the owner reads it from the top
/// and scrolls for the rest. A reply short enough to fit below that point
/// simply ends at the bottom of the list, as before.
double chatReplyScrollOffset({
  required double replyTop,
  required double viewportExtent,
  required double minScrollExtent,
  required double maxScrollExtent,
}) {
  final anchored = replyTop - viewportExtent / 3;
  final target = anchored < maxScrollExtent ? anchored : maxScrollExtent;
  return target < minScrollExtent ? minScrollExtent : target;
}

/// The stored title is a placeholder until the backend names the chat.
String _headerTitle(BuildContext context, ChatConversationDetail conversation) {
  if (conversation.title.trim().isEmpty || conversation.title.startsWith('Chat for')) {
    return context.l10n.chatDefaultTitle(conversation.petName);
  }
  return conversation.title;
}

/// A conversation that does not exist (a link to a deleted chat): said plainly,
/// with the way back to the list. Never a sample conversation in its place.
class _ConversationNotFound extends StatelessWidget {
  const _ConversationNotFound();

  @override
  Widget build(BuildContext context) {
    return CenteredPageState(
      child: EmptyState.icon(
        key: const ValueKey('chat-conversation-not-found'),
        icon: Icons.chat_bubble_outline_rounded,
        title: context.l10n.chatConversationNotFound,
        action: OutlinedButton.icon(
          key: const ValueKey('chat-conversation-not-found-back'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: Text(context.l10n.commonBack),
        ),
      ),
    );
  }
}

/// The pet a chat is about: by its id when it has one (two pets can share a name),
/// by name only for a chat without one.
PetProfile? _petOfConversation(ChatConversationDetail conversation) {
  final petId = conversation.petId;
  return petId != null
      ? PetDemoStore.instance.byId(petId)
      : PetDemoStore.instance.byName(conversation.petName);
}
