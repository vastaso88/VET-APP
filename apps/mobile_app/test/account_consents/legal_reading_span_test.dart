import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/auth/presentation/pages/legal_text_page.dart';

void main() {
  test('styles explicit headings without changing a single catalog character', () {
    const original = 'Anteprima\r\n\n## Dati e finalità\nUn paragrafo.\n\n2. I tuoi diritti\nTesto café.\n';
    final span = legalReadingSpan(original);
    expect(span.toPlainText(), original);
    final children = span.children!.cast<TextSpan>();
    expect(children.where((child) => child.style != null).map((child) => child.text),
        ['## Dati e finalità\n', '2. I tuoi diritti\n']);
  });
}
