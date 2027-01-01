import 'dart:async';

import 'package:classified_marketplace_demo/controllers/network_controller.dart';
import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/realtime_service.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Owns notification loading, authentication changes, and immutable read state.
class NotificationController extends GetxController {
  NotificationController({
    MarketplaceRepository? repository,
    AuthService? authService,
  })  : _providedRepository = repository,
        _providedAuthService = authService {
    unawaited(initialize());
  }

  final MarketplaceRepository? _providedRepository;
  final AuthService? _providedAuthService;

  final RxList<AppNotification> notifications = <AppNotification>[].obs;
  final RxSet<String> markingRead = <String>{}.obs;
  final RxBool loading = true.obs;
  final Rx<String?> error = Rx<String?>(null);

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<void>? _retrySubscription;
  RealtimeSubscription? _realtimeSubscription;
  String? _realtimeUserId;
  int _requestSequence = 0;
  final Map<String, DateTime> _readAtOverrides = <String, DateTime>{};

  MarketplaceRepository? get _repository {
    if (_providedRepository != null) return _providedRepository;
    return Get.isRegistered<MarketplaceRepository>()
        ? Get.find<MarketplaceRepository>()
        : null;
  }

  AuthService? get _auth {
    if (_providedAuthService != null) return _providedAuthService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  NetworkController? get _network {
    return Get.isRegistered<NetworkController>()
        ? Get.find<NetworkController>()
        : null;
  }

  bool get isSignedOut {
    final auth = _auth;
    if (auth == null) return false;
    try {
      return auth.currentUser == null;
    } on Object {
      return false;
    }
  }

  Future<void> initialize() async {
    _retrySubscription = _network?.retries.listen((_) {
      unawaited(loadNotifications());
    });
    final auth = _auth;
    if (auth != null) {
      try {
        _authSubscription = auth.listenToAuthStateChanges((_) {
          _readAtOverrides.clear();
          unawaited(loadNotifications());
        });
      } on Object catch (error) {
        this.error.value = AppErrorHandler.from(
          error,
          fallback: 'Notifications could not be loaded. Please try again.',
        ).message;
      }
    }
    await loadNotifications();
  }

  Future<void> loadNotifications() async {
    final request = ++_requestSequence;
    final auth = _auth;
    String? userId;
    try {
      userId = auth?.currentUser?.id;
    } on Object catch (error) {
      if (request == _requestSequence) {
        loading.value = false;
        this.error.value = AppErrorHandler.from(error).message;
      }
      return;
    }

    if (auth != null && userId == null) {
      _replaceRealtimeSubscription(null);
      notifications.value = <AppNotification>[];
      _readAtOverrides.clear();
      loading.value = false;
      error.value = null;
      return;
    }

    _replaceRealtimeSubscription(userId);
    final repository = _repository;
    if (repository == null) {
      loading.value = false;
      error.value =
          'Supabase is not configured. Add the client URL and anon key.';
      return;
    }

    loading.value = true;
    error.value = null;
    try {
      final result = await repository.fetchNotificationModels();
      if (request != _requestSequence || !_isCurrentUser(auth, userId)) return;
      notifications.value = result
          .map((item) {
            final readAt = _readAtOverrides[item.id];
            return readAt == null || item.readAt != null
                ? item
                : item.withReadAt(readAt);
          })
          .toList(growable: false);
      loading.value = false;
    } on Object catch (error) {
      if (request != _requestSequence || !_isCurrentUser(auth, userId)) return;
      loading.value = false;
      this.error.value = AppErrorHandler.from(
        error,
        fallback: 'Notifications could not be loaded. Please try again.',
      ).message;
    }
  }

  Future<void> markRead(AppNotification notification) async {
    final id = notification.id;
    if (id.isEmpty ||
        notification.readAt != null ||
        !markingRead.add(id)) {
      return;
    }
    final repository = _repository;
    if (repository == null) {
      markingRead.remove(id);
      throw const AppError(
        'Supabase is not configured. Add the client URL and anon key.',
      );
    }

    try {
      await repository.markNotificationRead(id);
      final readAt = DateTime.now().toUtc();
      _readAtOverrides[id] = readAt;
      notifications.value = notifications
          .map((item) => item.id == id ? item.withReadAt(readAt) : item)
          .toList(growable: false);
    } on Object catch (error) {
      throw AppErrorHandler.from(
        error,
        fallback: 'The notification could not be marked as read.',
      );
    } finally {
      markingRead.remove(id);
    }
  }

  bool _isCurrentUser(AuthService? auth, String? userId) {
    if (auth == null) return true;
    try {
      return auth.currentUser?.id == userId;
    } on Object {
      return false;
    }
  }

  void _replaceRealtimeSubscription(String? userId) {
    if (_realtimeUserId == userId &&
        (userId == null || _realtimeSubscription != null)) {
      return;
    }
    final previous = _realtimeSubscription;
    _realtimeSubscription = null;
    _realtimeUserId = userId;
    if (previous != null) unawaited(previous.dispose());
    if (userId == null || !Get.isRegistered<RealtimeService>()) return;
    try {
      _realtimeSubscription =
          Get.find<RealtimeService>().subscribeToNotifications(
        userId: userId,
        onNotification: (_) => unawaited(loadNotifications()),
        onError: (error) {
          this.error.value = AppErrorHandler.from(
            error,
            fallback: 'Live notifications are temporarily unavailable.',
          ).message;
        },
      );
    } on Object catch (error) {
      this.error.value = AppErrorHandler.from(
        error,
        fallback: 'Live notifications are temporarily unavailable.',
      ).message;
    }
  }

  @override
  void onClose() {
    _requestSequence++;
    _retrySubscription?.cancel();
    unawaited(_authSubscription?.cancel());
    final subscription = _realtimeSubscription;
    if (subscription != null) unawaited(subscription.dispose());
    super.onClose();
  }
}
