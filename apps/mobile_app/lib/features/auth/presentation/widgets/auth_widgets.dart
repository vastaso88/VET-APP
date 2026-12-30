import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/island/island_landscape.dart';
import '../../../../design_system/island/quokka_face.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../language/presentation/widgets/language_selector.dart';
import '../../../../shared/widgets/app_field.dart';

const _kAuthContentMaxWidth = 520.0;

enum AuthBannerStatus {
  info,
  loading,
  success,
  error,
}

/// Every page of the access after the first one (sign in, register, reset):
/// the petrol of the opening page at the top, with the quokka looking out of
/// it, then the title and the form on the page itself, so the primary action
/// is always the first and only button the user sees.
class AuthScreenScaffold extends StatelessWidget {
  const AuthScreenScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.allowBack = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool allowBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: onPetrolOverlay,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PetrolHeader(
                onBack: allowBack && Navigator.of(context).canPop()
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _kAuthContentMaxWidth),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(title, style: AppTextStyles.display.copyWith(fontSize: 28)),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(subtitle!, style: AppTextStyles.body),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Light icons in the phone's status bar over the petrol, in both themes.
const onPetrolOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
);

class _PetrolHeader extends StatelessWidget {
  const _PetrolHeader({required this.onBack});

  final VoidCallback? onBack;

  static const _face = 104.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.brandDeep,
      child: Stack(
        children: [
          // Only the head to the chin: the wave of the page covers the rest.
          Positioned(
            right: AppSpacing.xl,
            bottom: 2,
            child: QuokkaFace(hat: QuokkaHat.of(AppColors.scene.scene), width: _face),
          ),
          Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, AppSpacing.xs, AppSpacing.sm, 0),
                  child: Row(
                    children: [
                      if (onBack != null)
                        IconButton(
                          onPressed: onBack,
                          tooltip: context.l10n.commonBack,
                          color: AppColors.brandPaper,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      const Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: LanguageSelector.onPetrol(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 72),
              IslandWave(color: AppColors.background, height: 34),
            ],
          ),
        ],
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
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.autofillHints,
    this.validator,
    this.serverError,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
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
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        style: TextButton.styleFrom(
            padding: EdgeInsets.zero, minimumSize: Size.zero),
        onPressed: onTap,
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
