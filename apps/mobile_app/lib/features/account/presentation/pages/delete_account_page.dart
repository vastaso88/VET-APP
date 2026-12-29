import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_radii.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pet_loader.dart';
import '../../../../l10n/date_formats.dart';
import '../../../../l10n/regional_defaults.dart';
import '../../../age/data/age_store.dart';
import '../../../age/domain/age_status.dart';
import '../../../auth/data/auth_repository_factory.dart';
import '../../../auth/presentation/widgets/auth_widgets.dart';
import '../../../notifications/application/notification_scheduler.dart';
import '../../../pets/data/pet_photo_repository.dart';
import '../../data/account_deletion_remote_data_source.dart';
import '../../data/profile_photo_repository.dart';
import '../widgets/account_page_scaffold.dart';
import 'change_password_page.dart';
import 'export_data_page.dart';
import '../../../../shared/widgets/app_card.dart';

/// Account deletion (required by the App Store, Google Play and GDPR art. 17).
/// The owner must type their password and tick that they understand; the
/// backend then erases their data and the sign-in account.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key, this.deletionSource});

  /// Where the period to change one's mind is read (tests pass a fake).
  final AccountDeletionRemoteDataSource? deletionSource;

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  bool _understood = false;
  bool _deleting = false;
  String? _passwordError;
  String? _failure;

  /// The backend's period to change one's mind (a setting, read from there).
  /// Until it answers, or if it cannot be reached, the default period is
  /// shown, so the note is there from the first frame and the form does not
  /// move when the answer arrives.
  int _graceDays = DeletionStatus.defaultGraceDays;

  /// True once the backend has answered with its period.
  bool _periodFromServer = false;

  /// An account closed for age is erased at once, with no period.
  bool get _hasPeriod => AgeStore.instance.status.band != AgeBand.underMinimum;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPeriod());
  }

  Future<void> _loadPeriod() async {
    if (!_hasPeriod) return;
    final source = widget.deletionSource ?? HttpAccountDeletionRemoteDataSource();
    final result = await source.fetch();
    if (!mounted) return;
    result.fold(
      onSuccess: (status) => setState(() {
        _graceDays = status.graceDays;
        _periodFromServer = true;
      }),
      // The default note stays.
      onFailure: (_) {},
    );
  }

  /// The day the account would be erased if the owner confirmed now.
  DateTime? _erasureDay() =>
      _hasPeriod ? DateTime.now().add(Duration(days: _graceDays)) : null;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete({bool immediate = false}) async {
    if (!_formKey.currentState!.validate() || !_understood || _deleting) return;
    final l10n = context.l10n;
    setState(() {
      _deleting = true;
      _passwordError = null;
      _failure = null;
    });

    final result = await const AuthRepositoryFactory().create().deleteAccount(
          password: _password.text,
          immediate: immediate,
        );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        // Nothing of this account may stay on the phone.
        unawaited(NotificationScheduler.instance.clearAll());
        unawaited(PetPhotoRepository.clearLocalCaches());
        ProfilePhotoRepository.clearLocalCache();
        final navigator = Navigator.of(context, rootNavigator: true);
        final day = immediate ? null : _erasureDay();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            // The sign-in page opens under it: long enough to read the date.
            duration: const Duration(seconds: 10),
            content: Text(
              day == null
                  ? l10n.accountDeleteDone
                  : l10n.accountDeleteScheduledDone(formatAppDate(day, appNumericDatePattern())),
            ),
          ),
        );
        navigator.pushNamedAndRemoveUntil(AppRouter.auth, (route) => false);
      },
      onFailure: (error) => setState(() {
        _deleting = false;
        if (isWrongPasswordError(error)) {
          _passwordError = l10n.accountPasswordCurrentWrong;
        } else if (error.code == 'reauth_required') {
          // The server found the sign-in too old: ask for the password again.
          _password.clear();
          _passwordError = l10n.accountDeleteReauth;
        } else {
          _failure = l10n.accountDeleteFailed;
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AccountPageScaffold(
      title: l10n.accountDeleteTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...[
            if (_hasPeriod) ...[
              const Center(child: CanvasArtwork(CanvasArt.memoryPlant, size: 78)),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                key: const ValueKey('delete-export-first'),
                onPressed: _deleting ? null : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ExportDataPage()),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide.none,
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.text,
                  minimumSize: const Size.fromHeight(48),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  alignment: Alignment.centerLeft,
                ),
                child: Row(children: [
                  ExcludeSemantics(child: Container(
                    key: const ValueKey('delete-export-art'),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _deleting ? AppColors.surfaceElevated : AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                    ),
                    child: Icon(Icons.download_outlined,
                      color: _deleting ? AppColors.mutedText : AppColors.secondaryStrong, size: 20),
                  )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(l10n.accountExportTitle)),
                  ExcludeSemantics(child: Icon(Icons.chevron_right_rounded, color: AppColors.mutedText)),
                ]),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              borderColor: AppColors.danger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.danger),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.accountDeleteWarningTitle,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.danger,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.accountDeleteWarningBody, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            if (_hasPeriod) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.accountDeletePeriodNote(
                  _graceDays,
                  formatAppDate(_erasureDay()!, appNumericDatePattern()),
                ),
                style: AppTextStyles.body.copyWith(color: AppColors.text),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AuthInputField(
              controller: _password,
              label: l10n.accountDeletePasswordLabel,
              hintText: '',
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              serverError: _passwordError,
              validator: (value) =>
                  (value ?? '').isEmpty ? l10n.accountDeletePasswordRequired : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _understood,
              onChanged: _deleting ? null : (value) => setState(() => _understood = value ?? false),
              title: Text(l10n.accountDeleteUnderstood, style: AppTextStyles.bodySmall),
            ),
            if (_failure != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_failure!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.danger)),
            ],
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              key: const ValueKey('delete-cancel'),
              onPressed: _deleting ? null : () => Navigator.of(context).maybePop(),
              child: Text(l10n.commonCancel),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const ValueKey('delete-account-confirm'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.onPrimary,
              ),
              onPressed: _understood && !_deleting ? () => unawaited(_delete()) : null,
              child: _deleting ? const PetLoader.small() : Text(l10n.accountDeleteSubmit),
            ),
            if (_periodFromServer)
              TextButton(
                onPressed: _understood && !_deleting ? () => unawaited(_delete(immediate: true)) : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: Text(l10n.accountDeleteNowLink),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
