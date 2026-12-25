import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/features/pets/data/pet_demo_store.dart';
import 'package:vet_app_mobile/features/pets/domain/pet_models.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// Pages on a phone of a given size, with the text size of the phone's settings
/// as the app applies it (app.dart) and the real fonts.

/// The app's fonts and Roboto: the test font is wider than any font.
Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  // The name of the file changes case from a Flutter version to another.
  final files = [
    for (final entity in Directory('$root/bin/cache/artifacts/material_fonts').listSync())
      if (entity is File &&
          RegExp(r'[/\\]roboto-(light|regular|medium|bold|black)\.ttf$', caseSensitive: false)
              .hasMatch(entity.path))
        entity,
  ];
  if (files.isEmpty) fail('No Roboto in Flutter: the pages would be measured with the test font.');
  final roboto = FontLoader('Roboto');
  for (final file in files) {
    roboto.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await roboto.load();
  await loadBundledAppFonts();
}

/// The room left to a page over the bar at the bottom of the shell.
const shellBarHeight = 76.0;

Widget phoneApp(Widget page, {Locale locale = const Locale('it')}) => MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final factor = (mq.size.width / referenceScreenWidth).clamp(0.85, 1.35);
        return MediaQuery(
          data: mq.copyWith(textScaler: AppTextScaler(system: mq.textScaler, appFactor: factor)),
          child: child!,
        );
      },
      home: page,
    );

/// A screen of [size] with the phone's text at [text]; undone after the test.
void setPhone(WidgetTester tester, Size size, {double text = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

/// The words of the texts under [within] that are cut in two (on two lines) or
/// left out by the dots, each with its text.
List<String> wordsNotWhole(WidgetTester tester, Finder within) {
  final paragraphs = tester.allRenderObjects
      .whereType<RenderParagraph>()
      .toSet()
      .intersection(find
          .descendant(of: within, matching: find.byType(RichText), matchRoot: true)
          .evaluate()
          .map((element) => element.renderObject)
          .whereType<RenderParagraph>()
          .toSet());
  final broken = <String>[];
  for (final paragraph in paragraphs) {
    final text = paragraph.text.toPlainText();
    if (paragraph.didExceedMaxLines) broken.add('dots: $text');
    for (final match in RegExp(r'\S+').allMatches(text)) {
      final tops = paragraph
          .getBoxesForSelection(
              TextSelection(baseOffset: match.start, extentOffset: match.end))
          .map((box) => box.top.round())
          .toSet();
      if (tops.length > 1) broken.add('cut: ${match.group(0)} in "$text"');
    }
  }
  return broken;
}

/// What a screen reader calls a button and cannot press: declared a button, not
/// switched off, with no tap action.
List<String> deadButtons(WidgetTester tester) {
  final dead = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isButton &&
        data.flagsCollection.isEnabled != Tristate.isFalse &&
        !data.hasAction(SemanticsAction.tap)) {
      dead.add(data.label);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return dead;
}

/// The sizes and text sizes of the round 54 report.
const reportPhones = <(double width, double text)>[
  (320, 1),
  (360, 1),
  (390, 1),
  (360, 1.3),
  (320, 2),
  (390, 2),
  (412, 2),
];

/// Runs [check] in every language on every one of [reportPhones], on a screen tall
/// enough to have the whole page on it. [where] says which, for the `reason`.
Future<void> onEveryPhone(
  WidgetTester tester,
  Future<void> Function(double width, String where, Locale locale) check,
) async {
  addTearDown(() => AppLocaleHolder.current = const Locale('it'));
  for (final locale in AppLocalizations.supportedLocales) {
    AppLocaleHolder.current = locale;
    for (final (width, text) in reportPhones) {
      setPhone(tester, Size(width, 6000), text: text);
      await check(width, '${locale.languageCode} $width px, text $text', locale);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  }
}

/// Lets what is read and animated at the start of a page settle, with no wait for
/// animations that never end.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> initializeAllDates() async {
  for (final locale in AppLocalizations.supportedLocales) {
    await initializeDateFormatting(locale.languageCode);
  }
}

/// A cat with a name of two words.
final nonnoGigi = PetProfile(
  id: 'pet-cat',
  name: 'Nonno Gigi',
  species: 'Gatto',
  breed: 'Europeo',
  birthDateLabel: '12 mar 2020',
  sex: 'Maschio',
  weightLabel: '4,2 kg',
  medicalNote: '',
  healthBadge: '',
  nextVisitLabel: '',
  avatarEmoji: 'N',
  accentColor: PetDemoStore.optionForSpecies('Gatto').accentColor,
  identityColor: Colors.teal,
);
