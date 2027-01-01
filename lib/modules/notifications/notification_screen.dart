import 'package:classified_marketplace_demo/controllers/notification_controller.dart';
import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/auth_required_view.dart';
import 'package:classified_marketplace_demo/widgets/notification_list_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    this.repository,
    this.authService,
  });

  final MarketplaceRepository? repository;
  final AuthService? authService;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<NotificationController>()) {
      _controller = Get.find<NotificationController>();
    } else {
      _controller = Get.put(
        NotificationController(
          repository: widget.repository,
          authService: widget.authService,
        ),
      );
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) Get.delete<NotificationController>();
    super.dispose();
  }

  Future<void> _openSignIn() async {
    final auth = widget.authService ??
        (Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null);
    if (auth == null) return;
    final signedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(authService: auth),
      ),
    );
    if (signedIn == true && mounted) {
      await _controller.loadNotifications();
    }
  }

  Future<void> _markRead(AppNotification notification) async {
    try {
      await _controller.markRead(notification);
    } on AppError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The notification could not be marked as read.'),
          ),
        );
      }
    }
  }

  Widget _buildContent() {
    if (_controller.loading.value) {
      return const SizedBox(
        height: 280,
        child: AppStateView(state: AppViewState.loading),
      );
    }
    if (_controller.isSignedOut) {
      return SizedBox(
        height: 280,
        child: AuthRequiredView(
          message: 'Sign in to view your notifications.',
          onSignIn: _openSignIn,
        ),
      );
    }
    final error = _controller.error.value;
    if (error != null) {
      return SizedBox(
        height: 280,
        child: AppStateView(
          state: AppViewState.error,
          message: error,
          onRetry: _controller.loadNotifications,
        ),
      );
    }

    final notifications = _controller.notifications;
    if (notifications.isEmpty) {
      return const SizedBox(
        height: 280,
        child: AppStateView(
          state: AppViewState.empty,
          title: 'No notifications',
          message: 'You are all caught up',
        ),
      );
    }

    return Column(
      children: [
        for (final notification in notifications) ...[
          NotificationListCard(
            notification: notification,
            markingRead: _controller.markingRead.contains(notification.id),
            onTap: () => _markRead(notification),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Obx(
        (_) => AppBar(
          title: const Text('Notifications'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _controller.loading.value
                  ? null
                  : _controller.loadNotifications,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
      body: Obx(
        (_) => SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppResponsive.maxContentWidth,
              ),
              child: RefreshIndicator(
                onRefresh: _controller.loadNotifications,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
                  children: [_buildContent()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
