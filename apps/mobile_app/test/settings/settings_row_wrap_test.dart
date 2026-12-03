import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_app_mobile/app/theme/app_theme.dart';
import 'package:vet_app_mobile/design_system/app_text_scaler.dart';
import 'package:vet_app_mobile/design_system/responsive.dart';
import 'package:vet_app_mobile/features/billing/data/billing_demo_store.dart';
import 'package:vet_app_mobile/features/billing/domain/billing_models.dart';
import 'package:vet_app_mobile/features/billing/domain/subscription_status.dart';
import 'package:vet_app_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:vet_app_mobile/l10n/l10n.dart';

import '../design_system/real_fonts.dart';

/// Build 47 start-up test: «Abbonamento e pagamenti» broke inside its words
/// («Abbona / mento e / pagame / nti») because the trial line beside it
/// («Prova · scade il 10/12/2026») took the room. A settings row breaks only
/// between words, at every text size the app lets through, in every language.

/// Each word of [finder]'s text sits on one line: a word cut in two has its
/// pieces on different lines (different tops).
void _expectNoWordBroken(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final text = paragraph.text.toPlainText();
  for (final match in RegExp(r'\S+').allMatches(text)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: match.start, extentOffset: match.end),
    );
    final tops = boxes.map((box) => box.top.round()).toSet();
    expect(tops, hasLength(1), reason: '"${match.group(0)}" cut in "$text"');
  }
  expect(paragraph.didExceedMaxLines, isFalse);
}

Widget _app(Locale locale) => MaterialApp(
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
      home: const SettingsPage(),
    );

void main() {
  setUpAll(() async {
    await loadBundledAppFonts();
    for (final locale in AppLocalizations.supportedLocales) {
      await initializeDateFormatting(locale.languageCode);
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    BillingDemoStore.instance.reset();
    AppLocaleHolder.current = const Locale('it');
  });

  final statuses = {
    'prova': SubscriptionStatus(
      trialEndsAt: DateTime.now().toUtc().add(const Duration(days: 14)),
      plan: null,
      isDeveloper: false,
      hasAccess: true,
    ),
    'periodo di test': SubscriptionStatus(
      trialEndsAt: DateTime.utc(2026, 1, 1),
      plan: PlanTier.ultra,
      isDeveloper: false,
      hasAccess: true,
      testPeriod: true,
    ),
  };
  const sizes = {
    '320x568': Size(320, 568),
    '360x640': Size(360, 640),
    '411x731': Size(411, 731),
  };
  // From no enlargement to beyond the cap (AppTextScaler stops at twice).
  const scales = [1.0, 1.3, 2.0, 2.4];

  for (final locale in AppLocalizations.supportedLocales) {
    for (final status in statuses.entries) {
      testWidgets(
          '${locale.languageCode}, ${status.key}: «Abbonamento e pagamenti» breaks between words',
          (tester) async {
        final l10n = lookupAppLocalizations(locale);
        AppLocaleHolder.current = locale;
        BillingDemoStore.instance.applyStatus(status.value);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });
        for (final size in sizes.entries) {
          for (final scale in scales) {
            tester.view.physicalSize = Size(size.value.width, 6000);
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            await tester.pumpWidget(_app(locale));
            await tester.pump(const Duration(milliseconds: 300));
            final title = find.text(l10n.settingsSubscriptionAndPayments);
            if (title.evaluate().isEmpty) {
              await tester.tap(find.text(l10n.settingsSectionSubscription.toUpperCase()));
              await tester.pump();
              await tester.pump(const Duration(seconds: 1));
            }
            expect(title, findsOneWidget, reason: '${size.key} x$scale');
            _expectNoWordBroken(tester, title);
            final row = find.ancestor(of: title, matching: find.byType(OverflowBar));
            final trailing = find.descendant(of: row, matching: find.byType(Text)).last;
            _expectNoWordBroken(tester, trailing);
            expect(tester.takeException(), isNull, reason: '${size.key} x$scale');
            // Fresh page for the next size: the open section is remembered.
            await tester.pumpWidget(const SizedBox());
          }
        }
      });
    }
  }
}
