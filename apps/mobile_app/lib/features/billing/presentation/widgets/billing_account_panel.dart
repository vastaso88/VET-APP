import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/l10n.dart';

/// Native purchase links require actual store eligibility and program integration.
/// Device locale, IP and a query parameter are not evidence of a storefront.
class BillingAccountPanel extends StatelessWidget {
  const BillingAccountPanel({super.key});

  static const demoEnabled = bool.fromEnvironment('BILLING_DEMO_ENABLED');

  /// The account page of the site, only when the build names it (`QUOKKA_ACCOUNT_URL`).
  /// quokkapet.net is the static site and has no `/account` page today (Normativa,
  /// 2026-11-27): without the address the panel is not shown, instead of a link to a missing
  /// page. Only https://quokkapet.net/account is accepted, without query or fragment.
  static Uri? get accountUrl => accountUrlFrom(const String.fromEnvironment('QUOKKA_ACCOUNT_URL'));

  @visibleForTesting
  static Uri? accountUrlFrom(String raw) {
    final configured = Uri.tryParse(raw.trim());
    if (configured == null ||
        configured.scheme != 'https' ||
        configured.host != 'quokkapet.net' ||
        configured.path != '/account' ||
        configured.hasQuery ||
        configured.hasFragment ||
        configured.userInfo.isNotEmpty) {
      return null;
    }
    return configured;
  }

  @override
  Widget build(BuildContext context) {
    // On the phone a plan is bought and cancelled in the store: the sentence "it is managed from
    // your account on the site" would be false there, with or without a subscription.
    final url = accountUrl;
    if (!kIsWeb || url == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.billingTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(context.l10n.billingAccountStatusNotice),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              final opened = await launchUrl(
                url,
                mode: LaunchMode.externalApplication,
              );
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.billingOpenAccountError),
                  ),
                );
              }
            },
            child: Text(context.l10n.billingOpenAccount),
          ),
        ],
      ),
    );
  }
}
