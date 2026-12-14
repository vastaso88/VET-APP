import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/chat/data/chat_attachment_remote_data_source.dart';
import 'package:vet_app_mobile/features/chat/data/chat_demo_store.dart';
import 'package:vet_app_mobile/features/chat/data/chat_remote_data_source.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';
import 'package:vet_app_mobile/shared/errors/app_network_error.dart';
import 'package:vet_app_mobile/shared/types/result.dart';

/// Collaudo round 3, follow-ups (11/12/2026): the app tells the server the owner's country (the
/// one of the language variant, for the laws the chat names), and reads the server's mark of the
/// daily-limit notice on a saved reply (`kind: limit_notice`), so a restart no longer turns the
/// notice into an answer bubble with the field open.

const _limitText = 'In questa chat hai usato tutte le 15 domande di oggi.';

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

Map<String, dynamic> _sendBody({String mode = 'natural', String? kind}) => {
      'mode': mode,
      'ai_generated': false,
      'reply': {'id': 'r1', 'content': _limitText, 'kind': kind},
      'conversation': {'id': 'c1', 'title': 'Rex'},
    };

class _Recorder {
  final bodies = <Map<String, dynamic>>[];
  Map<String, dynamic> answer = _sendBody();

  HttpChatRemoteDataSource source() => HttpChatRemoteDataSource(
        configLoader: const _Config(),
        client: MockClient((request) async {
          if (request.body.isNotEmpty) {
            bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          }
          return http.Response(
            jsonEncode(answer),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
}

T _value<T>(Result<T> result) =>
    result.fold(onSuccess: (value) => value, onFailure: (error) => fail(error.message));

class _Remote implements ChatRemoteDataSource {
  _Remote(this.messages);

  final List<RemoteChatMessage> messages;

  @override
  Future<Result<RemoteConversationPage>> fetchConversationSummaries({
    int limit = 50,
    String? cursor,
  }) async =>
      Result.failure(
        const AppNetworkError(code: conversationSummariesUnsupportedCode, message: 'old'),
      );

  @override
  Future<Result<List<RemoteConversation>>> fetchConversations() async => Result.success([
        RemoteConversation(id: 'c1', petId: 'p1', title: 'Rex - carote', messages: messages),
      ]);

  @override
  Future<Result<Map<String, String>>> fetchPetNamesById() async => Result.success({'p1': 'Rex'});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAttachments implements ChatAttachmentRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ChatDemoStore> _restored(List<RemoteChatMessage> messages) async {
  final store = ChatDemoStore.forTesting(
    remoteDataSource: _Remote(messages),
    attachmentRemoteDataSource: _NoAttachments(),
    configLoader: const _Config(),
    ownerIdProvider: () => 'u1',
  );
  await store.ensureHydrated();
  return store;
}

void main() {
  final saved = AppLocaleHolder.current;
  tearDown(() => AppLocaleHolder.current = saved);

  group('the owner\'s country', () {
    test('goes with a message and with an edit: the language variant\'s country', () async {
      AppLocaleHolder.current = const Locale('en', 'IT');
      final recorder = _Recorder();
      final source = recorder.source();

      await source.sendMessage(petId: 'p1', userMessage: 'Mangia poco');
      await source.editMessage(conversationId: 'c1', messageId: 'm1', userMessage: 'Beve poco');

      expect(recorder.bodies, hasLength(2));
      for (final body in recorder.bodies) {
        expect(body['country'], 'IT');
        expect(body['language'], 'en');
      }
    });

    test('a variant with no country sends none, never a guess', () async {
      AppLocaleHolder.current = const Locale('it');
      final recorder = _Recorder();

      await recorder.source().sendMessage(petId: 'p1', userMessage: 'Mangia poco');

      expect(recorder.bodies.single.containsKey('country'), isFalse);
    });
  });

  group('the daily-limit notice', () {
    test('a retry comes back "replayed": the reply\'s own mark still says notice', () async {
      final recorder = _Recorder()..answer = _sendBody(mode: 'replayed', kind: 'limit_notice');
      final reply = _value(await recorder.source().sendMessage(petId: 'p1', userMessage: 'x'));
      expect(reply.limitReached, isTrue);

      recorder.answer = _sendBody(mode: 'replayed');
      final answer = _value(await recorder.source().sendMessage(petId: 'p1', userMessage: 'x'));
      expect(answer.limitReached, isFalse);
    });

    test('the history reads the mark of each saved reply', () async {
      final recorder = _Recorder()
        ..answer = {
          'conversation': {
            'id': 'c1',
            'pet_id': 'p1',
            'title': 'Rex',
            'messages': [
              {'id': 'u1', 'role': 'user', 'content': 'Carote?', 'created_at': '2026-12-11T09:00:00Z'},
              {
                'id': 'a1',
                'role': 'assistant',
                'content': _limitText,
                'created_at': '2026-12-11T09:00:05Z',
                'kind': 'limit_notice',
              },
              {'id': 'a2', 'role': 'assistant', 'content': 'Ok', 'kind': null},
            ],
          },
        };

      final conversation = _value(await recorder.source().fetchConversation('c1'));

      expect(conversation.messages.map((m) => m.limitNotice), [false, true, false]);
    });

    test('after a restart today\'s notice is a notice again and the field stays closed', () async {
      final now = DateTime.now();
      final store = await _restored([
        RemoteChatMessage(id: 'u1', role: 'user', content: 'Carote?', createdAt: now.toUtc()),
        RemoteChatMessage(
          id: 'a1',
          role: 'assistant',
          content: _limitText,
          createdAt: now.toUtc(),
          limitNotice: true,
        ),
      ]);

      final chat = store.conversationById('c1')!;
      expect(chat.messages.last.isLimitNotice, isTrue);
      expect(chat.sendingClosedByLimit(now), isTrue);
      // tomorrow the chat opens again
      expect(chat.sendingClosedByLimit(now.add(const Duration(days: 1))), isFalse);
    });

    test('a saved answer without the mark stays an answer', () async {
      final now = DateTime.now();
      final store = await _restored([
        RemoteChatMessage(id: 'a1', role: 'assistant', content: 'Ok', createdAt: now.toUtc()),
      ]);

      final chat = store.conversationById('c1')!;
      expect(chat.messages.last.isLimitNotice, isFalse);
      expect(chat.sendingClosedByLimit(now), isFalse);
    });
  });
}
