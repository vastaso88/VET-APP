import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/date/calendar_days.dart';
import '../../../shared/errors/app_network_error.dart';
import '../../../shared/auth/current_user.dart';
import '../../../shared/cache/owner_json_cache.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../../shared/types/result.dart';
import '../../pets/data/pet_demo_store.dart';
import '../../pets/domain/pet_models.dart';
import '../domain/chat_models.dart';
import 'chat_attachment_remote_data_source.dart';
import 'chat_remote_data_source.dart';
import 'chat_seed_data.dart';

class ChatDemoStore extends ChangeNotifier {
  ChatDemoStore._({
    ChatRemoteDataSource? remoteDataSource,
    ChatAttachmentRemoteDataSource? attachmentRemoteDataSource,
    AppRuntimeConfigLoader? configLoader,
    String? Function()? ownerIdProvider,
    Future<Map<String, String>?> Function()? petNamesProvider,
    bool sharePetsWithPetStore = false,
  })  : _remote = remoteDataSource ?? HttpChatRemoteDataSource(),
        _attachments =
            attachmentRemoteDataSource ?? HttpChatAttachmentRemoteDataSource(),
        _configLoader = configLoader ?? const AppRuntimeConfigLoader(),
        _ownerIdProvider = ownerIdProvider ?? _currentOwnerId,
        _petNamesProvider = petNamesProvider,
        _sharePets = sharePetsWithPetStore {
    reset();
  }

  /// The app's store: it takes the pet profiles from [PetDemoStore], which
  /// already reads them from Supabase, instead of asking `GET /pets` again.
  static final ChatDemoStore instance =
      ChatDemoStore._(sharePetsWithPetStore: true);

  /// [petNamesProvider] stands in for the pet profiles (id -> name, null when
  /// they cannot be read); without it the store reads them through
  /// [remoteDataSource], as before the profiles were shared.
  @visibleForTesting
  factory ChatDemoStore.forTesting({
    required ChatRemoteDataSource remoteDataSource,
    required AppRuntimeConfigLoader configLoader,
    required String? Function() ownerIdProvider,
    ChatAttachmentRemoteDataSource? attachmentRemoteDataSource,
    Future<Map<String, String>?> Function()? petNamesProvider,
  }) =>
      ChatDemoStore._(
        remoteDataSource: remoteDataSource,
        attachmentRemoteDataSource: attachmentRemoteDataSource,
        configLoader: configLoader,
        ownerIdProvider: ownerIdProvider,
        petNamesProvider: petNamesProvider,
      );

  static String? _currentOwnerId() => CurrentUser.get()?.id;

  /// Max concurrent chat threads per pet. Keeps the per-pet chat list short
  /// and scannable on a phone screen instead of growing without bound.
  static const maxConversationsPerPet = 4;

  final ChatRemoteDataSource _remote;
  final ChatAttachmentRemoteDataSource _attachments;
  final AppRuntimeConfigLoader _configLoader;
  final String? Function() _ownerIdProvider;
  final Future<Map<String, String>?> Function()? _petNamesProvider;
  final bool _sharePets;

  /// Backend pet id resolved for each local pet name — keyed by name so
  /// resolving one pet's id doesn't get reused for every other pet's chat
  /// (see [_resolveDefaultPetId]). Names shared by two pets are not stored
  /// here: a name cannot tell them apart.
  final Map<String, String> _petIdByName = {};

  /// Names that two or more pets of the account share. A name in this set cannot
  /// stand for a pet: a chat is attached to its pet by id (see
  /// [ChatConversationDetail.petId]), and one that has none is not guessed.
  final Set<String> _ambiguousNames = <String>{};

  /// Bumped by [reset]: an answer that started before a sign-out is dropped
  /// when it lands instead of filling the next account's chats.
  int _generation = 0;
  String? _hydratingOwnerId;

  final List<ChatConversationDetail> _threads = <ChatConversationDetail>[];
  final Set<String> _openedConversationIds = <String>{};

  /// Owner id whose backend conversations were last loaded into [_threads],
  /// so [ensureHydrated] is a no-op on repeat calls and re-loads if another
  /// account signs in within the same app session (same pattern as
  /// PetDemoStore.ensureHydrated).
  String? _hydratedOwnerId;
  Future<void>? _hydrating;

  /// Loads the signed-in owner's stored conversations (with messages) from
  /// the backend into the store, once per owner id, so chat history survives
  /// closing and reopening the app. No-ops when the backend isn't configured
  /// (the demo seed stays) or nobody is signed in; on failure the current
  /// contents stay and the next call retries.
  Future<void> ensureHydrated() {
    if (!_configLoader.load().hasApiBaseUrl) {
      return Future<void>.value();
    }
    final ownerId = _ownerIdProvider();
    if (ownerId == null || ownerId == _hydratedOwnerId) {
      return Future<void>.value();
    }
    final running = _hydrating;
    if (running != null && _hydratingOwnerId == ownerId) return running;
    if (_hydratedOwnerId != null && _hydratedOwnerId != ownerId) {
      // A different account signed in: the previous one's chats go now, not
      // only once the new account's own history has been read (it may fail).
      _dropAccountData();
      Future.microtask(notifyListeners);
    }
    final generation = _generation;
    late final Future<void> started;
    started = _hydrate(ownerId, generation).whenComplete(() {
      if (identical(_hydrating, started)) _hydrating = null;
    });
    _hydrating = started;
    _hydratingOwnerId = ownerId;
    return started;
  }

