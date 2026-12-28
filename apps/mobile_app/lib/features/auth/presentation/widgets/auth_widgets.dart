import 'package:flutter/material.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/quokka_logo.dart';
import '../../../language/presentation/widgets/language_selector.dart';
import '../../../../shared/widgets/app_field.dart';

const _kAuthContentMaxWidth = 520.0;

enum AuthBannerStatus {
  info,
  loading,
  success,
  error,
}

/// A single warm card holding title, subtitle and page-specific content.
/// Every auth screen (hub, login, register, reset) shares this shell so the
/// primary action is always the first and only button the user sees.
class AuthScreenScaffold extends StatelessWidget {
  const AuthScreenScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.allowBack = true,
    this.pageTitle,
    this.compactForm = false,
    this.headerArtwork,
    this.centeredArtworkHeader = false,
    this.languageAtBottom = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool allowBack;
  final String? pageTitle;
  final bool compactForm;
  final Widget? headerArtwork;
  final bool centeredArtworkHeader;
  final bool languageAtBottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (ctx, viewport) {
            // Preserve a directly visible language control on compact/short or
            // large-text forms; the spacious welcome/login can use the footer.
            final footerLanguage = languageAtBottom && (pageTitle == null ||
              (viewport.maxHeight >= 820 && viewport.maxWidth >= 380 && MediaQuery.textScalerOf(context).scale(16) <= 21));
            return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (viewport.maxHeight - AppSpacing.lg - AppSpacing.xxl).clamp(0.0, double.infinity).toDouble(),
              ),
              child: Align(
                alignment: compactForm ? Alignment.topCenter : Alignment.center,
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: _kAuthContentMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (compactForm) ...[
                        if (centeredArtworkHeader && headerArtwork != null &&
                            viewport.maxWidth >= 360 && viewport.maxHeight >= 580 &&
                            MediaQuery.textScalerOf(context).scale(14) <= 18) ...[
                          if (allowBack && Navigator.of(context).canPop())
                            IconButton(
                              tooltip: context.l10n.commonBack,
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          Center(child: headerArtwork!),
                          const SizedBox(height: AppSpacing.sm),
                          Semantics(
                            header: true,
                            child: Center(child: Text(title,
                              key: const ValueKey('auth-artwork-heading'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.display.copyWith(fontSize: 33),
                            )),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Center(child: Text(subtitle, textAlign: TextAlign.center,
                              style: AppTextStyles.bodySmall)),
                          ],
                        ] else ...[
                          Row(children: [
                            if (allowBack && Navigator.of(context).canPop()) IconButton(tooltip: context.l10n.commonBack, onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.arrow_back_rounded)),
                            Expanded(child: Text(pageTitle ?? title, style: AppTextStyles.display.copyWith(fontSize: 33))),
                          ]),
                          if (headerArtwork != null && viewport.maxHeight >= 580 && MediaQuery.textScalerOf(context).scale(14) <= 18) ...[
                            const SizedBox(height: AppSpacing.md),
                            Center(child: headerArtwork!),
                          ],
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(subtitle, style: AppTextStyles.bodySmall),
                          ],
                        ],
                        const SizedBox(height: 18),
                      ] else ...[
                      if (pageTitle != null) LayoutBuilder(builder: (context, constraints) {
                        final header = Row(children: [
                          if (allowBack && Navigator.of(context).canPop())
                            IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.arrow_back_rounded)),
                          Expanded(child: Text(pageTitle!, style: AppTextStyles.display)),
                          if (!footerLanguage && constraints.maxWidth >= 320 && MediaQuery.textScalerOf(context).scale(16) <= 23)
                            const Flexible(child: LanguageSelector()),
                        ]);
                        if (!footerLanguage && (constraints.maxWidth < 320 || MediaQuery.textScalerOf(context).scale(16) > 23)) {
                          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            header, const SizedBox(height: 8),
                            const Align(alignment: Alignment.centerRight, child: LanguageSelector()),
                          ]);
                        }
                        return header;
                      }) else if (!footerLanguage) _BrandRow(
                        onBack: allowBack && Navigator.of(context).canPop()
                            ? () => Navigator.of(context).pop()
                            : null,
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            QuokkaHeadRound(size: languageAtBottom && pageTitle == null ? 106 : 82),
                            const SizedBox(height: 18),
                            Text(title, textAlign: TextAlign.center, style: AppTextStyles.display.copyWith(fontSize: 33)),
                            const SizedBox(height: 10),
                            Text(subtitle, textAlign: TextAlign.center, style: AppTextStyles.body),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ],
                      child,
                      if (compactForm || footerLanguage) ...[
                        const SizedBox(height: AppSpacing.lg),
                        const Align(alignment: Alignment.center, child: LanguageSelector()),
                      ],

                    ],
                  ),
                ),
              ),
            ),
          );
          },
        ),
      ),
    );
  }
}

class AuthStateBanner extends StatelessWidget {
  const AuthStateBanner({
    super.key,
    required this.status,
    required this.title,
    required this.message,
  });

  final AuthBannerStatus status;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = switch (status) {
      AuthBannerStatus.info => (
          foreground: AppColors.info,
          icon: Icons.info_rounded,
        ),
      AuthBannerStatus.loading => (
          foreground: AppColors.warning,
          icon: Icons.hourglass_top_rounded,
        ),
      AuthBannerStatus.success => (
          foreground: AppColors.success,
          icon: Icons.check_circle_rounded,
        ),
      AuthBannerStatus.error => (
          foreground: AppColors.danger,
          icon: Icons.error_rounded,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(colors.icon, color: colors.foreground, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppTextStyles.caption.copyWith(
                    color: colors.foreground.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthInputField extends StatefulWidget {
  const AuthInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.autofillHints,
    this.validator,
    this.serverError,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final List<String>? autofillHints;
  final FormFieldValidator<String>? validator;

  /// Error coming from the server (e.g. email already registered), shown
  /// under this field until the owner edits it.
  final String? serverError;

  @override
  State<AuthInputField> createState() => _AuthInputFieldState();
}

class _AuthInputFieldState extends State<AuthInputField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    return AppField(
      label: widget.label,
      child: TextFormField(
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        obscureText: _obscured,
        autofillHints: widget.autofillHints,
        validator: widget.validator,
        decoration: InputDecoration(
          errorText: widget.serverError,
          hintText: widget.hintText,
          suffixIcon: widget.obscureText
              ? IconButton(
                  icon: Icon(_obscured ? Icons.visibility_off : Icons.visibility),
                  tooltip: _obscured
                      ? context.l10n.authPasswordShow
                      : context.l10n.authPasswordHide,
                  onPressed: () => setState(() => _obscured = !_obscured),
                )
              : null,
        ),
      ),
    );
  }
}

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.label,
    required this.onTap,
    this.panel = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool panel;

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        backgroundColor: panel ? AppColors.secondarySoft : null,
      ),
      onPressed: onTap,
      child: Text(
        label,
        textAlign: panel ? TextAlign.center : TextAlign.start,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return panel
        ? SizedBox(width: double.infinity, child: button)
        : Align(alignment: Alignment.centerLeft, child: button);
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null)
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(context.l10n.commonBack),
          ),
        const Spacer(),
        const Flexible(flex: 3, child: LanguageSelector()),
      ],
    );
  }
}