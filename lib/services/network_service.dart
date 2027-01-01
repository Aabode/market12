import 'dart:async';

import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/core/network/network_status.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Platform connectivity and bounded network-request execution.
///
/// A successful connectivity check does not guarantee that Supabase is
/// reachable. Every request therefore also has a timeout. An explicit offline
/// result fails before a request is started; unknown/platform errors allow the
/// request to proceed so cached data and safe error handling can still work.
class NetworkService {
  NetworkService({
    Connectivity? connectivity,
    this.requestTimeout = const Duration(seconds: 12),
    this.connectivityTimeout = const Duration(seconds: 5),
  }) : _connectivity = connectivity ?? _createConnectivity() {
    final connectivity = _connectivity;
    if (connectivity != null) {
      try {
        _subscription = connectivity.onConnectivityChanged.listen(
          (dynamic result) => _emit(_statusFrom(result)),
          onError: (Object _) => _emit(NetworkStatus.unknown),
        );
      } on Object {
        // Platforms without the plugin still get bounded checks and safe errors.
        _subscription = null;
      }
    }
  }

  static Connectivity? _createConnectivity() {
    try {
      return Connectivity();
    } on Object {
      return null;
    }
  }

  static const String offlineMessage =
      'You are offline. Reconnect and retry to refresh.';
  static const String timeoutMessage =
      'The request timed out. Check your connection and retry.';

  final Connectivity? _connectivity;
  final Duration requestTimeout;
  final Duration connectivityTimeout;
  final StreamController<NetworkStatus> _statusController =
      StreamController<NetworkStatus>.broadcast();
  StreamSubscription<dynamic>? _subscription;

  Stream<NetworkStatus> get status => _statusController.stream;

  Future<NetworkStatus> check() async {
    final connectivity = _connectivity;
    if (connectivity == null) {
      _emit(NetworkStatus.unknown);
      return NetworkStatus.unknown;
    }
    try {
      final dynamic result = await connectivity.checkConnectivity().timeout(
        connectivityTimeout,
      );
      final status = _statusFrom(result);
      _emit(status);
      return status;
    } on Object {
      _emit(NetworkStatus.unknown);
      return NetworkStatus.unknown;
    }
  }

  Future<T> run<T>(
    Future<T> Function() action, {
    Duration? timeout,
  }) async {
    final status = await check();
    if (status == NetworkStatus.offline) {
      throw const AppError(offlineMessage, code: AppError.offlineCode);
    }

    return await runWithTimeout(action, timeout ?? requestTimeout);
  }

  /// Applies the same bounded-request behavior without requiring a platform
  /// connectivity plugin. Also used by the offline/network unit tests.
  static Future<T> runWithTimeout<T>(
    Future<T> Function() action,
    Duration timeout,
  ) async {
    try {
      return await action().timeout(
        timeout,
        onTimeout: () => throw const AppError(
          timeoutMessage,
          code: AppError.timeoutCode,
        ),
      );
    } on AppError {
      rethrow;
    } on TimeoutException {
      throw const AppError(
        timeoutMessage,
        code: AppError.timeoutCode,
      );
    }
  }

  NetworkStatus _statusFrom(dynamic result) {
    if (result is ConnectivityResult) {
      return result == ConnectivityResult.none
          ? NetworkStatus.offline
          : NetworkStatus.online;
    }
    // connectivity_plus 6 may return a list while older integrations return a
    // single value. Accept both without weakening the offline decision.
    if (result is Iterable) {
      final values = result.whereType<ConnectivityResult>().toList();
      if (values.isEmpty) return NetworkStatus.unknown;
      return values.any((item) => item != ConnectivityResult.none)
          ? NetworkStatus.online
          : NetworkStatus.offline;
    }
    return NetworkStatus.unknown;
  }

  void _emit(NetworkStatus value) {
    if (!_statusController.isClosed) _statusController.add(value);
  }

  void dispose() {
    _subscription?.cancel();
    _statusController.close();
  }
}
