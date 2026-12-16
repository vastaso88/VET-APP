import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../../shared/date/utc_offset_header.dart';
import '../../../shared/errors/app_network_error.dart';
import '../../../shared/types/result.dart';
import '../../billing/data/plan_access_refusal.dart';

/// Parsed slice of the backend's `POST /chat` response that the mobile chat
/// feature actually needs — see `SendChatMessageOutput`
/// (packages/core/application/services/send_chat_message.py) for the full
/// contract.
/// The longest message the backend accepts (apps/api/schemas/chat.py,
/// MAX_USER_MESSAGE_CHARS — a test keeps the two equal).
const chatMaxMessageLength = 8000;

class ChatSendResult {
  const ChatSendResult({
    required this.content,
    required this.aiGenerated,
    required this.backendConversationId,
    this.title,
    this.messageId,
    this.healthAnswer = false,
    this.limitReached = false,
    this.limitResetsAt,
  });

  final String content;
  final bool aiGenerated;
  final String backendConversationId;

  /// `mode: user_limit_reached`: no answer, [content] is the server's sentence
  /// about the daily questions (of the chat or of the plan) being used up.
  final bool limitReached;

  /// With [limitReached] of a weekly or monthly allowance: when the count starts over
  /// (`reply.resets_at`); null on a daily (legacy) refusal.
  final DateTime? limitResetsAt;

  /// `reply.id`: the server's id of the answer, needed to say it did not help.
  final String? messageId;

  /// `health_answer`: the backend classed this answer as being about health.
  final bool healthAnswer;

  /// The conversation's title on the server (it follows an edited first
  /// message when it was the automatic one).
  final String? title;
}

/// One message of a stored backend conversation — see `ChatMessage` in
/// packages/core/domain/conversation/models.py. `role` is "user" or
/// "assistant"; whether a reply was AI-generated isn't persisted.
class RemoteChatMessage {
  const RemoteChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.healthAnswer = false,
    this.notHelpful = false,
    this.clientMessageId,
    this.aiGenerated = false,
    this.limitNotice = false,
    this.limitResetsAt,
  });

  final String id;
  final String role;
  final String content;
  final DateTime? createdAt;
  final bool healthAnswer;
  final bool notHelpful;

  /// The app's own id of a message the owner sent (stored by the server), to recognise it
  /// in the history fetched while the same message was being sent.
  final String? clientMessageId;

  /// Stored `ai_generated` flag (null/absent on old messages = false).
  final bool aiGenerated;

  /// The server marked this reply as the daily-limit notice (`kind: limit_notice`): the thread
  /// shows it as a notice and, when it is today's, keeps the field closed after a restart too.
  final bool limitNotice;

  /// With a weekly or monthly limit notice: when the count starts over (`resets_at`). Null on a
  /// daily (legacy) notice: the field is closed for the rest of that day.
  final DateTime? limitResetsAt;
}

/// A stored backend conversation as returned by `GET /conversations` (which
/// includes the full message history, not just metadata).
class RemoteConversation {
  const RemoteConversation({
    required this.id,
    required this.petId,
    required this.title,
    required this.messages,
  });

  final String id;
  final String petId;
  final String title;
  final List<RemoteChatMessage> messages;
}

/// One row of the chat list (`GET /conversations/summaries`): everything but the
/// messages. [messages] is null while they are not loaded (they come with
/// [ChatRemoteDataSource.fetchConversation] when the owner opens the chat); a
/// server too old for the light list answers `GET /conversations` instead, and
/// then each row already carries its messages.
class RemoteConversationSummary {
  const RemoteConversationSummary({
    required this.id,
    required this.petId,
    required this.title,
    this.lastActivityAt,
    this.lastMessageRole,
    this.lastMessagePreview = '',
    this.messageCount = 0,
    this.messages,
  });

  /// A row made from a whole conversation (the old server's answer).
  factory RemoteConversationSummary.fromFull(RemoteConversation conversation) {
    final last = conversation.messages.lastOrNull;
    return RemoteConversationSummary(
      id: conversation.id,
      petId: conversation.petId,
      title: conversation.title,
      lastActivityAt: last?.createdAt,
      lastMessageRole: last?.role,
      lastMessagePreview: last?.content ?? '',
      messageCount: conversation.messages.length,
      messages: conversation.messages,
    );
  }

