import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/billing/presentation/widgets/billing_account_panel.dart';

void main() {
  testWidgets('native builds have no external purchase button', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BillingAccountPanel()),
    ));
    expect(find.byType(OutlinedButton), findsNothing);
    expect(BillingAccountPanel.demoEnabled, isFalse);
  });

  test('without an account page named by the build there is no link', () {
    expect(BillingAccountPanel.accountUrl, isNull);
  });

  test('account links contain no token or platform bypass', () {
    final url = BillingAccountPanel.accountUrlFrom('https://quokkapet.net/account');
    expect(url, isNotNull);
    expect(url!.scheme, 'https');
    expect(url.host, 'quokkapet.net');
    expect(url.path, '/account');
    for (final bad in [
      '',
      'http://quokkapet.net/account',
      'https://example.com/account',
      'https://quokkapet.net/account?token=x',
      'https://quokkapet.net/account#x',
      'https://user@quokkapet.net/account',
      'https://quokkapet.net/other',
    ]) {
      expect(BillingAccountPanel.accountUrlFrom(bad), isNull, reason: bad);
    }
  });
}
