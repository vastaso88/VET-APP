import 'package:flutter/foundation.dart';

import '../domain/memory_notifications.dart';
import '../domain/notification_plan.dart';

/// The notification the owner last tapped, as the id of its reminder, waiting
/// to be handled once the app is up (the shell asks "Fatto?" for it). A tap
/// that started the app is kept until then. One slot: a newer tap replaces an
/// older one that was not handled yet, nothing is queued or replayed.
class NotificationTaps {
  NotificationTaps._();

  static final NotificationTaps instance = NotificationTaps._();

  /// The reminder id of the pending tap, null when there is none.
  final ValueNotifier<String?> pendingReminderId = ValueNotifier<String?>(null);

  /// The memory notification (Ricordi) the owner tapped, waiting for the
  /// shell to open that pet's memorial page.
  final ValueNotifier<MemoryTap?> pendingMemory = ValueNotifier<MemoryTap?>(null);

  /// The medicine course whose dose notification the owner tapped, waiting for
  /// the shell to open the course's page.
  final ValueNotifier<String?> pendingCourseId = ValueNotifier<String?>(null);

  /// The reminder whose «Tra 1 ora» the owner tapped in its notification,
  /// waiting for the shell to put it off.
  final ValueNotifier<String?> pendingPostponeId = ValueNotifier<String?>(null);

  /// The «Tra 1 ora» button of a reminder's notification.
  static const postponeAction = 'postpone_one_hour';

  /// «Fatto»: the question a tap on the notification asks, like every «Fatto»
  /// of the app (it writes the medical record when there is one to write).
  static const doneAction = 'done';

  /// Called with a notification's payload, and the button tapped in it, if any;
  /// anything that does not belong to a reminder, a medicine course or a memory
  /// is ignored.
  void add(String? payload, {String? action}) {
    final memory = MemoryTap.parse(payload);
    if (memory != null) {
      pendingMemory.value = memory;
      return;
    }
    if (payload != null && payload.startsWith(kCoursePayloadPrefix)) {
      final id = payload.substring(kCoursePayloadPrefix.length);
      if (id.isNotEmpty) pendingCourseId.value = id;
      return;
    }
    if (payload == null || !payload.startsWith(kReminderPayloadPrefix)) return;
    final id = payload.substring(kReminderPayloadPrefix.length);
    if (id.isEmpty) return;
    if (action == postponeAction) {
      pendingPostponeId.value = id;
      return;
    }
    pendingReminderId.value = id;
  }

  Future<void> _launchRead = Future<void>.value();

  /// Done when the tap that started the app, if any, has been read (at once
  /// where there is nothing to read). The shell waits for it before asking about
  /// the reminders that fell due, so the tapped one comes first.
  Future<void> get launchRead => _launchRead;

  /// The notifications plugin is reading the tap that started the app. Its
  /// failure is not this one's: the shell goes on all the same.
  void readingLaunch(Future<void> reading) {
    _launchRead = reading.then<void>((_) {}, onError: (Object _) {});
  }

  /// Takes the pending memory tap (so it is handled once).
  MemoryTap? takeMemory() {
    final memory = pendingMemory.value;
    pendingMemory.value = null;
    return memory;
  }

  /// Takes the pending course tap (so it is handled once).
  String? takeCourse() {
    final id = pendingCourseId.value;
    pendingCourseId.value = null;
    return id;
  }

  /// Takes the pending «Tra 1 ora» (so it is handled once).
  String? takePostpone() {
    final id = pendingPostponeId.value;
    pendingPostponeId.value = null;
    return id;
  }

  /// Takes the pending tap (so it is handled once).
  String? take() {
    final id = pendingReminderId.value;
    pendingReminderId.value = null;
    return id;
  }
}
