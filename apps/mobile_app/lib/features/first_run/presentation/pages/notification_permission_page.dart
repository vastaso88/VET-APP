import 'package:flutter/material.dart';

import '../../../../shared/widgets/pet_loader.dart';

import 'package:permission_handler/permission_handler.dart';

import '../../../../design_system/tokens/app_colors.dart';
import '../../../../design_system/canvas/canvas_artwork.dart';
import '../../../../design_system/tokens/app_spacing.dart';
import '../../../../design_system/tokens/app_text_styles.dart';
import '../../../../l10n/l10n.dart';
import '../../../notifications/application/notification_scheduler.dart';

/// Asks for the OS notification permission right after the tutorial — the
/// natural moment, since the tutorial just explained reminders/vaccine
/// alerts. Optional: "Non ora" pops without requesting anything, so a
/// denial (or an unsupported platform) never blocks the first-run flow.
class NotificationPermissionPage extends StatefulWidget {
  const NotificationPermissionPage({super.key});

  @override
  State<NotificationPermissionPage> createState() => _NotificationPermissionPageState();
}

class _NotificationPermissionPageState extends State<NotificationPermissionPage> {
  bool _requesting = false;

  Future<void> _requestPermission() async {
    if (_requesting) return;
    setState(() => _requesting = true);
    try {
      await Permission.notification.request();
    } catch (_) {
      // Some platforms/targets don't support a native prompt at all — the
      // toggle in Impostazioni still reflects whatever the OS allows.
    }
    NotificationScheduler.instance.requestResync();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.xxl, AppSpacing.page, AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: CanvasArtwork(CanvasArt.calendar, size: 112)),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      context.l10n.firstRunNotificationsTitle,
                      style: AppTextStyles.display.copyWith(fontSize: 30),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.firstRunNotificationsBody,
                    style: AppTextStyles.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _requesting ? null : _requestPermission,
                    child: _requesting
                        ? const SizedBox(width: 20, height: 20, child: PetLoader.small())
                        : Text(context.l10n.firstRunNotificationsEnable, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondarySoft,
                      foregroundColor: AppColors.text,
                      side: BorderSide(color: AppColors.borderStrong),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.firstRunNotificationsLater, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
