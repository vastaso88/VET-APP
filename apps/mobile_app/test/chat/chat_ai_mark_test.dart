import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/domain/chat_models.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:vet_app_mobile/l10n/app_localizations.dart';
import 'package:vet_app_mobile/design_system/atoms/ai_disclosure_badge.dart';

Future<void> _show(WidgetTester tester, ChatMessageAuthor author, {bool ai = false}) =>
    tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ChatMessageBubble(
          message: ChatMessage(
            id: 'm-1',
            author: author,
            text: 'Testo del messaggio',
            timeLabel: 'ieri',
            aiGenerated: ai,
          ),
        ),
      ),
    ));

void main() {
  testWidgets('a reply carries only "Generato da IA": no date, no time', (tester) async {
    await _show(tester, ChatMessageAuthor.assistant, ai: true);
    expect(find.text('Generato da IA'), findsOneWidget);
    expect(find.text('ieri'), findsNothing);
    expect(tester.getRect(find.byType(AiDisclosureBadge)).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('Testo del messaggio', findRichText: true)).top));
  });

  testWidgets('AI label remains above readable reply at 320px 2x', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await _show(tester, ChatMessageAuthor.assistant, ai: true);
    expect(find.byType(AiDisclosureBadge), findsOneWidget);
    expect(tester.getRect(find.byType(AiDisclosureBadge)).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('Testo del messaggio', findRichText: true)).top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the owner keeps the time of their own messages', (tester) async {
    await _show(tester, ChatMessageAuthor.user);
    expect(find.text('ieri'), findsOneWidget);
    expect(find.text('Generato da IA'), findsNothing);
  });
}
