import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/widgets/pet_loader.dart';

import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../features/billing/data/subscription_gate.dart';
import '../../../../shared/auth/auth.dart';
import '../../data/auth_repository_factory.dart';
import '../../domain/auth_error_messages.dart';
import '../../domain/auth_link_notice.dart';
import '../../domain/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/resend_confirmation_button.dart';
import 'register_page.dart';
import 'reset_password_page.dart';

/// How long «Sto verificando le credenziali» stands alone before the page says the service is slow.
const loginSlowAfter = Duration(seconds: 6);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.repository});

  /// Defaults to the app's own.
  final AuthRepository? repository;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthRepository _authRepository =
      widget.repository ?? const AuthRepositoryFactory().create();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthBannerStatus? _status;
  String Function(AppLocalizations) _title = (_) => '';
  String Function(AppLocalizations) _message = (_) => '';
  bool _isLoading = false;
  bool _rememberMe = true;
  bool _hasValidated = false;
  bool _offerResend = false;

  @override
  void initState() {
    super.initState();
    // A link from an e-mail that did not work (used, expired, opened elsewhere): say so once.
    final linkProblem = AuthLinkNotice.instance.take();
    if (linkProblem != null) {
      _status = AuthBannerStatus.error;
      _title = (l10n) => l10n.authLoginFailureTitle;
      _message = (_) => localizedAuthMessage(linkProblem);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _hasValidated = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _status = AuthBannerStatus.error;
        _title = (l10n) => l10n.authBannerCheckFieldsTitle;
        _message = (l10n) => l10n.authLoginFieldsInvalidMessage;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _offerResend = false;
      _status = AuthBannerStatus.loading;
      _title = (l10n) => l10n.authLoginLoadingTitle;
      _message = (l10n) => l10n.authLoginLoadingMessage;
    });

    // A slow server is said, not left to be guessed from a message that stands still.
    final slow = Timer(loginSlowAfter, () {
      if (!mounted || !_isLoading) return;
      setState(() => _message = (l10n) => l10n.authLoginSlowMessage);
    });
    final result = await _authRepository.signInWithPassword(
      AuthEmailPasswordCredentials(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
      rememberMe: _rememberMe,
    );
    slow.cancel();

    if (!mounted) return;
    final success = result.fold(
      onSuccess: (_) {
        setState(() {
          _isLoading = false;
          _status = AuthBannerStatus.success;
          _title = (l10n) => l10n.authLoginSuccessTitle;
          _message = (l10n) => l10n.authLoginSuccessMessage;
        });
        return true;
      },
      onFailure: (error) {
        setState(() {
          _isLoading = false;
          _status = AuthBannerStatus.error;
          _title = (l10n) => l10n.authLoginFailureTitle;
          _message = (_) => localizedAuthMessage(error);
          _offerResend = isEmailNotConfirmed(error);
        });
        return false;
      },
    );

    if (success) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      final destination = await const SubscriptionGate().resolveDestination(afterSignIn: true);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        destination,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenScaffold(
      title: context.l10n.authLoginTitle,
      child: Form(
        key: _formKey,
        autovalidateMode:
            _hasValidated ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_status != null)
              AuthStateBanner(
                  status: _status!,
                  title: _title(context.l10n),
                  message: _message(context.l10n)),
            if (_offerResend)
              ResendConfirmationButton(
                email: _emailController.text.trim(),
                resend: _authRepository.resendConfirmation,
                startWaiting: false,
              ),
            AuthInputField(
              controller: _emailController,
              label: context.l10n.authEmailLabel,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return context.l10n.authEmailRequired;
                if (!text.contains('@')) return context.l10n.authEmailInvalid;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AuthInputField(
              controller: _passwordController,
              label: context.l10n.authPasswordLabel,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              validator: (value) {
                final text = value ?? '';
                if (text.isEmpty) return context.l10n.authPasswordRequiredLogin;
                if (text.length < 6) return context.l10n.authPasswordMinLength;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (value) =>
                      setState(() => _rememberMe = value ?? true),
                ),
                Flexible(
                  child: GestureDetector(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: Text(context.l10n.authRememberMe),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AuthFooterLink(
              label: context.l10n.authForgotPasswordLink,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const ResetPasswordPage()),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: PetLoader.small(),
                      )
                    : Text(context.l10n.authLoginButton),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthFooterLink(
              label: context.l10n.authNoAccountRegisterLink,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
