/// What the account has used of its plan's allowances, as `GET /subscription/status` reports it
/// under `usage` (counted by the server from its own counters; this app never counts).
class UsageEntry {
  const UsageEntry({required this.used, required this.limit, required this.resetsOn});

  /// Null when the backend sent something unreadable: the meter is then left out.
  static UsageEntry? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final used = json['used'];
    final limit = json['limit'];
    final resetsOn = DateTime.tryParse(json['resets_on'] as String? ?? '');
    if (used is! int || limit is! int || resetsOn == null) return null;
    return UsageEntry(used: used, limit: limit, resetsOn: resetsOn);
  }

  final int used;
  final int limit;

  /// The day the count starts over, on the owner's clock (the date only).
  final DateTime resetsOn;

  /// 0..1 for the bar; 1 when there is no allowance at all.
  double get fraction => limit <= 0 ? 1 : (used / limit).clamp(0.0, 1.0);

  bool get isNearLimit => limit > 0 && used / limit >= nearLimitShare;

  bool get isUsedUp => limit > 0 && used >= limit;

  /// From this share of an allowance the chat shows a calm note.
  static const nearLimitShare = 0.8;
}

class UsageMeter {
  const UsageMeter({
    required this.questionsWeek,
    required this.questionsMonth,
    required this.deepAnswersMonth,
  });

  static UsageMeter? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final week = UsageEntry.fromJson(json['questions_week']);
    final month = UsageEntry.fromJson(json['questions_month']);
    final deep = UsageEntry.fromJson(json['deep_answers_month']);
    if (week == null || month == null || deep == null) return null;
    return UsageMeter(questionsWeek: week, questionsMonth: month, deepAnswersMonth: deep);
  }

  final UsageEntry questionsWeek;
  final UsageEntry questionsMonth;
  final UsageEntry deepAnswersMonth;
}
