import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/chat/presentation/widgets/chat_linked_text.dart';

void main() {
  final opened = <Uri>[];

  Future<List<TextSpan>> spansOf(WidgetTester tester, String line) async {
    opened.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: ChatLinkedText(
          line: line,
          style: const TextStyle(fontSize: 14),
          openLink: (url) async => opened.add(url),
        ),
      ),
    );
    final text = tester.widget<Text>(find.byType(Text));
    return (text.textSpan! as TextSpan).children!.cast<TextSpan>();
  }

  testWidgets('an address opens when touched, without the full stop', (
    tester,
  ) async {
    final spans = await spansOf(
      tester,
      'Leggi **qui**: https://example.com/legge?a=1. Poi scrivimi.',
    );
    expect(
      spans.map((span) => span.text).join(),
      'Leggi qui: https://example.com/legge?a=1. Poi scrivimi.',
    );
    final link = spans.singleWhere((span) => span.recognizer != null);
    expect(link.text, 'https://example.com/legge?a=1');
    (link.recognizer! as TapGestureRecognizer).onTap!();
    expect(opened, [Uri.parse('https://example.com/legge?a=1')]);
  });

  testWidgets('two addresses, one in bold and one in brackets', (tester) async {
    final spans = await spansOf(
      tester,
      '**https://example.com/a** (https://example.com/b)',
    );
    expect(
      [
        for (final span in spans)
          if (span.recognizer != null) span.text,
      ],
      ['https://example.com/a', 'https://example.com/b'],
    );
  });

  testWidgets('only https: anything else stays plain text', (tester) async {
    final spans = await spansOf(
      tester,
      'http://example.com javascript:alert(1) tel:123 https://',
    );
    expect(spans.every((span) => span.recognizer == null), isTrue);
  });

  testWidgets('a line that changes shows the new text', (tester) async {
    await spansOf(tester, 'Prima https://example.com/a');
    final spans = await spansOf(tester, 'Dopo');
    expect(spans.single.text, 'Dopo');
  });
}
