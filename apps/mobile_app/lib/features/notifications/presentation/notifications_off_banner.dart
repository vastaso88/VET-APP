import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_radii.dart';
import '../../../design_system/tokens/app_spacing.dart';
import '../../../design_system/tokens/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/permissions/permission_explainer.dart';
import '../application/notification_availability.dart';
import '../application/notification_scheduler.dart';
import '../data/exact_alarms.dart';

/// "Le notifiche sono disattivate: i promemoria non suoneranno" with an
/// "Attiva" button, shown above the reminders while the phone does not let them
/// ring. It looks again whenever it appears and whenever the app comes back to
/// the foreground (e.g. from the system settings), and disappears by itself as
/// soon as notifications are allowed. Nothing is drawn on web and iOS.
class NotificationsOffBanner extends StatefulWidget {
  const NotificationsOffBanner({this.availability, super.key});

  /// Overridable for tests.
  final NotificationAvailability? availability;

  @override
  State<NotificationsOffBanner> createState() => _NotificationsOffBannerState();
}

class _NotificationsOffBannerState extends State<NotificationsOffBanner> {
  late final NotificationAvailability _availability =
      widget.availability ?? NotificationAvailability.instance;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _availability.refresh();
    _lifecycle = AppLifecycleListener(onResume: _availability.refresh);
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _availability.disabled,
      builder: (context, disabled, _) {
        if (!disabled) return const SizedBox.shrink();
        return _Banner(
          icon: Icons.notifications_off_outlined,
          text: context.l10n.remindersNotifOffBanner,
          onPressed: _availability.activate,
        );
      },
    );
  }
}

/// "Gli avvisi possono tardare fino a un'ora" with an "Attiva" button: while Android has not
/// been given the access to exact alarms and something is going to ring. The question asked
/// at the first reminder comes once in the life of the app, and who missed it found the
/// notices late without knowing why (owner, 2 Jan). «Non ora» puts it away until the app
/// starts again. Nothing on web and iOS, nor while notifications are off: there is the
/// other banner for that.
class ExactAlarmsOffBanner extends StatefulWidget {
  const ExactAlarmsOffBanner({
    this.exactAlarms = const ExactAlarms(),
    this.canNotify,
    this.arrivals,
    this.onGranted,
    super.key,
  });

  /// Overridable for tests.
  final ExactAlarms exactAlarms;
  final Future<bool> Function()? canNotify;
  final ValueListenable<List<DateTime>>? arrivals;
  final VoidCallback? onGranted;

  static final ValueNotifier<bool> _putAway = ValueNotifier(false);

  @visibleForTesting
  static void debugReset() => _putAway.value = false;

  @override
  State<ExactAlarmsOffBanner> createState() => _ExactAlarmsOffBannerState();
}

class _ExactAlarmsOffBannerState extends State<ExactAlarmsOffBanner> {
  bool _missing = false;
  AppLifecycleListener? _lifecycle;

  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  late final ValueListenable<List<DateTime>>? _arrivals =
      widget.arrivals ?? (_android ? NotificationScheduler.instance.arrivals : null);

  @override
  void initState() {
    super.initState();
    if (!_android) return;
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_look()));
    unawaited(_look());
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _look() async {
    bool missing;
    try {
      missing = await (widget.canNotify ?? () => Permission.notification.status.isGranted)() &&
          !await widget.exactAlarms.allowed();
    } catch (_) {
      // Cannot tell: no false alarm.
      missing = false;
    }
    if (mounted && missing != _missing) setState(() => _missing = missing);
  }

  Future<void> _ask() async {
    if (!await explainPermission(context, PermissionPurpose.exactAlarms)) {
      ExactAlarmsOffBanner._putAway.value = true;
      return;
    }
    if (await widget.exactAlarms.request()) {
      // What was scheduled inexact until now is scheduled again, exact.
      (widget.onGranted ?? NotificationScheduler.instance.requestResync)();
    }
    await _look();
  }

  @override
  Widget build(BuildContext context) {
    final arrivals = _arrivals;
    if (!_missing || arrivals == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([arrivals, ExactAlarmsOffBanner._putAway]),
      builder: (context, _) => arrivals.value.isEmpty || ExactAlarmsOffBanner._putAway.value
          ? const SizedBox.shrink()
          : _Banner(
              icon: Icons.alarm_rounded,
              text: context.l10n.remindersExactOffBanner,
              onPressed: () => unawaited(_ask()),
            ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.onPressed});

  final IconData icon;
  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadii.large),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.warning),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: AppColors.text)),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                ),
                child: Text(context.l10n.remindersNotifOffAction),
              ),
            ],
          ),
        ),
      );
}
