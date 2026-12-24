import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../design_system/tokens/app_colors.dart';
import '../../../../../design_system/tokens/app_radii.dart';
import '../../../../../design_system/tokens/app_spacing.dart';
import '../../../../../design_system/tokens/app_text_styles.dart';
import '../../../../../l10n/l10n.dart';
import '../../../../shared/widgets/min_tap_target.dart';
import '../../../pets/data/pet_demo_store.dart';
import '../../../pets/presentation/widgets/pet_avatar.dart';
import '../../../../app/router/app_router.dart';
import '../../../notifications/presentation/notifications_off_banner.dart';
import '../../data/reminders_repository.dart';
import '../../../../shared/widgets/page_header.dart';

class ReminderPageShell extends StatelessWidget {
  const ReminderPageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.actions = const [],
    this.petName,
    this.petId,
    this.showNotificationsBanner = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final Widget child;
  final bool showNotificationsBanner;

  /// When set (and a matching pet exists), the header shows that pet's own
  /// avatar.
  final String? petName;

  /// The pet's id, preferred over [petName] (two pets may share a name).
  final String? petId;

  @override
  Widget build(BuildContext context) {
    final byId = petId == null ? null : PetDemoStore.instance.byId(petId!);
    final pet = byId ??
        (petName == null || petName!.isEmpty ? null : PetDemoStore.instance.byName(petName!));
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            PageHeader.top,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                padding: EdgeInsets.zero,
                title: title,
                subtitle: subtitle,
                actions: actions,
                showBack: true,
                badge: pet == null
                    ? null
                    : PetRingAvatar(pet: pet, size: PetRingAvatar.headerSize),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Only on the reminders screens that list or edit them, where a
              // reminder that cannot ring matters.
              if (showNotificationsBanner) const NotificationsOffBanner(),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class ReminderKindChip extends StatelessWidget {
  const ReminderKindChip(
      {super.key, required this.label,
      required this.selected,
      required this.onTap,
      this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ReminderChoicePill(
        label: label,
        selected: selected,
        onTap: onTap,
        leading: icon == null
            ? null
            : Icon(icon, size: 18, color: selected ? AppColors.onPrimary : AppColors.text),
      );
}

/// A pill of a row of choices: a fill, no line; the chosen one is solid.
class ReminderChoicePill extends StatelessWidget {
  const ReminderChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// A face or an icon before the name.
  final Widget? leading;

  @override
  Widget build(BuildContext context) => MinTapTarget(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          child: Material(
            color: selected ? AppColors.primary : AppColors.secondarySoft,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(leading == null ? 15 : 7, 5, 14, 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: 7)],
                      Text(
                        label,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: selected ? AppColors.onPrimary : AppColors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Shows a reminder refusal even when the page that caused it has closed.
void showReminderFailure(String message) {
  AppRouter.scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
}

/// Saves and tells whether it worked; on a refusal (no network...) the message
/// is shown and the caller keeps the form open with everything typed.
Future<bool> saveReminderKeepingForm(RemindersRepository repository, ReminderEntry reminder) async {
  try {
    await repository.saveReminder(reminder);
    return true;
  } catch (error) {
    showReminderFailure(
      error is ReminderSyncException ? error.message : appL10n.remindersErrorSaveFailed,
    );
    return false;
  }
}

/// Saves without making the owner wait for the server: the change is already
/// on screen, and a refusal is shown rather than lost.
void saveReminderInBackground(RemindersRepository repository, ReminderEntry reminder) {
  unawaited(repository.saveReminder(reminder).catchError((Object error) {
    showReminderFailure(
      error is ReminderSyncException
          ? error.message
          : appL10n.remindersErrorSaveFailed,
    );
  }));
}