  /// The pet profiles (id -> name), or null when they cannot be read now.
  /// With Supabase configured they come from [PetDemoStore]'s own read, which
  /// the start shares (one read of the profiles); otherwise from the backend.
  Future<Map<String, String>?> _loadPetNames() async {
    try {
      final provider = _petNamesProvider;
      if (provider != null) return await provider();
      if (_sharePets && _configLoader.load().hasSupabaseCredentials) {
        return await PetDemoStore.instance.loadSyncedPetNames();
      }
      final result = await _remote.fetchPetNamesById();
      return result.fold<Map<String, String>?>(
        onSuccess: (value) => value,
        onFailure: (_) => null,
      );
    } catch (_) {
      return null;
    }
  }

  /// The chat list as rows without messages (QK-12): the pages of
  /// `GET /conversations/summaries` one after the other (a page holds 50 rows, so
  /// one request in practice; every chat is needed here for the per-pet limit).
  /// A server without the light list answers the whole history instead, as before.
  /// Null when it cannot be read now (the next call retries).
  Future<List<RemoteConversationSummary>?> _loadConversationRows() async {
    final rows = <RemoteConversationSummary>[];
    String? cursor;
    for (var page = 0; page < _maxSummaryPages; page++) {
      final result =
          await _remote.fetchConversationSummaries(limit: 50, cursor: cursor);
      switch (result) {
        case Success(:final value):
          rows.addAll(value.items);
          cursor = value.nextCursor;
          if (cursor == null) return rows;
        case Failure(:final error):
          if (page == 0 && error.code == conversationSummariesUnsupportedCode) {
            final legacy = await _remote.fetchConversations();
            return legacy.fold<List<RemoteConversationSummary>?>(
              onSuccess: (all) =>
                  [for (final c in all) RemoteConversationSummary.fromFull(c)],
              onFailure: (_) => null,
            );
          }
          return null;
      }
    }
    return rows;
  }

  static const int _maxSummaryPages = 20;

  Future<void> _hydrate(String ownerId, int generation) async {
    bool outdated() =>
        generation != _generation || _ownerIdProvider() != ownerId;

    // Independent reads: run them together (was sequential, which doubled the
    // wait and stacked on top of a Vercel cold start).
    final results = await Future.wait<Object?>([
      _loadPetNames(),
      _loadConversationRows(),
    ]);
    if (outdated()) return; // signed out, or another account, meanwhile
    final petNames = results[0] as Map<String, String>?;
    final conversations = results[1] as List<RemoteConversationSummary>?;
    if (petNames == null || conversations == null) {
      return;
    }

    final nameCounts = <String, int>{};
    for (final name in petNames.values) {
      nameCounts[name] = (nameCounts[name] ?? 0) + 1;
    }
    _ambiguousNames
      ..clear()
      ..addAll([
        for (final entry in nameCounts.entries)
          if (entry.value > 1) entry.key
      ]);
    petNames.forEach((petId, name) {
      if (name.isNotEmpty && nameCounts[name] == 1) {
        _petIdByName[name] = petId;
      }
    });

    final kept = await _readUnsyncedRefused(ownerId);
    if (outdated()) return;
    final known = {
      for (final thread in _threads)
        if (thread.backendConversationId != null) thread.backendConversationId!,
    };
    final restored = <MapEntry<DateTime, ChatConversationDetail>>[];
    for (final conversation in conversations) {
      final petName = petNames[conversation.petId];
      if (petName == null ||
          petName.isEmpty ||
          known.contains(conversation.id)) {
        continue;
      }
      final loaded = conversation.messages;
      restored.add(
        MapEntry(
          conversation.lastActivityAt ?? DateTime.fromMillisecondsSinceEpoch(0),
          ChatConversationDetail(
            id: conversation.id,
            title: conversation.title.isEmpty
                ? appL10n.chatSavedConversationTitle(petName)
                : conversation.title,
            petName: petName,
            petId: conversation.petId.isEmpty ? null : conversation.petId,
            statusLabel: appL10n.chatStatusSaved,
            messages: loaded == null ? const [] : _messagesFrom(loaded),
            backendConversationId: conversation.id,
            // A chat with nothing in it has nothing to fetch when opened.
            messagesLoaded: loaded != null || conversation.messageCount == 0,
            previewText: conversation.lastMessagePreview,
            previewFromAssistant: conversation.lastMessageRole != 'user',
            lastActivityAt: conversation.lastActivityAt,
          ),
        ),
      );
    }
    // Most recently active first, matching how new threads are inserted.
    restored.sort((a, b) => b.key.compareTo(a.key));
    _threads.addAll(restored.map((entry) => entry.value));
    // A new chat the limit stopped is not on the server: it comes back from this phone.
    for (final thread in kept) {
      if (_threads.any((existing) => existing.id == thread.id)) continue;
      final petId = thread.petId;
      if (petId == null || !petNames.containsKey(petId)) continue; // the pet is gone
      _threads.insert(0, thread);
    }
    // Already-seen history shouldn't show up as unread after every restart.
    _openedConversationIds.addAll(restored.map((entry) => entry.value.id));

    _hydratedOwnerId = ownerId;
    notifyListeners();
  }

