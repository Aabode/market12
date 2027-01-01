import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/widgets/notification_list_card.dart';
import 'package:flutter/material.dart';

/// Compatibility wrapper for callers that still provide a Supabase row.
class NotificationCard extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback? onTap;
  final bool markingRead;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.markingRead = false,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListCard(
      notification: AppNotification.fromJson(notification),
      onTap: onTap,
      markingRead: markingRead,
    );
  }
}
