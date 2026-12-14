import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../../../shared/auth/current_user.dart';
import '../../../shared/config/app_runtime_config_loader.dart';
import '../../../shared/errors/app_network_error.dart';
import '../../../shared/types/result.dart';
import '../../age/domain/age_status.dart';
import '../domain/billing_models.dart';
import '../domain/subscription_status.dart';

abstract class SubscriptionRemoteDataSource {
  Future<Result<SubscriptionStatus>> fetchStatus();

  Future<Result<SubscriptionStatus>> selectPlan(PlanTier plan);
}

class HttpSubscriptionRemoteDataSource implements SubscriptionRemoteDataSource {
  HttpSubscriptionRemoteDataSource({
    http.Client? client,
    AppRuntimeConfigLoader? configLoader,
  })  : _client = client ?? http.Client(),
        _shared = client == null,
        _configLoader = configLoader ?? const AppRuntimeConfigLoader();

  final http.Client _client;
  final AppRuntimeConfigLoader _configLoader;

  /// True for the app's own instances (no injected client): they share one
  /// request in flight per account, so the shell, the access gate and the
  /// plan store asking at the same moment at start-up make one call, not
  /// three (collaudo giro 24, phone).
  final bool _shared;
  static final Map<String, Future<Result<SubscriptionStatus>>> _inFlight = {};

  /// A status read a moment ago is reused for a few seconds: the access gate
  /// reads it and the shell asks again right after for the trial reminder
  /// (collaudo giro 27, phone: two calls per start-up). A plan change always
  /// stores its own fresh read here.
  static const _reuseFor = Duration(seconds: 10);
  static final Map<String, ({DateTime at, SubscriptionStatus status})> _recent =
      {};

  /// Test hook: forget shared reads.
  static void clearSharedReads() {
    _inFlight.clear();
    _recent.clear();
  }

  String get _sharedKey => '$_baseUrl|${CurrentUser.accessToken() ?? ''}';

  Result<SubscriptionStatus> _remember(
      String key, Result<SubscriptionStatus> result) {
    result.fold(
      onSuccess: (status) =>
          _recent[key] = (at: DateTime.now(), status: status),
      onFailure: (_) => _recent.remove(key),
    );
    return result;
  }

  static const _timeout = Duration(seconds: 15);

  String get _baseUrl => _configLoader.load().apiBaseUrl;

  Map<String, String> get _headers {
    final token = CurrentUser.accessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<Result<SubscriptionStatus>> fetchStatus() {
    if (!_shared) return _fetchStatusNow();
    final key = _sharedKey;
    final recent = _recent[key];
    if (recent != null && DateTime.now().difference(recent.at) < _reuseFor) {
      return Future.value(Result.success(recent.status));
    }
    final running = _inFlight[key];
    if (running != null) return running;
    final started = _fetchStatusNow().then((result) => _remember(key, result));
    _inFlight[key] = started;
    started.whenComplete(() {
      if (identical(_inFlight[key], started)) _inFlight.remove(key);
    }).ignore();
    return started;
  }

  Future<Result<SubscriptionStatus>> _fetchStatusNow() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/subscription/status'), headers: _headers)
          .timeout(_timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return Result.failure(
          AppNetworkError(
            code: 'subscription_status_http_${response.statusCode}',
            message: appL10n.billingErrorStatus,
          ),
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Result.success(SubscriptionStatus.fromJson(json));
    } on TimeoutException {
      return Result.failure<SubscriptionStatus>(
        AppNetworkError(
          code: 'subscription_status_timeout',
          message: appL10n.authNetworkTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<SubscriptionStatus>(
        AppNetworkError(
          code: 'subscription_status_unexpected_error',
          message: appL10n.authNetworkUnexpected,
          details: e,
        ),
      );
    }
  }

  /// `age_required` / `guardian_required` from a 403 body, else null.
  String? _ageBlockCode(String body) {
    try {
      final decoded = jsonDecode(body);
      final code = decoded is Map<String, dynamic> ? decoded['code'] : null;
      return code == kAgeRequiredCode || code == kGuardianRequiredCode
          ? code as String
          : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<SubscriptionStatus>> selectPlan(PlanTier plan) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/subscription/select-plan'),
            headers: _headers,
            body: jsonEncode({'plan': plan.name}),
          )
          .timeout(_timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        // 403 for the age rules: the screens turn these two codes into the
        // date-of-birth question / the parent's-authorisation dialog.
        final ageCode =
            response.statusCode == 403 ? _ageBlockCode(response.body) : null;
        return Result.failure(
          AppNetworkError(
            code: ageCode ??
                'subscription_select_plan_http_${response.statusCode}',
            message: appL10n.billingErrorSelectPlan,
          ),
        );
      }

      // A fresh read: a status asked before the change may still be in flight.
      final fresh = await _fetchStatusNow();
      return _shared ? _remember(_sharedKey, fresh) : fresh;
    } on TimeoutException {
      return Result.failure<SubscriptionStatus>(
        AppNetworkError(
          code: 'subscription_select_plan_timeout',
          message: appL10n.authNetworkTimeout,
        ),
      );
    } catch (e) {
      return Result.failure<SubscriptionStatus>(
        AppNetworkError(
          code: 'subscription_select_plan_unexpected_error',
          message: appL10n.authNetworkUnexpected,
          details: e,
        ),
      );
    }
  }
}
