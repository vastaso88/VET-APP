import '../../../l10n/l10n.dart';
import '../data/device_location_service.dart';

/// Why the position of the phone could not be read, and what to do about it.
String locationFailureMessage(AppLocalizations l10n, LocationRequestFailure failure) =>
    switch (failure) {
      LocationRequestFailure.permissionDenied ||
      LocationRequestFailure.permissionDeniedForever =>
        l10n.settingsLocationErrorPermissionDenied,
      LocationRequestFailure.serviceDisabled => l10n.settingsLocationErrorServiceDisabled,
      LocationRequestFailure.timeout => l10n.settingsLocationErrorTimeout,
      LocationRequestFailure.unsupported => l10n.settingsLocationErrorUnsupported,
    };
