import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/design_system/atoms/whole_words_text.dart';

void main() {
  Future<RenderParagraph> pump(WidgetTester tester, String text, double width) async {
    await tester.pumpWidget(MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: WholeWordsText(text, style: const TextStyle(fontSize: 26), maxLines: 2),
        ),
      ),
    ));
    return tester.renderObject<RenderParagraph>(find.text(text));
  }

  testWidgets('a word too long for the line makes the title smaller, not cut', (tester) async {
    final paragraph = await pump(tester, 'Veranstaltungen', 300);
    expect(paragraph.textScaler.scale(26), lessThan(26));
    expect(paragraph.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(300));
  });

  testWidgets('a title that fits keeps its size; one word without end stops at 14', (tester) async {
    expect((await pump(tester, 'In meiner Nähe', 300)).textScaler.scale(26), 26);
    expect((await pump(tester, 'x' * 80, 300)).textScaler.scale(26), closeTo(14, 0.01));
  });
}
