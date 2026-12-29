import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/location/domain/coordinates.dart';
import 'package:vet_app_mobile/features/marketplace/data/marketplace_messages_repository.dart';
import 'package:vet_app_mobile/features/marketplace/data/marketplace_repository.dart';
import 'package:vet_app_mobile/features/marketplace/data/marketplace_unread_store.dart';
import 'package:vet_app_mobile/features/marketplace/domain/marketplace_conversation.dart';
import 'package:vet_app_mobile/features/marketplace/domain/marketplace_listing.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/listing_detail_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/marketplace_conversation_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/marketplace_conversations_page.dart';
import 'package:vet_app_mobile/features/marketplace/presentation/pages/marketplace_info_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config.dart';
import 'package:vet_app_mobile/shared/config/app_runtime_config_loader.dart';

class _ConfigWithBackend extends AppRuntimeConfigLoader {
  const _ConfigWithBackend();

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

class _ConfigWithSupabase extends AppRuntimeConfigLoader {
  const _ConfigWithSupabase();

  @override
  AppRuntimeConfig load() => const AppRuntimeConfig(
        environment: AppEnvironment.development,
        appName: 'test',
        apiBaseUrl: 'https://api.test',
        supabaseUrl: 'https://project.example.com',
        supabaseAnonKey: 'key',
        logLevel: 'INFO',
        enableTelemetry: false,
      );
}

Map<String, dynamic> _conversation({
  String id = 'c1',
  String role = 'buyer',
  int unread = 0,
  bool canWrite = true,
  String? closedReason,
}) =>
    {
      'id': id,
      'listing_id': 'ad-1',
      'listing_title': 'Trasportino',
      'role': role,
      'unread_count': unread,
      'can_write': canWrite,
      'closed_reason': closedReason,
      'created_at': '2026-11-07T10:00:00+00:00',
      'last_message_at': '2026-11-07T10:00:00+00:00',
    };

Map<String, dynamic> _message(
  String body, {
  bool mine = true,
  String id = 'm1',
  bool? caution,
}) =>
    {
      'id': id,
      'body': body,
      'mine': mine,
      'created_at': '2026-11-07T10:00:00+00:00',
      if (caution != null) 'caution': caution,
    };

http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Records what the app asks and answers with [handler].
class _Backend {
  _Backend(this.handler);

  final http.Response Function(http.Request request) handler;
  final List<String> calls = [];
  final List<String> bodies = [];

  MarketplaceMessagesRepository repository() => MarketplaceMessagesRepository(
        httpClient: MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          if (request.body.isNotEmpty) bodies.add(request.body);
          return handler(request);
        }),
        configLoader: const _ConfigWithBackend(),
        tokenProvider: () => 'jwt',
      );
}

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: home,
    );

