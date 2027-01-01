import 'dart:async';

import 'package:classified_marketplace_demo/core/network/network_status.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:get/get.dart';

/// Global connectivity state and explicit retry notifications for screens.
class NetworkController extends GetxController {
  NetworkController({NetworkService? service})
      : _service = service ??
            (Get.isRegistered<NetworkService>()
                ? Get.find<NetworkService>()
                : NetworkService()) {
    _statusSubscription = _service.status.listen(_applyStatus);
    unawaited(refresh());
  }

  static const String unavailableMessage =
      'Network status is unavailable. Check your connection and retry.';

  final NetworkService _service;
  final Rx<NetworkStatus> status = NetworkStatus.unknown.obs;
  final RxBool isChecking = false.obs;
  final RxBool showOffline = false.obs;
  final Rx<String?> message = Rx<String?>(null);

  final StreamController<void> _retryController =
      StreamController<void>.broadcast();
  StreamSubscription<NetworkStatus>? _statusSubscription;

  Stream<void> get retries => _retryController.stream;

  void _applyStatus(NetworkStatus value) {
    status.value = value;
    if (value == NetworkStatus.online) {
      showOffline.value = false;
      message.value = null;
    } else if (value == NetworkStatus.offline) {
      showOffline.value = true;
      message.value = NetworkService.offlineMessage;
    } else {
      showOffline.value = true;
      message.value = unavailableMessage;
    }
  }

  Future<void> refresh() async {
    if (isChecking.value) return;
    isChecking.value = true;
    try {
      _applyStatus(await _service.check());
    } on Object {
      status.value = NetworkStatus.unknown;
      showOffline.value = true;
      message.value = unavailableMessage;
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> retry() async {
    await refresh();
    _retryController.add(null);
  }

  @override
  void onClose() {
    _statusSubscription?.cancel();
    _retryController.close();
    super.onClose();
  }
}
