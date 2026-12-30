import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/design_system/atoms/ai_disclosure_badge.dart';
import 'package:vet_app_mobile/features/chat/data/chat_attachment_remote_data_source.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/data/chat_remote_data_source.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/pages/chat_conversation_detail_page.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_fixed_line.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';
import 'package:vet_app_mobile/shared/types/result.dart';

/// The server's daily limit (`mode: user_limit_reached`, 15 questions per chat
/// per day on Pro): a calm notice instead of an answer bubble, and that chat
/// cannot send again today. The other chats stay usable.

const _limitText =
    'In questa chat hai usato tutte le 15 domande di oggi: puoi continuare in '
    "un'altra chat, oppure qui tra circa 9 ore.";
const _closedText =
    'Hai raggiunto il limite del tuo piano: non puoi inviare altre domande finché il conteggio non riparte.';

class _Config extends AppRuntimeConfigLoader {
  const _Config();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
        environment: AppEnvironment.development,
        appName: 'test',
        apiBaseUrl: 'https://api.test',
        supabaseUrl: '',
        supabaseAnonKey: '',
        logLevel: 'INFO',
        enableTelemetry: false,
      );
}

class _Remote implements ChatRemoteDataSource {
  /// Conversations (by the pet the message goes to) that are at the limit.
  final limitedPets = <String>{};

  @override
  Future<Result<ChatSendResult>> sendMessage({
    required String petId,
    String? conversationId,
    required String userMessage,
    String? attachmentId,
    String? clientMessageId,
  }) async {
    final limited = limitedPets.contains(petId);
    return Result.success(
      ChatSendResult(
        content: limited ? _limitText : 'Una risposta',
        aiGenerated: !limited,
        backendConversationId: conversationId ?? 'srv-$petId',
        messageId: 'reply-$petId',
        limitReached: limited,
      ),
    );
  }