MarketplaceListing _listing({String ownerId = 'seller', bool limited = false}) => MarketplaceListing(
      id: 'ad-1',
      ownerId: ownerId,
      title: 'Trasportino',
      category: ListingCategory.kennelsCarriers,
      condition: ListingCondition.good,
      location: const Coordinates(latitude: 45.46, longitude: 9.19),
      createdAt: DateTime(2026, 11, 7),
      updatedAt: DateTime(2026, 11, 7),
      isLimited: limited,
    );

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() => MarketplaceUnreadStore.instance.reset());

  group('repository', () {
    test('a refused message becomes the exception the page shows', () async {
      Future<Object?> outcome(http.Response answer) async {
        final repository = _Backend((_) => answer).repository();
        try {
          await repository.sendMessage('c1', 'Ciao');
          return null;
        } on Exception catch (error) {
          return error;
        }
      }

      expect(await outcome(_json({'detail': 'x'}, 404)), isA<ConversationNotFoundException>());
      expect(await outcome(_json({'detail': 'x'}, 409)), isA<ConversationClosedException>());
      expect(await outcome(_json({'detail': 'x'}, 500)), isA<MessagesUnavailableException>());
      final limit = await outcome(
        _json({'kind': 'marketplace_new_conversations', 'limit': 10}, 429),
      );
      expect((limit! as NewConversationLimitException).limit, 10);
      // The general request throttle is not the daily limit.
      expect(await outcome(_json({'detail': 'x'}, 429)), isA<MessagesUnavailableException>());
    });

    test('a real build without a session asks nothing', () async {
      final repository = MarketplaceMessagesRepository(
        httpClient: MockClient((_) async => fail('no request expected')),
        configLoader: const _ConfigWithSupabase(),
        tokenProvider: () => null,
      );

      expect(repository.unreadTotal(), throwsA(isA<MessagesUnavailableException>()));
    });

    test('local development without Supabase talks to the local backend', () async {
      String? authorization;
      final repository = MarketplaceMessagesRepository(
        httpClient: MockClient((request) async {
          authorization = request.headers['Authorization'];
          return _json({'unread_total': 4});
        }),
        configLoader: const _ConfigWithBackend(),
        tokenProvider: () => null,
      );

      expect(await repository.unreadTotal(), 4);
      expect(authorization, isNull);
    });

    test('a block made against me reads as an ordinary closed conversation', () {
      final closed = MarketplaceConversation.fromJson(
        _conversation(canWrite: false, closedReason: 'closed'),
      );
      final mine = MarketplaceConversation.fromJson(
        _conversation(canWrite: false, closedReason: 'blocked_by_me'),
      );

      expect(closed.closedReason, ConversationClosedReason.closed);
      expect(mine.closedReason, ConversationClosedReason.blockedByMe);
    });
  });

  group('unread store', () {
    test('sign-out empties it, an answer on its way does not bring it back', () async {
      final backend = _Backend((_) => _json({'unread_total': 3}));
      await MarketplaceUnreadStore.instance.refresh(backend.repository());
      expect(MarketplaceUnreadStore.instance.count.value, 3);

      final pending = MarketplaceUnreadStore.instance.refresh(backend.repository());
      MarketplaceUnreadStore.instance.reset();
      await pending;

      expect(MarketplaceUnreadStore.instance.count.value, 0);
    });

    test('a failed read keeps the last number and does not throw', () async {
      await MarketplaceUnreadStore.instance.refresh(
        _Backend((_) => _json({'unread_total': 2})).repository(),
      );
      await MarketplaceUnreadStore.instance.refresh(
        _Backend((_) => _json({'detail': 'x'}, 500)).repository(),
      );

      expect(MarketplaceUnreadStore.instance.count.value, 2);
    });
  });

  group('ad page', () {
    Future<void> pump(WidgetTester tester, MarketplaceListing listing) async {
      await tester.pumpWidget(
        _app(
          ListingDetailPage(
            listing: listing,
            repository: MarketplaceRepository.inMemory([listing]),
            currentOwnerId: 'buyer',
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('a buyer can write to the seller', (tester) async {
      await pump(tester, _listing());

      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsOneWidget);
    });

    testWidgets('the seller of the ad has no such button', (tester) async {
      await pump(tester, _listing(ownerId: 'buyer'));

      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsNothing);
    });

    testWidgets('someone without a plan has no such button', (tester) async {
      await pump(tester, _listing(limited: true));

      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsNothing);
    });
  });

  group('conversation page', () {
    Future<void> pump(WidgetTester tester, _Backend backend,
        {String? conversationId, String? listingId}) async {
      await tester.pumpWidget(
        _app(
          MarketplaceConversationPage(
            conversationId: conversationId,
            listingId: listingId,
            listingTitle: 'Trasportino',
            repository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);
    }

    testWidgets('the first message opens the conversation, with the warning before it',
        (tester) async {
      final backend = _Backend((request) {
        if (request.method == 'GET') return _json({'conversation': null});
        return _json({'conversation': _conversation(), 'message': _message('Ciao')});
      });
      await pump(tester, backend, listingId: 'ad-1');

      expect(find.byKey(const ValueKey('marketplace-messages-safety-notice')), findsOneWidget);
      expect(backend.calls, ['GET /marketplace/listings/ad-1/conversation']);

      await tester.enterText(find.byKey(const ValueKey('marketplace-messages-field')), '  Ciao ');
      await tester.tap(find.byKey(const ValueKey('marketplace-messages-send')));
      await _settle(tester);

      expect(backend.calls.last, 'POST /marketplace/listings/ad-1/conversations');
      expect(jsonDecode(backend.bodies.single), {'text': 'Ciao'});
      expect(find.text('Ciao'), findsOneWidget);
      expect(find.byKey(const ValueKey('marketplace-messages-safety-notice')), findsOneWidget);
    });

    testWidgets('a longer thread retains its reverse scroll anchor at the latest actual message', (tester) async {
      final backend = _Backend((request) {
        if (request.url.path.endsWith('/read')) return _json({'ok': true});
        if (request.url.path.endsWith('/unread-count')) return _json({'unread_total': 0});
        return _json({
          'conversation': _conversation(role: 'seller'),
          'messages': [
            for (var i = 0; i < 20; i++) _message('Messaggio $i', mine: i.isEven, id: 'm$i'),
          ],
        });
      });
      await pump(tester, backend, conversationId: 'c1');
      final thread = find.byKey(const ValueKey('marketplace-thread-list'));
      expect(tester.widget<ListView>(thread).reverse, isTrue);
      expect(tester.widget<ListView>(thread).shrinkWrap, isFalse);
      expect(find.text('Messaggio 19').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('what people write is shown as it is', (tester) async {
      const markup = '<b>grassetto</b> <a href="https://example.com">x</a>';
      final backend = _Backend((request) {
        if (request.url.path.endsWith('/read')) return _json({'ok': true});
        if (request.url.path.endsWith('/unread-count')) return _json({'unread_total': 0});
        return _json({
          'conversation': _conversation(role: 'seller', unread: 1),
          'messages': [_message(markup, mine: false)],
        });
      });
      await pump(tester, backend, conversationId: 'c1');

      expect(find.text(markup), findsOneWidget);
      expect(backend.calls, contains('POST /marketplace/conversations/c1/read'));
    });

    testWidgets('a contact or a code brings a reminder while writing, and the message goes',
        (tester) async {
      const reminder = ValueKey('marketplace-messages-caution-writing');
      final backend = _Backend((request) => request.method == 'POST'
          ? _json({
              'conversation': _conversation(),
              'message': _message('Il codice: 482913', caution: true),
            })
          : _json({'conversation': _conversation(), 'messages': const <Object>[]}));
      await tester.pumpWidget(
        _app(
          MarketplaceConversationPage(
            conversationId: 'c1',
            listingTitle: 'Trasportino',
            repository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);
      final field = find.byKey(const ValueKey('marketplace-messages-field'));

      await tester.enterText(field, 'Ci vediamo il 25/11/2026 alle 10:30');
      await tester.pump();
      expect(find.byKey(reminder), findsNothing);

      await tester.enterText(field, 'Il codice: 482913');
      await tester.pump();
      expect(find.byKey(reminder), findsOneWidget);
      expect(find.textContaining('Non mandare codici di verifica, password o dati di pagamento'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('marketplace-messages-send')));
      await _settle(tester);
      expect(backend.calls, contains('POST /marketplace/conversations/c1/messages'));
      expect(find.text('Il codice: 482913'), findsOneWidget);
      expect(find.byKey(reminder), findsNothing);
      expect(find.byKey(const ValueKey('marketplace-messages-caution-sent')), findsOneWidget);
    });

    testWidgets('the latest message received with a contact has the reminder under it, once',
        (tester) async {
      final backend = _Backend((_) => _json({
            'conversation': _conversation(),
            'messages': [
              _message('Scrivi a mario@example.com', mine: false, id: 'm1', caution: true),
              _message('Mandami il codice', mine: false, id: 'm2', caution: true),
              _message('Ciao', mine: false, id: 'm3', caution: false),
              // A backend from before says nothing about it.
              _message('Ciao ancora', mine: false, id: 'm4'),
            ],
          }));
      await tester.pumpWidget(
        _app(
          MarketplaceConversationPage(
            conversationId: 'c1',
            listingTitle: 'Trasportino',
            repository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);

      final notice = find.byKey(const ValueKey('marketplace-messages-caution-sent'));
      expect(notice, findsOneWidget);
      final top = tester.getTopLeft(notice).dy;
      expect(top, greaterThan(tester.getTopLeft(find.text('Mandami il codice')).dy));
      expect(top, lessThan(tester.getTopLeft(find.text('Ciao')).dy));
    });

    testWidgets('a closed conversation stays readable and has no field', (tester) async {
      final backend = _Backend((_) => _json({
            'conversation': _conversation(canWrite: false, closedReason: 'closed'),
            'messages': [_message('Prima')],
          }));
      await pump(tester, backend, conversationId: 'c1');

      expect(find.text('Prima'), findsOneWidget);
      expect(find.byKey(const ValueKey('marketplace-messages-field')), findsNothing);
      expect(find.byKey(const ValueKey('marketplace-messages-closed')), findsOneWidget);
    });

    testWidgets('the daily limit is explained and the text is kept', (tester) async {
      final backend = _Backend((request) {
        if (request.method == 'GET') return _json({'conversation': null});
        return _json({'kind': 'marketplace_new_conversations', 'limit': 10}, 429);
      });
      await pump(tester, backend, listingId: 'ad-1');

      await tester.enterText(find.byKey(const ValueKey('marketplace-messages-field')), 'Ciao');
      await tester.tap(find.byKey(const ValueKey('marketplace-messages-send')));
      await _settle(tester);

      expect(find.textContaining('10 nuove conversazioni'), findsOneWidget);
      final field = tester.widget<TextField>(find.byKey(const ValueKey('marketplace-messages-field')));
      expect(field.controller!.text, 'Ciao');
    });

    testWidgets('blocking asks first, then closes the field', (tester) async {
      final backend = _Backend((request) {
        if (request.method == 'POST' && request.url.path.endsWith('/block')) {
          return _json({
            'conversation': _conversation(canWrite: false, closedReason: 'blocked_by_me'),
          });
        }
        return _json({'conversation': _conversation(), 'messages': [_message('Ciao')]});
      });
      await pump(tester, backend, conversationId: 'c1');

      await tester.tap(find.byKey(const ValueKey('marketplace-messages-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blocca utente'));
      await tester.pumpAndSettle();
      expect(backend.calls, isNot(contains('POST /marketplace/conversations/c1/block')));

      await tester.tap(find.byKey(const ValueKey('marketplace-messages-block-confirm')));
      await tester.pumpAndSettle();

      expect(backend.calls, contains('POST /marketplace/conversations/c1/block'));
      expect(find.byKey(const ValueKey('marketplace-messages-field')), findsNothing);
      expect(find.textContaining('Sbloccala'), findsOneWidget);
    });

    testWidgets('reporting says the team will read and sends only the reason', (tester) async {
      final backend = _Backend((request) {
        if (request.url.path.endsWith('/report')) return _json({'ok': true});
        return _json({'conversation': _conversation(), 'messages': [_message('Ciao')]});
      });
      await pump(tester, backend, conversationId: 'c1');

      await tester.tap(find.byKey(const ValueKey('marketplace-messages-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Segnala conversazione'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Il nostro team leggerà'), findsOneWidget);

      await tester.tap(find.text('Truffa'));
      await tester.pumpAndSettle();

      expect(jsonDecode(backend.bodies.single), {'reason': 'scam'});
    });
  });

  group('list of conversations', () {
    testWidgets('shows the unread number and updates the envelope', (tester) async {
      final backend = _Backend((_) => _json({
            'conversations': [
              _conversation(role: 'seller', unread: 2),
              _conversation(id: 'c2', canWrite: false, closedReason: 'closed'),
            ],
            'unread_total': 2,
          }));
      await tester.pumpWidget(
        _app(MarketplaceConversationsPage(repository: backend.repository())),
      );
      await _settle(tester);

      expect(find.text('2'), findsOneWidget);
      expect(find.textContaining('Con un acquirente'), findsOneWidget);
      expect(find.textContaining('Chiusa'), findsOneWidget);
      expect(MarketplaceUnreadStore.instance.count.value, 2);
    });

    testWidgets('an empty list says where conversations will appear', (tester) async {
      final backend = _Backend((_) => _json({'conversations': [], 'unread_total': 0}));
      await tester.pumpWidget(
        _app(MarketplaceConversationsPage(repository: backend.repository())),
      );
      await _settle(tester);

      expect(find.textContaining('Nessuna conversazione'), findsOneWidget);
    });

    testWidgets('a failed load offers to try again', (tester) async {
      final backend = _Backend((_) => _json({'detail': 'x'}, 500));
      await tester.pumpWidget(
        _app(MarketplaceConversationsPage(repository: backend.repository())),
      );
      await _settle(tester);

      expect(find.text('Riprova'), findsOneWidget);
    });
  });

  group('moderation and sellers who cannot answer', () {
    testWidgets('the ad page shows a neutral sentence when no conversation can start',
        (tester) async {
      final backend = _Backend((_) => _json({'conversation': null, 'can_start': false}));
      final listing = _listing();
      await tester.pumpWidget(
        _app(
          ListingDetailPage(
            listing: listing,
            repository: MarketplaceRepository.inMemory([listing]),
            currentOwnerId: 'buyer',
            messagesRepository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);

      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsNothing);
      expect(find.text('Per questo annuncio non è possibile scrivere.'), findsOneWidget);
    });

    testWidgets('an existing conversation keeps the button even when a new one could not start',
        (tester) async {
      final backend = _Backend((_) => _json({'conversation': _conversation(), 'can_start': false}));
      final listing = _listing();
      await tester.pumpWidget(
        _app(
          ListingDetailPage(
            listing: listing,
            repository: MarketplaceRepository.inMemory([listing]),
            currentOwnerId: 'buyer',
            messagesRepository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);

      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsOneWidget);
    });

    test('a restriction by the team is explained with its reason and date', () async {
      final backend = _Backend((_) => _json({
            'code': 'marketplace_restricted',
            'reason': 'scam',
            'since': '2026-11-07T10:00:00+00:00',
          }, 403));
      try {
        await backend.repository().sendMessage('c1', 'Ciao');
        fail('expected a restriction');
      } on MarketplaceRestrictedException catch (error) {
        final text = error.restriction.message();
        expect(text, contains('tentata truffa'));
        expect(text, contains('7 nov 2026'));
        expect(text, contains('Impostazioni → Contattaci'));
      }
    });

    test('my own restriction is read, and none means none', () async {
      final restricted = _Backend((_) => _json({
            'restricted': true,
            'reason': 'spam',
            'since': '2026-11-07T10:00:00+00:00',
          }));
      final free = _Backend((_) => _json({'restricted': false, 'reason': null, 'since': null}));

      expect((await restricted.repository().myRestriction())!.reason, 'spam');
      expect(await free.repository().myRestriction(), isNull);
    });

    testWidgets('a restricted owner reads the conversation and is told why there is no field',
        (tester) async {
      final backend = _Backend((_) => _json({
            'conversation': _conversation(canWrite: false, closedReason: 'restricted'),
            'messages': [_message('Prima')],
          }));
      await tester.pumpWidget(
        _app(
          MarketplaceConversationPage(
            conversationId: 'c1',
            listingTitle: 'Trasportino',
            repository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);

      expect(find.text('Prima'), findsOneWidget);
      expect(find.byKey(const ValueKey('marketplace-messages-field')), findsNothing);
      expect(find.textContaining('team di moderazione'), findsOneWidget);
    });
  });

  group('private deals, safety and reporting (owner decisions 2026-11-08)', () {
    testWidgets('every conversation starts with the advice and says the team may read it',
        (tester) async {
      final backend = _Backend((_) => _json({'conversation': null, 'can_start': true}));
      await tester.pumpWidget(
        _app(
          MarketplaceConversationPage(
            listingId: 'ad-1',
            listingTitle: 'Trasportino',
            repository: backend.repository(),
          ),
        ),
      );
      await _settle(tester);

      expect(find.textContaining('non è parte della compravendita'), findsOneWidget);
      expect(
        find.textContaining('Se la conversazione viene segnalata, il team di Quokka può leggerla.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('marketplace-info-button')), findsOneWidget);
    });

    testWidgets('the info page explains rules, private deals and how to report', (tester) async {
      await tester.pumpWidget(_app(const MarketplaceInfoPage()));
      await tester.pump();

      expect(find.text('Come funziona il Mercatino'), findsOneWidget);
      expect(find.textContaining('solo per maggiorenni'), findsOneWidget);
      final list = find.byKey(const ValueKey('marketplace-info'));
      final scroll = find.descendant(of: list, matching: find.byType(Scrollable));
      // Expand each native section, then verify every original legal topic.
      Future<void> open(String key) async {
        final section = find.byKey(ValueKey(key));
        await tester.scrollUntilVisible(section.hitTestable(), 160, scrollable: scroll, maxScrolls: 50);
        await tester.tap(find.descendant(of: section, matching: find.byType(ExpansionTile)));
        await tester.pumpAndSettle();
      }
      await open('market-info-access');
      expect(find.textContaining('non è parte di nessun accordo'), findsOneWidget);
      await open('market-info-rules');
      for (final clause in [
        "guarda l'oggetto prima di pagare",
        'chiede conferma per cibo, integratori',
        'Termini di Servizio',
      ]) {
        final paragraph = find.textContaining(clause);
        await tester.scrollUntilVisible(paragraph, 180, scrollable: scroll, maxScrolls: 50);
        expect(paragraph, findsOneWidget);
      }
      await open('market-info-messages');
      final report = find.textContaining('scorretto, segnalalo');
      await tester.scrollUntilVisible(report, 180, scrollable: scroll, maxScrolls: 50);
      expect(report, findsOneWidget);
      expect(find.byKey(const ValueKey('market-info-return-listings')), findsNothing);
    });

    testWidgets('without a plan an ad can still be reported, and says it is from a private',
        (tester) async {
      final listing = _listing(limited: true);
      await tester.pumpWidget(
        _app(
          ListingDetailPage(
            listing: listing,
            repository: MarketplaceRepository.inMemory([listing]),
            currentOwnerId: 'buyer',
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('marketplace-report-listing')), findsOneWidget);
      expect(find.byKey(const ValueKey('marketplace-write-to-seller')), findsNothing);
      expect(find.byKey(const ValueKey('listing-private-seller')), findsOneWidget);
    });
  });
}