  List<ChatMessage> _messagesFrom(List<RemoteChatMessage> remote) => [
        for (final message in remote)
          ChatMessage(
            id: message.id.isEmpty ? _messageId('remote') : message.id,
            author: message.role == 'user'
                ? ChatMessageAuthor.user
                : ChatMessageAuthor.assistant,
            text: message.content,
            timeLabel: _timeLabelFor(message.createdAt),
            serverId: message.id.isEmpty ? null : message.id,
            healthAnswer: message.healthAnswer,
            notHelpful: message.notHelpful,
            aiGenerated: message.aiGenerated,
            // When the notice was written: today's closes the field until tomorrow.
            limitNoticeAt: message.limitNotice
                ? (message.createdAt ?? DateTime.now())
                : null,
            limitResetsAt: message.limitNotice ? message.limitResetsAt : null,
          ),
      ];

  final Map<String, Future<void>> _loadingMessages = <String, Future<void>>{};
  final Set<String> _messagesLoadFailed = <String>{};

  /// True while the messages of [id] are being fetched.
  bool isLoadingMessages(String id) => _loadingMessages.containsKey(id);

  /// True when the last fetch of the messages of [id] failed (the page offers a retry).
  bool messagesLoadFailed(String id) => _messagesLoadFailed.contains(id);

  /// True when every message of [id] is here, fetching them first when the chat is known
  /// only from the list. False when the fetch fails (or the chat is gone): whoever needs the
  /// whole history (the export, an edit) must then say so instead of using a partial one.
  /// A chat that is not on the server's list (a new one, the demo) is complete as it is.
  Future<bool> ensureMessagesAvailable(String id) async {
    await ensureMessagesLoaded(id);
    final thread = conversationById(id);
    return thread != null && thread.messagesLoaded;
  }

  /// Fetches the messages of a chat known only from the light list, when the owner opens
  /// it (QK-12). One request per chat, however many times it is asked; a no-op for a chat
  /// whose messages are already here. Anything sent meanwhile stays after the fetched
  /// history. A fetch that finishes after a sign-out is dropped.
  Future<void> ensureMessagesLoaded(String id) {
    final thread = conversationById(id);
    final backendId = thread?.backendConversationId;
    if (thread == null || thread.messagesLoaded || backendId == null) {
      return Future<void>.value();
    }
    final running = _loadingMessages[id];
    if (running != null) return running;
    _messagesLoadFailed.remove(id);
    final generation = _generation;
    late final Future<void> started;
    started = _loadMessages(id, backendId, generation).whenComplete(() {
      if (generation == _generation &&
          identical(_loadingMessages[id], started)) {
        _loadingMessages.remove(id);
        notifyListeners();
      }
    });
    _loadingMessages[id] = started;
    Future.microtask(notifyListeners);
    return started;
  }

  /// The history fetched from the server plus what was sent from this phone while it was
  /// on its way ([local]). A local message that the server list already holds is kept once:
  /// the owner's message is matched by the app's own id (the `client_message_id` the server
  /// stored), a reply by its server id. What the server list lacks stays after it, in order.
  /// Same result whichever of the fetch and the send lands first.
  List<ChatMessage> _mergeFetched(
      List<RemoteChatMessage> fetched, List<ChatMessage> local) {
    final used = <ChatMessage>{};
    ChatMessage? localCounterpart(RemoteChatMessage remote) {
      for (final message in local) {
        if (used.contains(message)) continue;
        final sameClientId = remote.clientMessageId != null &&
            remote.clientMessageId == message.id;
        final sameServerId =
            remote.id.isNotEmpty && remote.id == message.serverId;
        if (sameClientId || sameServerId) return message;
      }
      return null;
    }

    final merged = <ChatMessage>[];
    final converted = _messagesFrom(fetched);
    for (var i = 0; i < fetched.length; i++) {
      final mine = localCounterpart(fetched[i]);
      if (mine != null) used.add(mine);
      // Mine keeps what only this phone has (the photo shown with the message).
      merged.add(mine ?? converted[i]);
    }
    return [
      ...merged,
      for (final message in local)
        if (!used.contains(message)) message
    ];
  }

  /// [messages] with [reply] at the end, unless a message with the same server id is
  /// already there (the history fetched while the answer was on its way holds it).
  List<ChatMessage> _withReply(List<ChatMessage> messages, ChatMessage reply) {
    final serverId = reply.serverId;
    if (serverId != null &&
        messages.any((message) => message.serverId == serverId)) {
      return messages;
    }
    return [...messages, reply];
  }

  Future<void> _loadMessages(
      String id, String backendId, int generation) async {
    final result = await _remote.fetchConversation(backendId);
    if (generation != _generation) return; // signed out meanwhile
    final index = _threads.indexWhere((thread) => thread.id == id);
    if (index == -1) return; // deleted meanwhile
    switch (result) {
      case Success(:final value):
        final current = _threads[index];
        _threads[index] = current.copyWith(
          messages: _mergeFetched(value.messages, current.messages),
          messagesLoaded: true,
        );
      case Failure():
        _messagesLoadFailed.add(id);
    }
  }

  String _timeLabelFor(DateTime? value) {
    if (value == null) {
      return '';
    }
    final local = value.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final daysAgo = calendarDaysBetween(day, today);
    if (daysAgo <= 0) {
      return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    if (daysAgo == 1) {
      return appL10n.chatTimeYesterday;
    }
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}';
  }

