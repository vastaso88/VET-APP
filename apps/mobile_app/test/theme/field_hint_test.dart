import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/tokens/app_colors.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// An example must not be taken for something already written (col-est-navigazione,
/// 24 Dec: «00184» looked like a postcode the owner had typed).
void main() {
  for (final (name, theme, palette) in [
    ('light', AppTheme.light(), AppPalette.light),
    ('dark', AppTheme.dark(), AppPalette.dark),
  ]) {
    testWidgets('$name: written text and example are far apart, both readable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                const TextField(decoration: InputDecoration(hintText: 'Es. 00184')),
                TextField(controller: TextEditingController(text: 'Modena')),
                DropdownButtonFormField<int>(
                  initialValue: 1,
                  items: const [DropdownMenuItem(value: 1, child: Text('Cane'))],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      final example = tester.widget<Text>(find.text('Es. 00184')).style!;
      final written = tester.widget<EditableText>(find.byType(EditableText).last).style;
      final chosen = DefaultTextStyle.of(tester.element(find.text('Cane').last)).style;
      final fill = theme.inputDecorationTheme.fillColor!;

      expect(written.color, palette.text);
      expect(chosen.color, palette.text);
      expect(example.fontStyle, FontStyle.italic);
      expect(written.fontStyle, isNot(FontStyle.italic));
      expect(_contrast(example.color!, fill), greaterThanOrEqualTo(4.5));
      expect(_contrast(written.color!, fill), greaterThanOrEqualTo(7));
      expect(_contrast(example.color!, written.color!), greaterThanOrEqualTo(2));
    });

    test('$name: a unit beside the number is not drawn as an example', () {
      final field = theme.inputDecorationTheme;
      expect(field.suffixStyle!.fontStyle, isNot(FontStyle.italic));
      expect(field.suffixStyle!.color, isNot(field.hintStyle!.color));
    });
  }

  test('a short notice floats off the bottom edge and reads in both themes', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final notice = theme.snackBarTheme;
      expect(notice.behavior, SnackBarBehavior.floating);
      // One touch frees the button it may lie over.
      expect(notice.showCloseIcon, isTrue);
      final ground = notice.backgroundColor!;
      expect(_contrast(notice.contentTextStyle!.color!, ground), greaterThanOrEqualTo(4.5));
      expect(_contrast(notice.actionTextColor!, ground), greaterThanOrEqualTo(4.5));
    }
  });
}