  final String id;
  final String petId;
  final String title;
  final DateTime? lastActivityAt;
  final String? lastMessageRole;
  final String lastMessagePreview;
  final int messageCount;
  final List<RemoteChatMessage>? messages;
}

/// A page of the chat list; [nextCursor] is null on the last page.
class RemoteConversationPage {
  const RemoteConversationPage({required this.items, this.nextCursor});

  final List<RemoteConversationSummary> items;
  final String? nextCursor;
}

/// The failure code of [ChatRemoteDataSource.fetchConversationSummaries] when the
/// server does not have the light list yet (an older deployment): the caller
/// falls back to [ChatRemoteDataSource.fetchConversations].
const String conversationSummariesUnsupportedCode =
    'conversation_summaries_unsupported';

abstract class ChatRemoteDataSource {
  /// [clientMessageId] identifies this message across retries: sending it
  /// again after a timeout returns the answer the server already produced.
  Future<Result<ChatSendResult>> sendMessage({
    required String petId,
    String? conversationId,
    required String userMessage,
    String? attachmentId,
    String? clientMessageId,
  });

  /// `POST /conversations/{id}/messages/{messageId}/not-helpful`: the owner says
  /// the answer did not help. Empty body; the backend decides what the next
  /// health answer of the conversation will be. It does not use up one of the
  /// day's questions. Safe to repeat.
  Future<Result<void>> markNotHelpful({
    required String conversationId,
    required String messageId,
  });

  /// `PUT /conversations/{id}/messages/{messageId}`: replaces one of the
  /// owner's messages and everything after it, and returns the new answer
  /// (same shape as [sendMessage]). [messageId] may be the server's id or the
  /// app's own one; [clientMessageId] identifies the edited message across
  /// retries.
  Future<Result<ChatSendResult>> editMessage({
    required String conversationId,
    required String messageId,
    required String userMessage,
    String? clientMessageId,
  });

  /// Resolves a real, backend-known pet id to attach chat messages to.
  /// Pets isn't wired to the backend yet (still demo-only), so this matches
  /// [fallbackName] against the account's existing backend pets by name, or
  /// creates one on the fly if none matches — just enough to unblock a real
  /// chat end-to-end without waiting on the full Pets integration. Matching
  /// by name (not just grabbing the first pet on the account) matters: a
  /// single account can have several local demo pets each chatting
  /// independently, and picking `.first` regardless of which pet the
  /// conversation is actually about silently attributed every message to
  /// whichever pet resolved first.
  Future<Result<String>> ensureDefaultPetId({
    required String fallbackName,
    required String fallbackSpecies,
  });

  Future<Result<void>> deleteConversation(String conversationId);

  /// PATCH /conversations/{id} with the new title.
  Future<Result<String>> renameConversation(
      String conversationId, String title);

  /// GET /conversations/{id}/summary: the veterinary summary, not a diagnosis.
  Future<Result<String>> conversationSummary(String conversationId);

  /// The signed-in owner's stored conversations with their messages
  /// (`GET /conversations`), so chat history survives an app restart.
  Future<Result<List<RemoteConversation>>> fetchConversations();

  /// A page of the chat list without the messages (`GET /conversations/summaries`).
  /// Fails with [conversationSummariesUnsupportedCode] on a server that lacks it.
  Future<Result<RemoteConversationPage>> fetchConversationSummaries({
    int limit = 50,
    String? cursor,
  });

  /// One conversation with its messages (`GET /conversations/{id}`), when the owner
  /// opens it.
  Future<Result<RemoteConversation>> fetchConversation(String conversationId);

  /// Backend pet id -> pet name for the signed-in owner (`GET /pets`), used
  /// to attach restored conversations to the right local pet.
  ///
  /// Since QK-02 the app's chat store no longer calls this when Supabase is
  /// configured: it shares the profiles `PetDemoStore` already reads (one read
  /// at start). It remains the way to read them without Supabase, and what the
  /// chat store's tests use.
  Future<Result<Map<String, String>>> fetchPetNamesById();
}

class HttpChatRemoteDataSource implements ChatRemoteDataSource {
  HttpChatRemoteDataSource({
    http.Client? client,
    AppRuntimeConfigLoader? configLoader,
  })  : _client = client ?? http.Client(),
        _configLoader = configLoader ?? const AppRuntimeConfigLoader();