  UnmodifiableListView<ChatConversationSummary> get conversations {
    final summaries = _threads.map(_summaryFor).toList(growable: false);
    return UnmodifiableListView<ChatConversationSummary>(summaries);
  }

  /// How many chats [petId] has. Chats are counted by the pet's id, so two pets
  /// with the same name are counted apart; a chat without an id counts for the
  /// pet its name points to, but only when that name belongs to a single pet.
  int countForPet(String petId) =>
      _threads.where((thread) => _petIdOf(thread) == petId).length;

  bool canStartConversation(String petId) =>
      countForPet(petId) < maxConversationsPerPet;

  /// The pet a chat is about: its own id, else the pet its name points to when
  /// no other pet of the account has that name, else null (not guessed).
  String? _petIdOf(ChatConversationDetail thread) =>
      thread.petId ?? _uniquePetIdForName(thread.petName);

  /// True when two or more pets of the account have this name.
  bool _isAmbiguousName(String petName) {
    if (_ambiguousNames.contains(petName)) return true;
    return _sharePets && _localPetsNamed(petName).length > 1;
  }

  List<PetProfile> _localPetsNamed(String petName) {
    final key = petName.trim().toLowerCase();
    return [
      for (final pet in PetDemoStore.instance.list(includeMemorial: true))
        if (pet.name.trim().toLowerCase() == key) pet,
    ];
  }

  String? _uniquePetIdForName(String petName) {
    if (_isAmbiguousName(petName)) return null;
    final cached = _petIdByName[petName];
    if (cached != null) return cached;
    if (_sharePets) {
      final matches = _localPetsNamed(petName);
      if (matches.length == 1) return matches.single.id;
    }
    return null;
  }

  /// Removes the conversation locally right away — required by
  /// [Dismissible], which expects the backing list to shrink synchronously
  /// once `onDismissed` fires — then, if it was ever actually sent to the
  /// backend, deletes it there too so the backend's own max-conversations
  /// count (packages/core/application/services/send_chat_message.py) stays
  /// in sync and a freed slot is really free. A backend failure here can't
  /// undo the now-animated-away local removal, so it's surfaced to the
  /// caller only as an informational Result, not by restoring the item.
  Future<Result<void>> deleteConversation(String id) async {
    final thread = conversationById(id);
    _threads.removeWhere((thread) => thread.id == id);
    _openedConversationIds.remove(id);
    _loadingMessages.remove(id);
    _messagesLoadFailed.remove(id);
    _persistUnsyncedRefused();
    notifyListeners();

    final backendConversationId = thread?.backendConversationId;
    if (backendConversationId == null) {
      return Result.success<void>(null);
    }
    return _remote.deleteConversation(backendConversationId);
  }

  /// Renames the chat at once. If the backend refuses, the old title comes back
  /// and the failure is returned so the caller can say so.
  Future<Result<void>> renameConversation(String id, String title) async {
    final index = _threads.indexWhere((thread) => thread.id == id);
    if (index == -1) return Result.success<void>(null);
    final previous = _threads[index];
    _threads[index] = previous.copyWith(title: title);
    notifyListeners();

    final backendConversationId = previous.backendConversationId;
    if (backendConversationId == null) return Result.success<void>(null);
    final result =
        await _remote.renameConversation(backendConversationId, title);
    return result.fold(
      onSuccess: (storedTitle) {
        final current = _threads.indexWhere((thread) => thread.id == id);
        if (current != -1) {
          _threads[current] = _threads[current].copyWith(title: storedTitle);
          notifyListeners();
        }
        return Result.success<void>(null);
      },
      onFailure: (error) {
        final current = _threads.indexWhere((thread) => thread.id == id);
        if (current != -1) _threads[current] = previous;
        notifyListeners();
        return Result.failure<void>(error);
      },
    );
  }

  /// The veterinary summary of a stored chat. Needs the backend conversation.
  Future<Result<String>> conversationSummary(String id) {
    final backendConversationId = conversationById(id)?.backendConversationId;
    if (backendConversationId == null) {
      return Future.value(
        Result.failure<String>(
          AppNetworkError(
            code: 'conversation_summary_unavailable',
            message: appL10n.chatSummaryNotYet,
          ),
        ),
      );
    }
    return _remote.conversationSummary(backendConversationId);
  }

  /// Replies that arrived since the last time they were shown; the page reveals
  /// them progressively and takes each one once.
  final Set<String> _freshAssistantIds = <String>{};

  bool takeFreshReply(String messageId) => _freshAssistantIds.remove(messageId);

  ChatConversationDetail? conversationById(String id) {
    for (final thread in _threads) {
      if (thread.id == id) {
        return thread;
      }
    }
    return null;
  }

  /// [fallback] lets a caller that already has the right conversation (the
  /// normal case — every navigation path creates the thread before opening
  /// it) supply it directly if the store doesn't have it for some reason,
  /// instead of guessing which pet it was about.
  ChatConversationDetail openConversation(String id,
      {ChatConversationDetail? fallback}) {
    _openedConversationIds.add(id);
    final conversation = conversationById(id);
    if (conversation != null) {
      // A chat known only from the light list gets its messages now.
      unawaited(ensureMessagesLoaded(id));
      notifyListeners();
      return conversation;
    }

    final created = fallback ??
        _createConversation(
          petName: appL10n.chatFallbackPetName,
          title: appL10n.chatNewConversation,
        );
    _threads.insert(0, created);
    _openedConversationIds.add(created.id);
    notifyListeners();
    return created;
  }

