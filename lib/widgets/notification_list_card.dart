import 'package:classified_marketplace_demo/core/presentation/marketplace_presenter.dart';
import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';

/// Typed notification row with an immutable unread/read visual state.
class NotificationListCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback? onTap;
  final bool markingRead;

  const NotificationListCard({
    super.key,
    required this.notification,
    this.onTap,
    this.markingRead = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unread = notification.isUnread;
    final title = notification.title.trim();
    final body = notification.body?.trim() ?? '';
    final created = MarketplacePresenter.date(notification.createdAt);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: unread ? scheme.primaryContainer : scheme.surface,
        border: Border.all(
          color: unread ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: unread && !markingRead ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: unread ? scheme.primary : scheme.surfaceContainerHighest,
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: unread ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LimitedLinesText(
                      maxLine: 2,
                      fontSize: 15,
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                      text: title.isEmpty ? notification.type : title,
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      LimitedLinesText(
                        maxLine: 2,
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                        text: body,
                      ),
                    ],
                    if (created.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      TextWidget(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                        text: created,
                      ),
                    ],
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 8),
                markingRead
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary,
                        ),
                      ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
