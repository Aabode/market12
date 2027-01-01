import 'package:classified_marketplace_demo/controllers/network_controller.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Presentational network/cache notice with an optional retry action.
class NetworkBanner extends StatelessWidget {
  final bool show;
  final String message;
  final VoidCallback? onRetry;
  final bool isChecking;

  const NetworkBanner({
    super.key,
    this.show = true,
    required this.message,
    this.onRetry,
    this.isChecking = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: scheme.errorContainer,
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 13,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            isChecking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: onRetry,
                    child: Text(
                      'Retry',
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
          ],
        ],
      ),
    );
  }
}

/// App-wide offline indicator. It is hidden when no NetworkController is
/// registered, which keeps isolated widget tests and embedders safe.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NetworkController>()) {
      return const SizedBox.shrink();
    }
    final controller = Get.find<NetworkController>();
    return Obx(
      (_) => NetworkBanner(
        show: controller.showOffline.value,
        message: controller.message.value ?? NetworkService.offlineMessage,
        onRetry: controller.retry,
        isChecking: controller.isChecking.value,
      ),
    );
  }
}