  /// Starts a chat about the pet [petId] (its profile id); [petName] is only
  /// what the screens show. The chat is tied to the pet by id from the start, so
  /// two pets with the same name keep apart, and its first message goes to that
  /// pet without looking the name up.
  ChatConversationDetail startConversation({
    required String petId,
    required String petName,
  }) {
    final conversation = _createConversation(
      petId: petId,
      petName: petName,
      title: appL10n.chatNewConversationTitle(petName),
    );
    _threads.insert(0, conversation);
    _openedConversationIds.add(conversation.id);
    notifyListeners();
    return conversation;
  }

  /// Sends [message]. With [retryOfMessageId] (the id of a message already
  /// in the thread whose send failed) the message is not added again: the
  /// same id goes to the backend, which returns the answer it may already
  /// have produced instead of answering twice.
  Future<Result<ChatConversationDetail>> sendMessage(
    String conversationId,
    String message, {
    String? attachmentId,
    Uint8List? attachmentImageBytes,
    String? retryOfMessageId,
  }) async {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) {
      return Result.success(conversationById(conversationId) ?? _threads.first);
    }

    final thread = conversationById(conversationId) ?? _threads.first;
    final alreadyInThread = retryOfMessageId != null &&
        thread.messages.any((message) => message.id == retryOfMessageId);
    final userMessageId =
        alreadyInThread ? retryOfMessageId : _messageId('user');

    if (!alreadyInThread) {
      final userMessage = ChatMessage(
        id: userMessageId,
        author: ChatMessageAuthor.user,
        text: cleanMessage,
        timeLabel: _clockLabel(),
        isRead: true,
        attachmentImageBytes: attachmentImageBytes,
      );
      _replaceThread(
        conversationId,
        thread.copyWith(
          title: _maybeRetitle(thread.title, cleanMessage),
          statusLabel: appL10n.chatStatusSent,
          messages: [...thread.messages, userMessage],
        ),
      );
    }
    _openedConversationIds.add(conversationId);
    notifyListeners();