  final http.Client _client;
  final AppRuntimeConfigLoader _configLoader;

  static const _timeout = Duration(seconds: 25);

  /// Producing an answer can take longer than any other call: the backend
  /// may search the literature (up to ~10-20 s) and then wait for the model
  /// (up to 30 s per call). 25 s used to cut answers the server then stored
  /// anyway (2026-10-07); the page shows "ci sto mettendo più del solito"
  /// well before this.
  static const _chatTimeout = Duration(seconds: 90);

  String get _baseUrl => _configLoader.load().apiBaseUrl;

  Map<String, String> get _headers {
    final token = CurrentUser.accessToken();
    return {
      'Content-Type': 'application/json',
      'Accept-Language': AppLocaleHolder.current.languageCode,
      ...utcOffsetHeader(),
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<Result<ChatSendResult>> sendMessage({
    required String petId,
    String? conversationId,
    required String userMessage,
    String? attachmentId,
    String? clientMessageId,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/chat'),
            headers: _headers,
            body: jsonEncode({
              'pet_id': petId,
              if (conversationId != null) 'conversation_id': conversationId,
              'user_message': userMessage,
              if (attachmentId != null) 'attachment_id': attachmentId,
              if (clientMessageId != null) 'client_message_id': clientMessageId,
              'language': AppLocaleHolder.current.languageCode,
              'response_locale': AppLocaleHolder.current.languageCode,
              ..._countryField(),
            }),
          )
          .timeout(_chatTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        // The backend enforces a max-active-conversations-per-pet limit and
        // reports it as a 400 with a `conversation_limit_reached: <msg>`
        // detail — a normal, expected outcome (not a real failure), so it's
        // surfaced with its own code and the backend's own user-facing
        // message instead of the generic network-error copy below.
        if (_isMessageTooLong(response)) {
          return Result.failure(_messageTooLong());
        }
        final planError = _planError(response);
        if (planError != null) return Result.failure(planError);
        final detail = _extractDetail(response.body);
        if (detail != null && detail.startsWith('conversation_limit_reached')) {
          final colonIndex = detail.indexOf(':');
          return Result.failure(
            AppNetworkError(
              code: 'chat_conversation_limit_reached',
              message: localizedBackendMessage(
                colonIndex == -1
                    ? detail
                    : detail.substring(colonIndex + 1).trim(),
                detail: detail,
              ),
            ),
          );
        }
        return Result.failure(
          AppNetworkError(
            code: 'chat_http_${response.statusCode}',
            message: appL10n.chatErrorContactAssistant,
          ),
        );
      }

      return Result.success(_sendResultFrom(response.body));
    } on TimeoutException {
      return Result.failure<ChatSendResult>(
        AppNetworkError(
          code: 'chat_timeout',
          message: appL10n.chatErrorAssistantTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<ChatSendResult>(
        AppNetworkError(
          code: 'chat_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  /// The owner's country for the server (`country` of `POST /chat` and of an edit): the one of
  /// the language variant chosen in Impostazioni → Lingua (🇮🇹 IT, 🇬🇧 GB, 🇦🇹 AT…), only so
  /// the chat names the laws of that country. Never a position. A variant with no country sends
  /// nothing, and the server goes by the language.
  static Map<String, String> _countryField() {
    final country = AppLocaleHolder.current.countryCode;
    return country == null || country.isEmpty ? const {} : {'country': country};
  }

  static ChatSendResult _sendResultFrom(String body) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final reply = json['reply'] as Map<String, dynamic>;
    final conversation = json['conversation'] as Map<String, dynamic>;
    return ChatSendResult(
      content: reply['content'] as String? ?? '',
      aiGenerated: json['ai_generated'] as bool? ?? false,
      backendConversationId: conversation['id'] as String,
      title: conversation['title'] as String?,
      messageId: reply['id'] as String?,
      healthAnswer: json['health_answer'] as bool? ??
          reply['health_answer'] as bool? ??
          false,
      // A retry comes back `mode: replayed`: the reply's own mark says it is the notice.
      limitReached: json['mode'] == userLimitReachedMode ||
          reply['kind'] == limitNoticeKind,
      limitResetsAt: DateTime.tryParse(reply['resets_at'] as String? ?? ''),
    );
  }

  /// The `mode` of a `POST /chat` answer refused by a daily limit.
  static const userLimitReachedMode = 'user_limit_reached';

  /// The `kind` of a saved reply that is the daily-limit notice (`POST /chat` and the history).
  static const limitNoticeKind = 'limit_notice';

  @override
  Future<Result<void>> markNotHelpful({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse(
              '$_baseUrl/conversations/${Uri.encodeComponent(conversationId)}'
              '/messages/${Uri.encodeComponent(messageId)}/not-helpful',
            ),
            headers: _headers,
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'chat_not_helpful_http_${response.statusCode}',
            message: appL10n.chatNotHelpfulFailed,
          ),
        );
      }
      return Result.success(null);
    } on TimeoutException {
      return Result.failure(
        AppNetworkError(
            code: 'chat_not_helpful_timeout',
            message: appL10n.chatNotHelpfulFailed),
      );
    } catch (error) {
      return Result.failure(
        AppNetworkError(
          code: 'chat_not_helpful_unexpected_error',
          message: appL10n.chatNotHelpfulFailed,
          details: error,
        ),
      );
    }
  }

  @override
  Future<Result<ChatSendResult>> editMessage({
    required String conversationId,
    required String messageId,
    required String userMessage,
    String? clientMessageId,
  }) async {
    try {
      final response = await _client
          .put(
            Uri.parse(
              '$_baseUrl/conversations/${Uri.encodeComponent(conversationId)}'
              '/messages/${Uri.encodeComponent(messageId)}',
            ),
            headers: _headers,
            body: jsonEncode({
              'user_message': userMessage,
              if (clientMessageId != null) 'client_message_id': clientMessageId,
              'language': AppLocaleHolder.current.languageCode,
              ..._countryField(),
            }),
          )
          .timeout(_chatTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (_isMessageTooLong(response)) {
          return Result.failure(_messageTooLong());
        }
        return Result.failure(
          AppNetworkError(
            code: 'chat_edit_http_${response.statusCode}',
            message: appL10n.chatErrorEditFailed,
          ),
        );
      }
      return Result.success(_sendResultFrom(response.body));
    } on TimeoutException {
      return Result.failure<ChatSendResult>(
        AppNetworkError(
          code: 'chat_timeout',
          message: appL10n.chatErrorAssistantTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<ChatSendResult>(
        AppNetworkError(
          code: 'chat_edit_failed',
          message: appL10n.chatErrorEditNetwork,
          details: e,
        ),
      );
    }
  }

  static const _unknownSpeciesFallback = 'Altro';

  static bool _isSpeciesUnknown(http.Response response) {
    try {
      final json = jsonDecode(response.body);
      return json is Map<String, dynamic> && json['code'] == 'species_unknown';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Result<String>> ensureDefaultPetId({
    required String fallbackName,
    required String fallbackSpecies,
  }) async {
    try {
      final listResponse = await _client
          .get(Uri.parse('$_baseUrl/pets'), headers: _headers)
          .timeout(_timeout);
      if (listResponse.statusCode >= 200 && listResponse.statusCode < 300) {
        final json = jsonDecode(listResponse.body) as Map<String, dynamic>;
        final pets = json['pet_profiles'] as List<dynamic>? ?? const [];
        final normalizedFallback = fallbackName.trim().toLowerCase();
        for (final entry in pets) {
          final pet = entry as Map<String, dynamic>;
          final name = (pet['name'] as String?)?.trim().toLowerCase() ?? '';
          if (name == normalizedFallback) {
            return Result.success(pet['id'] as String);
          }
        }
        // No backend pet with this name yet — fall through to create one,
        // rather than reusing an unrelated pet's id.
      }

      Future<http.Response> createWith(String species) => _client
          .post(
            Uri.parse('$_baseUrl/pets'),
            headers: _headers,
            body: jsonEncode({'name': fallbackName, 'species': species}),
          )
          .timeout(_timeout);

      var createResponse = await createWith(fallbackSpecies);
      // The server refuses a species it does not know (422 `species_unknown`):
      // an old or odd local value must not leave the chat without a pet, so it
      // is tried once more as "Altro".
      if (createResponse.statusCode == 422 &&
          fallbackSpecies != _unknownSpeciesFallback &&
          _isSpeciesUnknown(createResponse)) {
        createResponse = await createWith(_unknownSpeciesFallback);
      }
      if (createResponse.statusCode < 200 || createResponse.statusCode >= 300) {
        final planError = _planError(createResponse);
        if (planError != null) return Result.failure(planError);
        return Result.failure(
          AppNetworkError(
            code: 'pet_bootstrap_http_${createResponse.statusCode}',
            message: appL10n.chatErrorPetBootstrap,
          ),
        );
      }
      final createdJson =
          jsonDecode(createResponse.body) as Map<String, dynamic>;
      final petProfile = createdJson['pet_profile'] as Map<String, dynamic>;
      return Result.success(petProfile['id'] as String);
    } on TimeoutException {
      return Result.failure<String>(
        AppNetworkError(
            code: 'pet_bootstrap_timeout',
            message: appL10n.chatErrorRequestTimeout),
      );
    } catch (e) {
      return Result.failure<String>(
        AppNetworkError(
          code: 'pet_bootstrap_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  @override
  @override
  Future<Result<String>> renameConversation(
      String conversationId, String title) async {
    try {
      final response = await _client
          .patch(
            Uri.parse('$_baseUrl/conversations/$conversationId'),
            headers: {..._headers, 'Content-Type': 'application/json'},
            body: jsonEncode({'title': title}),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = _detailOf(response.body);
        return Result.failure<String>(
          AppNetworkError(
            code: 'conversation_rename_http_${response.statusCode}',
            message: detail != null && detail.startsWith('invalid_title')
                ? appL10n.chatErrorTitleEmpty
                : appL10n.chatErrorRenameFailed,
          ),
        );
      }
      // The backend cleans the title; show what it stored, not what was typed.
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Result.success(json['title'] as String? ?? title);
    } catch (e) {
      return Result.failure<String>(
        AppNetworkError(
          code: 'conversation_rename_failed',
          message: appL10n.chatErrorRenameNetwork,
          details: e,
        ),
      );
    }
  }

  @override
  Future<Result<String>> conversationSummary(String conversationId) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/conversations/$conversationId/summary'),
              headers: _headers)
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final quota = quotaExceededMessage(response.body);
        if (quota != null) {
          return Result.failure<String>(
            AppNetworkError(code: 'quota_exceeded', message: quota),
          );
        }
        final detail = _detailOf(response.body);
        final message = switch (detail) {
          final d? when d.startsWith('conversation_empty') =>
            appL10n.chatErrorSummaryEmpty,
          _ when response.statusCode == 502 => appL10n.chatErrorSummaryModel,
          _ => appL10n.chatErrorSummaryFailed,
        };
        return Result.failure<String>(
          AppNetworkError(
            code: detail != null && detail.isNotEmpty
                ? 'conversation_summary_${detail.split(':').first.trim()}'
                : 'conversation_summary_http_${response.statusCode}',
            message: message,
          ),
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Result.success(json['summary'] as String? ?? '');
    } catch (e) {
      return Result.failure<String>(
        AppNetworkError(
          code: 'conversation_summary_failed',
          message: appL10n.chatErrorSummaryNetwork,
          details: e,
        ),
      );
    }
  }

  /// The `detail` text of an error body, or null when there is none.
  static String? _detailOf(String body) => detailOf(body);

  @override
  Future<Result<void>> deleteConversation(String conversationId) async {
    try {
      final response = await _client
          .delete(Uri.parse('$_baseUrl/conversations/$conversationId'),
              headers: _headers)
          .timeout(_timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'conversation_delete_http_${response.statusCode}',
            message: appL10n.chatErrorDeleteFailed,
          ),
        );
      }
      return Result.success<void>(null);
    } on TimeoutException {
      return Result.failure<void>(
        AppNetworkError(
          code: 'conversation_delete_timeout',
          message: appL10n.chatErrorRequestTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<void>(
        AppNetworkError(
          code: 'conversation_delete_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<RemoteConversation>>> fetchConversations() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/conversations'), headers: _headers)
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'conversation_list_http_${response.statusCode}',
            message: appL10n.chatErrorListChats,
          ),
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final items = json['conversations'] as List<dynamic>? ?? const [];
      final conversations = <RemoteConversation>[
        for (final entry in items)
          _conversationFromJson(entry as Map<String, dynamic>),
      ];
      return Result.success(conversations);
    } on TimeoutException {
      return Result.failure<List<RemoteConversation>>(
        AppNetworkError(
          code: 'conversation_list_timeout',
          message: appL10n.chatErrorRequestTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<List<RemoteConversation>>(
        AppNetworkError(
          code: 'conversation_list_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  static RemoteConversation _conversationFromJson(Map<String, dynamic> item) {
    final rawMessages = item['messages'] as List<dynamic>? ?? const [];
    return RemoteConversation(
      id: item['id'] as String,
      petId: item['pet_id'] as String? ?? '',
      title: item['title'] as String? ?? '',
      messages: [
        for (final raw in rawMessages)
          RemoteChatMessage(
            id: (raw as Map<String, dynamic>)['id'] as String? ?? '',
            role: raw['role'] as String? ?? 'assistant',
            content: raw['content'] as String? ?? '',
            createdAt: DateTime.tryParse(raw['created_at'] as String? ?? ''),
            healthAnswer: raw['health_answer'] as bool? ?? false,
            notHelpful: raw['not_helpful'] as bool? ?? false,
            // Messages saved before the field: written by the AI, like the others.
            aiGenerated: raw['ai_generated'] as bool? ?? raw['role'] != 'user',
            clientMessageId: raw['client_message_id'] as String?,
            limitNotice: raw['kind'] == limitNoticeKind,
            limitResetsAt: DateTime.tryParse(raw['resets_at'] as String? ?? ''),
          ),
      ],
    );
  }

  static RemoteConversationSummary _summaryFromJson(Map<String, dynamic> item) {
    return RemoteConversationSummary(
      id: item['id'] as String,
      petId: item['pet_id'] as String? ?? '',
      title: item['title'] as String? ?? '',
      lastActivityAt:
          DateTime.tryParse(item['last_activity_at'] as String? ?? ''),
      lastMessageRole: item['last_message_role'] as String?,
      lastMessagePreview: item['last_message_preview'] as String? ?? '',
      messageCount: (item['message_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<Result<RemoteConversationPage>> fetchConversationSummaries({
    int limit = 50,
    String? cursor,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/conversations/summaries').replace(
        queryParameters: {
          'limit': '$limit',
          if (cursor != null) 'cursor': cursor
        },
      );
      final response =
          await _client.get(uri, headers: _headers).timeout(_timeout);
      if (response.statusCode == 404 || response.statusCode == 405) {
        // An older server reads "summaries" as a conversation id (405: no GET there).
        return Result.failure(
          AppNetworkError(
            code: conversationSummariesUnsupportedCode,
            message: appL10n.chatErrorListChats,
          ),
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'conversation_list_http_${response.statusCode}',
            message: appL10n.chatErrorListChats,
          ),
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final items = json['conversations'] as List<dynamic>? ?? const [];
      return Result.success(
        RemoteConversationPage(
          items: [
            for (final entry in items)
              _summaryFromJson(entry as Map<String, dynamic>),
          ],
          nextCursor: json['next_cursor'] as String?,
        ),
      );
    } on TimeoutException {
      return Result.failure(
        AppNetworkError(
          code: 'conversation_list_timeout',
          message: appL10n.chatErrorRequestTimeout,
        ),
      );
    } catch (e) {
      return Result.failure(
        AppNetworkError(
          code: 'conversation_list_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  @override
  Future<Result<RemoteConversation>> fetchConversation(
      String conversationId) async {
    try {
      final response = await _client
          .get(
            Uri.parse(
                '$_baseUrl/conversations/${Uri.encodeComponent(conversationId)}'),
            headers: _headers,
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'conversation_get_http_${response.statusCode}',
            message: appL10n.chatErrorListChats,
          ),
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Result.success(
        _conversationFromJson(json['conversation'] as Map<String, dynamic>),
      );
    } on TimeoutException {
      return Result.failure(
        AppNetworkError(
          code: 'conversation_get_timeout',
          message: appL10n.chatErrorRequestTimeout,
        ),
      );
    } catch (e) {
      return Result.failure(
        AppNetworkError(
          code: 'conversation_get_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  @override
  Future<Result<Map<String, String>>> fetchPetNamesById() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/pets'), headers: _headers)
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'pet_list_http_${response.statusCode}',
            message: appL10n.chatErrorListPets,
          ),
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final pets = json['pet_profiles'] as List<dynamic>? ?? const [];
      return Result.success({
        for (final entry in pets)
          (entry as Map<String, dynamic>)['id'] as String:
              (entry['name'] as String?) ?? '',
      });
    } on TimeoutException {
      return Result.failure<Map<String, String>>(
        AppNetworkError(
            code: 'pet_list_timeout', message: appL10n.chatErrorRequestTimeout),
      );
    } catch (e) {
      return Result.failure<Map<String, String>>(
        AppNetworkError(
          code: 'pet_list_unexpected_error',
          message: appL10n.chatErrorGeneric,
          details: e,
        ),
      );
    }
  }

  /// The plan-related refusals: 402 `subscription_required` (the trial ended:
  /// the owner is sent to the paywall) and 403 `plan_limit_reached` (the plan
  /// does not allow more pets). Null for any other answer.
  AppNetworkError? _planError(http.Response response) {
    final refusal = planRefusalFromHttp(response.statusCode, response.body);
    if (refusal == null) return null;
    applyPlanRefusal(refusal);
    return AppNetworkError(
      code: switch (refusal.kind) {
        PlanRefusalKind.subscriptionRequired => 'subscription_required',
        PlanRefusalKind.planLimitReached => 'plan_limit_reached',
        PlanRefusalKind.petInMemories => 'pet_in_memories',
      },
      message: refusal.message,
    );
  }

  /// The backend's 422 for a `user_message` over its length limit
  /// (`MAX_USER_MESSAGE_CHARS`): not worth a "Riprova", the same text would
  /// be refused again.
  static bool _isMessageTooLong(http.Response response) {
    if (response.statusCode != 422) return false;
    try {
      final decoded = jsonDecode(response.body);
      final errors = decoded is Map<String, dynamic> ? decoded['detail'] : null;
      if (errors is! List) return false;
      return errors.any(
        (error) =>
            error is Map &&
            error['type'] == 'string_too_long' &&
            error['loc'] is List &&
            (error['loc'] as List).contains('user_message'),
      );
    } catch (_) {
      return false;
    }
  }

  static AppNetworkError _messageTooLong() => AppNetworkError(
        code: 'chat_message_too_long',
        message: appL10n.chatErrorMessageTooLong(chatMaxMessageLength),
      );

  String? _extractDetail(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded['detail'] as String?;
      }
    } catch (_) {
      // Non-JSON body (e.g. a plain-text 502 from an upstream proxy):
      // fall through to the generic error below.
    }
    return null;
  }
}

/// Maps the backend's known `detail` texts/codes to local, translated
/// messages. [raw] is the text to show when it carries a payload (the part
/// after "code: "), [detail] the full detail string (defaults to [raw]).
/// Unknown texts are returned unchanged.
String localizedBackendMessage(String raw, {String? detail}) {
  final full = (detail ?? raw).trim();
  final lower = full.toLowerCase();
  if (lower.startsWith('conversation_limit_reached')) {
    final max = RegExp(r'\((\d+)\)').firstMatch(full)?.group(1) ?? '4';
    return appL10n.chatErrorConversationLimit(max);
  }
  if (lower.startsWith('invalid_title')) return appL10n.chatErrorTitleEmpty;
  if (lower.startsWith('conversation_empty')) {
    return appL10n.chatErrorSummaryEmpty;
  }
  switch (lower) {
    case 'conversation not found':
      return appL10n.chatErrorConversationNotFound;
    case 'message not found':
      return appL10n.chatEditMessageMissing;
  }
  return raw;
}

/// The `detail` string of a backend error body, or null when the body is
/// not JSON or has none.
String? detailOf(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
      return decoded['detail'] as String;
    }
  } catch (_) {
    // Not JSON: no detail.
  }
  return null;
}

/// The owner-facing sentence of a 429 "quota_exceeded" answer (a daily
/// allowance of readings or summaries is used up): the backend
/// writes `detail` as `quota_exceeded: <sentence in the user's language>`.
/// Null for any other body, so callers fall back to their own messages.
String? quotaExceededMessage(String body) {
  const prefix = 'quota_exceeded:';
  final detail = detailOf(body);
  if (detail == null || !detail.startsWith(prefix)) return null;
  final message = detail.substring(prefix.length).trim();
  return message.isEmpty ? null : message;
}