  /// What the server already has: nothing (a new chat stopped by the limit is not stored).
  @override
  Future<Result<RemoteConversationPage>> fetchConversationSummaries({
    int limit = 50,
    String? cursor,
  }) async =>
      Result.success(const RemoteConversationPage(items: []));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAttachments implements ChatAttachmentRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ChatMessage _user(String id) => ChatMessage(
      id: id,
      author: ChatMessageAuthor.user,
      text: 'Posso dargli le carote?',
      timeLabel: '10:00',
    );

ChatMessage _notice({required DateTime at, DateTime? resetsAt}) => ChatMessage(
      id: 'notice',
      author: ChatMessageAuthor.assistant,
      text: _limitText,
      timeLabel: '10:01',
      serverId: 'srv-notice',
      limitNoticeAt: at,
      limitResetsAt: resetsAt,
    );

ChatConversationDetail _chat(String id, List<ChatMessage> messages) =>
    ChatConversationDetail(
      id: id,
      title: 'Rex - carote',
      petName: 'Rex',
      statusLabel: '',
      messages: messages,
    );

Future<void> _pumpPage(
    WidgetTester tester, ChatConversationDetail conversation) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: ChatConversationDetailPage(
        conversationId: conversation.id,
        initialConversation: conversation,
        serverConfigured: false,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the answer of POST /chat', () {
    Future<ChatSendResult> send(String mode) async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode({
            'mode': mode,
            'ai_generated': false,
            'reply': {'id': 'r1', 'content': _limitText},
            'conversation': {'id': 'c1', 'title': 'Rex'},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      final result = await HttpChatRemoteDataSource(
              client: client, configLoader: const _Config())
          .sendMessage(petId: 'p1', userMessage: 'ciao');
      return result.fold(
          onSuccess: (value) => value,
          onFailure: (error) => fail(error.message));
    }

    test('a weekly or monthly refusal carries the moment the count starts over',
        () async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode({
            'mode': 'user_limit_reached',
            'ai_generated': false,
            'reply': {
              'id': 'r1',
              'content': _limitText,
              'kind': 'limit_notice',
              'resets_at': '2026-12-18T05:00:00+00:00',
            },
            'conversation': {'id': 'c1', 'title': 'Rex'},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      final result = await HttpChatRemoteDataSource(
              client: client, configLoader: const _Config())
          .sendMessage(petId: 'p1', userMessage: 'ciao');
      final sent = result.fold(
          onSuccess: (value) => value, onFailure: (e) => fail(e.message));

      expect(sent.limitResetsAt, DateTime.utc(2026, 12, 18, 5));
    });

    test(
        'mode user_limit_reached is read as the limit, any other mode is an answer',
        () async {
      expect((await send('user_limit_reached')).limitReached, isTrue);
      expect((await send('answer')).limitReached, isFalse);
      expect((await send('quota_exhausted')).limitReached, isFalse);
    });
  });

  group('the store', () {
    late _Remote remote;
    late ChatDemoStore store;

    setUp(() {
      remote = _Remote();
      store = ChatDemoStore.forTesting(
        remoteDataSource: remote,
        attachmentRemoteDataSource: _NoAttachments(),
        configLoader: const _Config(),
        ownerIdProvider: () => 'owner-a',
        petNamesProvider: () async => {'pet-a': 'Rex', 'pet-b': 'Luna'},
      );
    });

    test('the limit reply is a notice and closes only its own chat, for today',
        () async {
      remote.limitedPets.add('pet-a');
      final limited = store.startConversation(petId: 'pet-a', petName: 'Rex');
      final other = store.startConversation(petId: 'pet-b', petName: 'Luna');

      await store.sendMessage(limited.id, 'ciao');
      await store.sendMessage(other.id, 'ciao');

      final limitedNow = store.conversationById(limited.id)!;
      final otherNow = store.conversationById(other.id)!;
      expect(limitedNow.messages.last.isLimitNotice, isTrue);
      expect(limitedNow.messages.last.text, _limitText);
      expect(limitedNow.sendingClosedByLimit(DateTime.now()), isTrue);
      expect(
        limitedNow
            .sendingClosedByLimit(DateTime.now().add(const Duration(days: 1))),
        isFalse,
        reason: 'the next day the chat is open again',
      );
      // A new chat stopped by the limit is not stored by the server: no id to keep.
      expect(limitedNow.backendConversationId, isNull);

      expect(otherNow.messages.last.isLimitNotice, isFalse);
      expect(otherNow.sendingClosedByLimit(DateTime.now()), isFalse);
      expect(otherNow.backendConversationId, 'srv-pet-b');
    });
    test(
        'a new chat the limit stopped keeps the question and the notice after a restart, '
        'until the chat reaches the server', () async {
      remote.limitedPets.add('pet-a');
      final limited = store.startConversation(petId: 'pet-a', petName: 'Rex');
      await store.sendMessage(limited.id, 'Posso dargli le carote?');
      await Future<void>.delayed(Duration.zero);

      // The app is closed and opened again: a fresh store, the server holds nothing.
      final reopened = ChatDemoStore.forTesting(
        remoteDataSource: remote,
        attachmentRemoteDataSource: _NoAttachments(),
        configLoader: const _Config(),
        ownerIdProvider: () => 'owner-a',
        petNamesProvider: () async => {'pet-a': 'Rex', 'pet-b': 'Luna'},
      );
      await reopened.ensureHydrated();

      final back = reopened.conversationById(limited.id);
      expect(back, isNotNull);
      expect(back!.messages.map((m) => m.text),
          ['Posso dargli le carote?', _limitText]);
      expect(back.messages.last.isLimitNotice, isTrue);
      expect(back.backendConversationId, isNull);

      // The next successful message gives the chat a server id: nothing is kept locally.
      remote.limitedPets.clear();
      await reopened.sendMessage(limited.id, 'Di nuovo');
      await Future<void>.delayed(Duration.zero);
      final again = ChatDemoStore.forTesting(
        remoteDataSource: remote,
        attachmentRemoteDataSource: _NoAttachments(),
        configLoader: const _Config(),
        ownerIdProvider: () => 'owner-a',
        petNamesProvider: () async => {'pet-a': 'Rex', 'pet-b': 'Luna'},
      );
      await again.ensureHydrated();
      expect(again.conversationById(limited.id), isNull);
    });
  });

  group('the conversation page', () {
    testWidgets(
        'a weekly notice keeps the field closed until the reset, and names it',
        (tester) async {
      final reset = DateTime.now().add(const Duration(days: 4));
      final chat = _chat('chat-limit-week', [
        _user('u1'),
        // received three days ago: a daily notice would already be over
        _notice(
            at: DateTime.now().subtract(const Duration(days: 3)),
            resetsAt: reset),
      ]);
      expect(chat.sendingClosedByLimit(DateTime.now()), isTrue);
      expect(chat.sendingClosedByLimit(reset.add(const Duration(minutes: 1))),
          isFalse);

      await _pumpPage(tester, chat);

      expect(find.byType(ChatComposer), findsOneWidget);
      // One notice only: the one in the conversation; no second line above the field.
      expect(find.byType(ChatLimitNotice), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-limit-closed')), findsNothing);
    });

    testWidgets('a weekly notice whose reset has passed leaves the chat open',
        (tester) async {
      await _pumpPage(
        tester,
        _chat('chat-limit-week-over', [
          _user('u1'),
          _notice(
            at: DateTime.now().subtract(const Duration(days: 6)),
            resetsAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ]),
      );

      expect(find.byType(ChatComposer), findsOneWidget);
    });

    testWidgets(
        'shows the notice once, not an answer bubble, and no second line above an open field',
        (tester) async {
      await _pumpPage(
        tester,
        _chat('chat-limit-today', [_user('u1'), _notice(at: DateTime.now())]),
      );

      expect(find.byType(ChatLimitNotice), findsOneWidget);
      expect(find.text(_limitText), findsOneWidget);
      expect(find.byType(AiDisclosureBadge), findsNothing);
      expect(find.byType(ChatComposer), findsOneWidget);
      expect(find.byKey(const ValueKey('chat-limit-closed')), findsNothing);
      expect(find.text(_closedText), findsNothing);
      expect(find.byType(ChatFixedLine), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('at the limit the field still accepts typing and sends', (tester) async {
      await _pumpPage(
        tester,
        _chat('chat-limit-type', [_user('u1'), _notice(at: DateTime.now())]),
      );

      final field = find.descendant(
          of: find.byType(ChatComposer), matching: find.byType(TextField));
      await tester.enterText(field, 'Una domanda dopo il cambio di piano');
      await tester.pump();
      expect(find.text('Una domanda dopo il cambio di piano'), findsOneWidget);
      // The send button is live (the server decides whether the question goes through).
      final send = find.ancestor(
          of: find.byIcon(Icons.arrow_upward_rounded),
          matching: find.byType(IconButton));
      expect(tester.widget<IconButton>(send).onPressed, isNotNull);
    });

    testWidgets('the composer calls onSend (the page does not block it at the limit)',
        (tester) async {
      String? sent;
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: Scaffold(
          body: ChatComposer(
              hintText: 'Scrivi', petName: 'Rex', onSend: (t, {attachmentId, attachmentImageBytes}) => sent = t),
        ),
      ));
      await tester.enterText(find.byType(TextField), 'Ciao');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
      await tester.pump();
      expect(sent, 'Ciao');
    });

    testWidgets('the notice is read as a notice, not as the assistant',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpPage(
        tester,
        _chat(
            'chat-limit-semantics', [_user('u1'), _notice(at: DateTime.now())]),
      );

      final data = tester
          .getSemantics(find.byKey(const ValueKey('chat-limit-notice-notice')));
      expect(data.label, contains('Avviso'));
      expect(data.label, isNot(contains('Assistente')));
      semantics.dispose();
    });

    testWidgets('a notice from yesterday leaves the chat open', (tester) async {
      await _pumpPage(
        tester,
        _chat('chat-limit-yesterday', [
          _user('u1'),
          _notice(at: DateTime.now().subtract(const Duration(days: 1))),
        ]),
      );

      expect(find.byType(ChatLimitNotice), findsOneWidget);
      expect(find.byType(ChatComposer), findsOneWidget);
      expect(find.text(_closedText), findsNothing);
    });

    testWidgets('a chat without the notice keeps its field', (tester) async {
      await _pumpPage(
        tester,
        _chat('chat-open', [
          _user('u1'),
          const ChatMessage(
            id: 'a1',
            author: ChatMessageAuthor.assistant,
            text: 'Una risposta',
            timeLabel: '10:01',
            aiGenerated: true,
          ),
        ]),
      );

      expect(find.byType(ChatLimitNotice), findsNothing);
      expect(find.byType(ChatComposer), findsOneWidget);
    });
  });
}
