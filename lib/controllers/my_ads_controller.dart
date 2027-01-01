import 'dart:async';

import 'package:classified_marketplace_demo/controllers/network_controller.dart';
import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication-aware state for the owner's advertisements.
class MyAdsController extends GetxController {
  MyAdsController({MarketplaceRepository? repository, AuthService? authService})
      : _providedRepository = repository,
        _providedAuthService = authService {
    unawaited(initialize());
  }

  final MarketplaceRepository? _providedRepository;
  final AuthService? _providedAuthService;

  final RxList<Advertisement> advertisements = <Advertisement>[].obs;
  final RxBool loading = true.obs;
  final RxBool deleting = false.obs;
  final Rx<String?> error = Rx<String?>(null);

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<void>? _retrySubscription;
  int _requestSequence = 0;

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
      unawaited(loadAdvertisements());
    });
    final auth = _auth;
    if (auth != null) {
      try {
        _authSubscription = auth.listenToAuthStateChanges((_) {
          unawaited(loadAdvertisements());
        });
      } on Object catch (error) {
        this.error.value = AppErrorHandler.from(
          error,
          fallback: 'Your advertisements could not be loaded. Please try again.',
        ).message;
      }
    }
    await loadAdvertisements();
  }

  Future<void> loadAdvertisements() async {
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
      advertisements.value = <Advertisement>[];
      loading.value = false;
      error.value = null;
      return;
    }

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
      final result = await repository.fetchOwnAdvertisementModels(pageSize: 50);
      if (request != _requestSequence || !_isCurrentUser(auth, userId)) return;
      advertisements.value = result;
      loading.value = false;
    } on Object catch (error) {
      if (request != _requestSequence || !_isCurrentUser(auth, userId)) return;
      loading.value = false;
      this.error.value = AppErrorHandler.from(
        error,
        fallback: 'Your advertisements could not be loaded. Please try again.',
      ).message;
    }
  }

  Future<void> deleteAdvertisement(String advertisementId) async {
    if (advertisementId.isEmpty || deleting.value) return;
    final repository = _repository;
    if (repository == null) {
      throw const AppError(
        'Supabase is not configured. Add the client URL and anon key.',
      );
    }

    deleting.value = true;
    try {
      await repository.deleteAdvertisement(advertisementId);
      advertisements.removeWhere((item) => item.id == advertisementId);
    } on Object catch (error) {
      throw AppErrorHandler.from(
        error,
        fallback: 'The advertisement could not be deleted.',
      );
    } finally {
      deleting.value = false;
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

  @override
  void onClose() {
    _requestSequence++;
    _retrySubscription?.cancel();
    unawaited(_authSubscription?.cancel());
    super.onClose();
  }
}