    if (!_configLoader.load().hasApiBaseUrl) {
      return Result.success(await _sendDemoReply(conversationId, cleanMessage));
    }
    return _sendRealMessage(
      conversationId,
      cleanMessage,
      attachmentId: attachmentId,
      clientMessageId: userMessageId,
    );
  }

  /// Replaces the owner's message [messageId] with [newText]: the thread is
  /// cut there (that message and everything after it go, replies included)
  /// and the assistant answers the edited text. The original attachment is
  /// kept. With [retryOfMessageId] (the edited message already shown, after
  /// a failed attempt) the thread is not cut again and the same id goes to
  /// the backend, which returns the answer it may already have produced.
  Future<Result<ChatConversationDetail>> editMessage(
    String conversationId,
    String messageId,
    String newText, {
    String? retryOfMessageId,
  }) async {
    final text = newText.trim();
    // The edit cuts the thread at the message: it needs the whole history, not the part
    // that happens to be here while the rest is still being fetched.
    final known = conversationById(conversationId);
    if (known != null &&
        !known.messagesLoaded &&
        !await ensureMessagesAvailable(conversationId)) {
      return Result.failure(
        AppNetworkError(
            code: 'chat_messages_not_loaded',
            message: appL10n.chatErrorGeneric),
      );
    }
    final thread = conversationById(conversationId) ?? _threads.first;
    final alreadyEdited = retryOfMessageId != null &&
        thread.messages.any((message) => message.id == retryOfMessageId);
    final index =
        thread.messages.indexWhere((message) => message.id == messageId);
    if (!alreadyEdited && index < 0) {
      return Result.failure(
        AppNetworkError(
          code: 'chat_edit_message_missing',
          message: appL10n.chatEditMessageMissing,
        ),
      );
    }

    final editedId = alreadyEdited ? retryOfMessageId : _messageId('user');
    if (!alreadyEdited) {
      final original = thread.messages[index];
      final edited = ChatMessage(
        id: editedId,
        author: ChatMessageAuthor.user,
        text: text,
        timeLabel: _clockLabel(),
        isRead: true,
        attachmentImageBytes: original.attachmentImageBytes,
      );
      _replaceThread(
        conversationId,
        thread.copyWith(
          statusLabel: appL10n.chatStatusEdited,
          messages: [...thread.messages.take(index), edited],
        ),
      );
    }
    _openedConversationIds.add(conversationId);
    notifyListeners();

    final backendConversationId = thread.backendConversationId;
    if (!_configLoader.load().hasApiBaseUrl || backendConversationId == null) {
      return Result.success(await _sendDemoReply(conversationId, text));
    }

    final generation = _generation;
    final result = await _remote.editMessage(
      conversationId: backendConversationId,
      messageId: messageId,
      userMessage: text,
      clientMessageId: editedId,
    );
    return result.fold(
      onFailure: (error) => Result.failure(error),
      onSuccess: (reply) {
        // Signed out while the answer was on its way: it must not put the old
        // account's chat back in the store.
        if (generation != _generation) return Result.success(thread);
        final updatedThread = conversationById(conversationId) ?? thread;
        final assistantMessage = ChatMessage(
          id: _messageId('assistant'),
          author: ChatMessageAuthor.assistant,
          text: reply.content,
          timeLabel: _clockLabel(),
          aiGenerated: reply.aiGenerated,
          serverId: reply.messageId,
          healthAnswer: reply.healthAnswer,
          limitNoticeAt: reply.limitReached ? DateTime.now() : null,
          limitResetsAt: reply.limitReached ? reply.limitResetsAt : null,
        );
        _freshAssistantIds.add(assistantMessage.id);
        final serverTitle = reply.title?.trim();
        final resultThread = updatedThread.copyWith(
          title:
              serverTitle == null || serverTitle.isEmpty ? null : serverTitle,
          statusLabel: appL10n.chatStatusReplyReady,
          messages: _withReply(updatedThread.messages, assistantMessage),
        );
        _replaceThread(conversationId, resultThread);
        notifyListeners();
        return Result.success(resultThread);
      },
    );
  }

  /// «Non mi ha aiutato» under a health answer: tells the backend (which then
  /// has the next health answer of this conversation written with more care)
  /// and remembers it, so the button gives way to the note. True when the
  /// signal was recorded. It is not a question: nothing is added to the thread.
  Future<bool> reportNotHelpful(
      String conversationId, ChatMessage message) async {
    final thread = conversationById(conversationId);
    final backendId = thread?.backendConversationId;
    final serverId = message.serverId;
    if (thread == null ||
        backendId == null ||
        serverId == null ||
        !_configLoader.load().hasApiBaseUrl) {
      return false;
    }
    final generation = _generation;
    final result = await _remote.markNotHelpful(
        conversationId: backendId, messageId: serverId);
    if (result.isFailure) return false;
    if (generation != _generation) {
      return true; // signed out meanwhile: nothing to update
    }
    final current = conversationById(conversationId) ?? thread;
    _replaceThread(
      conversationId,
      current.copyWith(
        messages: [
          for (final item in current.messages)
            item.id == message.id ? item.copyWith(notHelpful: true) : item,
        ],
      ),
    );
    notifyListeners();
    return true;
  }

  /// The most recent message the owner sent in [conversationId]: after a
  /// failed send, the one a retry should reuse.
  ChatMessage? lastUserMessage(String conversationId) {
    final messages =
        conversationById(conversationId)?.messages ?? const <ChatMessage>[];
    for (final message in messages.reversed) {
      if (message.author == ChatMessageAuthor.user) return message;
    }
    return null;
  }

  /// Uploads a photo for [petName] and returns its backend attachment id —
  /// pass that id to [sendMessage] to link the photo to the message the
  /// user is about to send. See `POST /chat-attachments` (contract from
  /// "Chat LLM interna VETAPP").
  Future<Result<ChatAttachmentUploadResult>> uploadAttachment({
    String? petId,
    required String petName,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final petIdResult = await _backendPetId(petId: petId, petName: petName);
    return petIdResult.fold(
      onFailure: (error) async => Result.failure(error),
      onSuccess: (petId) => _attachments.upload(
        petId: petId,
        imageBytes: imageBytes,
        fileName: fileName,
      ),
    );
  }

  Future<ChatConversationDetail> _sendDemoReply(
    String conversationId,
    String cleanMessage,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final updatedThread = conversationById(conversationId) ?? _threads.first;
    final assistantMessage = ChatMessage(
      id: _messageId('assistant'),
      author: ChatMessageAuthor.assistant,
      text: _generateReply(cleanMessage, updatedThread.petName),
      timeLabel: _clockLabel(),
    );
    _freshAssistantIds.add(assistantMessage.id);

    _replaceThread(
      conversationId,
      updatedThread.copyWith(
        statusLabel: appL10n.chatStatusReplyReady,
        messages: [...updatedThread.messages, assistantMessage],
      ),
    );
    _openedConversationIds.add(conversationId);
    notifyListeners();

    return conversationById(conversationId) ?? updatedThread;
  }

  Future<Result<ChatConversationDetail>> _sendRealMessage(
    String conversationId,
    String cleanMessage, {
    String? attachmentId,
    String? clientMessageId,
  }) async {
    final thread = conversationById(conversationId) ?? _threads.first;
    final generation = _generation;

    final petIdResult =
        await _backendPetId(petId: thread.petId, petName: thread.petName);
    return petIdResult.fold(
      onFailure: (error) async => Result.failure(error),
      onSuccess: (petId) async {
        // A chat that had no pet id takes the one its name resolved to.
        if (thread.petId == null && generation == _generation) {
          final current = conversationById(conversationId);
          if (current != null && current.petId == null) {
            _replaceThread(conversationId, current.copyWith(petId: petId));
          }
        }
        final sendResult = await _remote.sendMessage(
          petId: petId,
          conversationId: thread.backendConversationId,
          userMessage: cleanMessage,
          attachmentId: attachmentId,
          clientMessageId: clientMessageId,
        );
        return sendResult.fold(
          onFailure: (error) => Result.failure(error),
          onSuccess: (reply) {
            // Signed out while the answer was on its way: it must not put the
            // old account's chat back in the store.
            if (generation != _generation) return Result.success(thread);
            final updatedThread = conversationById(conversationId) ?? thread;
            final assistantMessage = ChatMessage(
              id: _messageId('assistant'),
              author: ChatMessageAuthor.assistant,
              text: reply.content,
              timeLabel: _clockLabel(),
              aiGenerated: reply.aiGenerated,
              serverId: reply.messageId,
              healthAnswer: reply.healthAnswer,
              limitNoticeAt: reply.limitReached ? DateTime.now() : null,
              limitResetsAt: reply.limitReached ? reply.limitResetsAt : null,
            );
            _freshAssistantIds.add(assistantMessage.id);

            final resultThread = updatedThread.copyWith(
              statusLabel: appL10n.chatStatusReplyReady,
              messages: _withReply(updatedThread.messages, assistantMessage),
              // A new chat stopped by the limit is not stored by the server:
              // its id names nothing, so the thread does not take it.
              backendConversationId: reply.limitReached &&
                      updatedThread.backendConversationId == null
                  ? null
                  : reply.backendConversationId,
            );
            _replaceThread(conversationId, resultThread);
            _openedConversationIds.add(conversationId);
            _persistUnsyncedRefused();
            notifyListeners();

            return Result.success(resultThread);
          },
        );
      },
    );
  }

  /// The backend pet a message goes to: [petId] when the chat has one and the
  /// server knows that pet; otherwise the pet [petName] points to (see
  /// [_resolveDefaultPetId]).
  Future<Result<String>> _backendPetId({
    String? petId,
    required String petName,
  }) async {
    if (petId != null && petId.isNotEmpty && _serverKnows(petId)) {
      return Result.success(petId);
    }
    return _resolveDefaultPetId(petName);
  }

  /// False only when the profiles read says this pet is not on the server (one
  /// saved on this phone that never reached it): then it is created by name.
  /// Unknown (still loading, offline) counts as known.
  bool _serverKnows(String petId) {
    if (!_sharePets) return true;
    final synced = PetDemoStore.instance.syncedPetNamesById();
    return synced == null || synced.containsKey(petId);
  }

  Future<Result<String>> _resolveDefaultPetId(String petName) async {
    // Two pets with the same name: the name cannot say which one is meant, and a
    // wrong guess would send the message to the other animal.
    if (_isAmbiguousName(petName)) {
      return Result.failure<String>(
        AppNetworkError(
          code: 'pet_name_ambiguous',
          message: appL10n.chatErrorPetBootstrap,
        ),
      );
    }
    final cachedPetId = _petIdByName[petName];
    if (cachedPetId != null) {
      return Result.success(cachedPetId);
    }

    // A pet the profiles read already confirmed on the server: no need to ask
    // the backend for the list again just to find its id.
    if (_sharePets) {
      final synced = PetDemoStore.instance.syncedPetNamesById();
      final local = PetDemoStore.instance.byName(petName);
      if (synced != null && local != null && synced.containsKey(local.id)) {
        _petIdByName[petName] = local.id;
        return Result.success(local.id);
      }
    }

    // The pet's real species (Italian label, e.g. "Uccello") — the backend's
    // normalize_species() already maps these labels to canonical families.
    // A hardcoded 'dog' here used to bootstrap every never-before-chatted
    // pet on the backend as a dog, regardless of its real species.
    final fallbackSpecies =
        PetDemoStore.instance.byName(petName)?.species ?? 'Altro';
    final result = await _remote.ensureDefaultPetId(
      fallbackName: petName,
      fallbackSpecies: fallbackSpecies,
    );
    return result.fold(
      onFailure: (error) => Result.failure<String>(error),
      onSuccess: (petId) {
        _petIdByName[petName] = petId;
        return Result.success(petId);
      },
    );
  }

  // --- A new chat the limit stopped (the server does not store it) -------------------------
  //
  // At the cap the server answers with the notice but does not create a chat that holds only
  // the refused question (send_chat_message: no empty chats). The thread then lives only in
  // memory, and the owner's question and the notice vanished with the app. They are kept on
  // this phone (private app storage, emptied at sign-out with the other caches) until the chat
  // reaches the server (its next successful message gives it an id) or is deleted.

  static const _unsyncedRefusedCache = OwnerJsonCache('chat_refused');

  void _persistUnsyncedRefused() {
    final ownerId = _ownerIdProvider();
    if (ownerId == null || !_configLoader.load().hasApiBaseUrl) return;
    final rows = <Map<String, dynamic>>[
      for (final thread in _threads)
        if (thread.backendConversationId == null &&
            thread.petId != null &&
            thread.messages.isNotEmpty &&
            thread.messages.last.isLimitNotice)
          {
            'id': thread.id,
            'title': thread.title,
            'pet_id': thread.petId,
            'pet_name': thread.petName,
            'messages': [
              for (final message in thread.messages)
                {
                  'id': message.id,
                  'user': message.author == ChatMessageAuthor.user,
                  'text': message.text,
                  'time_label': message.timeLabel,
                  'notice_at': message.limitNoticeAt?.toIso8601String(),
                  'resets_at': message.limitResetsAt?.toIso8601String(),
                },
            ],
          },
    ];
    unawaited(_unsyncedRefusedCache.write(ownerId, rows));
  }

  Future<List<ChatConversationDetail>> _readUnsyncedRefused(String ownerId) async {
    final rows = await _unsyncedRefusedCache.read(ownerId) ?? const [];
    final threads = <ChatConversationDetail>[];
    for (final row in rows) {
      try {
        final rawMessages = (row['messages'] as List<dynamic>).cast<Map>();
        final messages = [
          for (final raw in rawMessages)
            ChatMessage(
              id: raw['id'] as String,
              author: raw['user'] == true
                  ? ChatMessageAuthor.user
                  : ChatMessageAuthor.assistant,
              text: raw['text'] as String,
              timeLabel: raw['time_label'] as String? ?? '',
              limitNoticeAt: DateTime.tryParse(raw['notice_at'] as String? ?? ''),
              limitResetsAt: DateTime.tryParse(raw['resets_at'] as String? ?? ''),
            ),
        ];
        if (messages.isEmpty) continue;
        threads.add(
          ChatConversationDetail(
            id: row['id'] as String,
            title: row['title'] as String,
            petName: row['pet_name'] as String,
            petId: row['pet_id'] as String,
            statusLabel: appL10n.chatStatusReplyReady,
            messages: messages,
          ),
        );
      } catch (_) {
        continue; // an unreadable row is dropped, never a failed start
      }
    }
    return threads;
  }

  /// Forgets everything that belongs to the account whose chats were loaded.
  void _dropAccountData() {
    _threads.clear();
    _openedConversationIds.clear();
    _freshAssistantIds.clear();
    _petIdByName.clear();
    _ambiguousNames.clear();
    _loadingMessages.clear();
    _messagesLoadFailed.clear();
    _hydratedOwnerId = null;
  }

  void reset() {
    _generation++;
    _hydrating = null;
    _hydratingOwnerId = null;
    _dropAccountData();
    // The fake demo conversations only make sense without a backend; with
    // one configured the store starts empty and [ensureHydrated] fills it
    // with the signed-in owner's real history.
    if (!_configLoader.load().hasApiBaseUrl) {
      _threads.addAll(
          ChatSeedData.conversations.map(ChatSeedData.detailForSummary));
    }
    _openedConversationIds.clear();
    _hydratedOwnerId = null;
    notifyListeners();
  }

  ChatConversationSummary _summaryFor(ChatConversationDetail conversation) {
    final lastMessage = conversation.messages.isNotEmpty
        ? conversation.messages.last
        : !conversation.messagesLoaded && conversation.previewText.isNotEmpty
            // Known only from the light list: its preview stands for the last message.
            ? ChatMessage(
                id: _messageId('preview'),
                author: conversation.previewFromAssistant
                    ? ChatMessageAuthor.assistant
                    : ChatMessageAuthor.user,
                text: conversation.previewText,
                timeLabel: _timeLabelFor(conversation.lastActivityAt),
              )
            : ChatMessage(
                id: _messageId('summary'),
                author: ChatMessageAuthor.assistant,
                text: appL10n.chatEmptyThreadPreview,
                timeLabel: appL10n.chatTimeNow,
              );

    final unreadCount = _openedConversationIds.contains(conversation.id)
        ? 0
        : (lastMessage.author == ChatMessageAuthor.assistant ? 1 : 0);

    return ChatConversationSummary(
      id: conversation.id,
      title: conversation.title,
      subtitle: conversation.statusLabel,
      updatedAtLabel: lastMessage.timeLabel,
      unreadCount: unreadCount,
      activePetName: conversation.petName,
      petId: _petIdOf(conversation),
      previewMessage: lastMessage.text,
      lastSender: lastMessage.author == ChatMessageAuthor.assistant
          ? appL10n.chatSenderAssistant
          : appL10n.chatSenderYou,
    );
  }

  // Starts genuinely empty — no pre-scripted assistant/user exchange. A
  // canned "conversation starter" here used to show the same two fake
  // messages on every new chat regardless of what the user actually asked.
  ChatConversationDetail _createConversation({
    String? petId,
    required String petName,
    required String title,
  }) {
    return ChatConversationDetail(
      id: _conversationId(petName),
      title: title,
      petName: petName,
      petId: petId,
      statusLabel: appL10n.chatNewConversation,
      messages: const [],
    );
  }

  void _replaceThread(String id, ChatConversationDetail value) {
    final index = _threads.indexWhere((thread) => thread.id == id);
    if (index == -1) {
      _threads.insert(0, value);
      return;
    }

    _threads[index] = value;
  }

  String _conversationId(String petName) {
    final seed = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    final normalizedPet =
        petName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return 'conv-$normalizedPet-$seed';
  }

  String _messageId(String prefix) {
    final seed = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    return '$prefix-$seed';
  }

  String _clockLabel() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _maybeRetitle(String title, String message) {
    final lowerTitle = title.toLowerCase();
    // Titles saved before localisation (or in another language) carry the
    // Italian marker; the current language's own marker is checked too.
    if (lowerTitle.contains('nuova conversazione') ||
        lowerTitle.contains(appL10n.chatNewConversation.toLowerCase())) {
      final subject = message.length > 34
          ? '${message.substring(0, 34).trim()}...'
          : message;
      return appL10n.chatRetitled(subject);
    }
    return title;
  }

  // The keywords below match what the owner types (demo mode only).
  String _generateReply(String message, String petName) {
    final normalized = message.toLowerCase();

    if (normalized.contains('appetito') ||
        normalized.contains('mang') ||
        normalized.contains('cibo')) {
      return appL10n.chatDemoReplyAppetite(petName);
    }

    if (normalized.contains('vomit') || normalized.contains('diarrea')) {
      return appL10n.chatDemoReplyVomiting;
    }

    if (normalized.contains('vaccin') || normalized.contains('richiamo')) {
      return appL10n.chatDemoReplyVaccine(petName);
    }

    if (normalized.contains('peso') || normalized.contains('dimagr')) {
      return appL10n.chatDemoReplyWeight(petName);
    }

    return appL10n.chatDemoReplyDefault(petName);
  }
}
