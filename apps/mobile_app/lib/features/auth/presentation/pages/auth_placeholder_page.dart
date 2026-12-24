import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/quokka_logo.dart';
import '../../../account/data/device_registry.dart';
import '../../../account_consents/domain/account_consent_models.dart';
import '../../../language/presentation/widgets/language_selector.dart';
import '../widgets/auth_widgets.dart';
import 'legal_text_page.dart';
import 'login_page.dart';
import 'recover_account_page.dart';
import 'register_page.dart';

/// The first page: the logo on its petrol, the two ways in, and the season's
/// shore at the foot of the screen.
class AuthPlaceholderPage extends StatefulWidget {
  const AuthPlaceholderPage({super.key});

  @override
  State<AuthPlaceholderPage> createState() => _AuthPlaceholderPageState();
}

class _AuthPlaceholderPageState extends State<AuthPlaceholderPage> {
  // Kept until the device gets a place again: the app signed this device out because the plan's device
  // limit was reached and a newer device took its place.
  late final bool _signedOutForDeviceLimit = DeviceRegistry.pendingNotice;

  static const _shore = 92.0;
  static const _maxWidth = 420.0;

  /// What the texts and the buttons under the logo take.
  static const _words = 350.0;

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Widget _legalLink(String consentKey, String label) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brandPaper,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        ),
        onPressed: () => _push(LegalTextPage(consentKey: consentKey, title: label)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.brandPaper),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scene = AppColors.scene.scene;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onPetrolOverlay,
      child: Scaffold(
        backgroundColor: AppColors.brandDeep,
        body: Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _Shore(height: _shore),
            ),
            if (scene == IslandScene.christmas) const _Flakes(),
            Positioned.fill(
              bottom: _shore,
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, box) {
                    // A tall hat needs room under the language button.
                    final hat = QuokkaHat.of(scene);
                    final hatRoom = hat != null && hat.isTall ? 0.24 : 0.0;
                    // A short phone keeps everything in sight: the head gives way.
                    final head = math.min(
                      266 * math.min(box.maxWidth, _maxWidth) / islandDesignWidth,
                      [110.0, box.maxHeight * 0.35, (box.maxHeight - _words) / (1.24 + hatRoom)]
                          .reduce(math.max),
                    );
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: _maxWidth),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 28),
                              child: Column(
                                children: [
                                  const Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: LanguageSelector.onPetrol(),
                                  ),
                                  SizedBox(height: head * hatRoom),
                                  Semantics(
                                    label: l10n.appTitle,
                                    image: true,
                                    child: QuokkaFace(hat: hat, width: head),
                                  ),
                                  SizedBox(height: head * 0.07),
                                  QuokkaWordmark.onDark(width: math.max(head * 0.97, 150)),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    l10n.authHubTitle,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.display.copyWith(
                                        fontSize: 22, height: 1.25, color: AppColors.brandPaper),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  if (_signedOutForDeviceLimit) ...[
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(AppSpacing.md),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandPaper,
                                        borderRadius: BorderRadius.circular(AppRadii.large),
                                      ),
                                      child: Text(
                                        l10n.authDeviceLimitNotice,
                                        style:
                                            AppTextStyles.bodySmall.copyWith(color: AppColors.ink),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                  ],
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.sun,
                                        foregroundColor: AppColors.ink,
                                      ),
                                      onPressed: () => _push(const RegisterPage()),
                                      child: Text(l10n.authHubCreateAccount),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.brandPaper,
                                        foregroundColor: AppColors.ink,
                                      ),
                                      onPressed: () => _push(const LoginPage()),
                                      child: Text(l10n.authLoginButton),
                                    ),
                                  ),
                                  TextButton(
                                    style:
                                        TextButton.styleFrom(foregroundColor: AppColors.brandPaper),
                                    onPressed: () => _push(const RecoverAccountPage()),
                                    child: Text(
                                      l10n.authHubRecoverAccount,
                                      style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.brandPaper, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      _legalLink(AccountConsentKeys.privacyPolicy,
                                          l10n.authPrivacyPolicyLabel),
                                      _legalLink(AccountConsentKeys.termsOfService,
                                          l10n.authTermsOfServiceLabel),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The strip of the season's landscape at the foot, on the petrol itself.
class _Shore extends StatelessWidget {
  const _Shore({required this.height});

  static const _horizon = 62.0 + _crown;

  final double height;

  /// The top of the cherry tree, over the strip: petrol on petrol for the rest.
  static const _crown = 10.0;

  @override
  Widget build(BuildContext context) => IslandLandscape(
        height: height + _crown,
        horizon: _horizon,
        shoreScale: 0.62,
        sun: AppColors.scene.scene == IslandScene.base ? const Offset(292, _horizon) : null,
        sunRadius: 22,
        sky: AppColors.brandDeep,
        far: AppColors.brandFar,
      );
}

/// A few still flakes, at Christmas: down the two margins and over the shore,
/// where nothing is written.
class _Flakes extends StatelessWidget {
  const _Flakes();

  /// From the left edge (from the right one when negative) and from the bottom.
  static const _margins = [(12.0, 330.0), (7.0, 214.0), (17.0, 128.0), (-9.0, 268.0), (-16.0, 150.0)];

  /// Over the shore: share of the width, and from the bottom.
  static const _overShore = [(0.36, 74.0), (0.52, 82.0), (0.67, 70.0)];

  @override
  Widget build(BuildContext context) {
    const flake = CircleAvatar(
        key: ValueKey('auth-flake'), radius: 2, backgroundColor: AppColors.brandPaper);
    final width = MediaQuery.sizeOf(context).width;
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (final (x, bottom) in _margins)
            Positioned(
                left: x < 0 ? null : x, right: x < 0 ? -x : null, bottom: bottom, child: flake),
          for (final (x, bottom) in _overShore)
            Positioned(left: width * x, bottom: bottom, child: flake),
        ],
      ),
    );
  }
}
