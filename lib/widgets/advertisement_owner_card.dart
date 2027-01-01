import 'package:classified_marketplace_demo/core/presentation/marketplace_presenter.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/app_image.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';

/// Typed, reusable owner advertisement row.
class AdvertisementOwnerCard extends StatelessWidget {
  final Advertisement advertisement;
  final VoidCallback? onDelete;

  const AdvertisementOwnerCard({
    super.key,
    required this.advertisement,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final image = advertisement.imageUrl;
    final description = advertisement.description?.trim() ?? '';
    final note = advertisement.moderationNote?.trim() ?? '';
    final created = MarketplacePresenter.date(advertisement.createdAt);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: image == null
                    ? Container(
                        width: 80,
                        height: 80,
                        color: scheme.primaryContainer,
                        child: Icon(
                          Icons.image_outlined,
                          color: scheme.onPrimaryContainer,
                        ),
                      )
                    : AppImage(
                        image,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LimitedLinesText(
                      maxLine: 2,
                      color: scheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      text: advertisement.displayTitle,
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      LimitedLinesText(
                        maxLine: 2,
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        text: description,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    TextWidget(
                      color: scheme.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      text: MarketplacePresenter.formatPrice(advertisement),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextWidget(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                      text: 'Status: ${advertisement.status}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            LimitedLinesText(
              maxLine: 2,
              color: scheme.error,
              fontSize: 12,
              text: note,
            ),
          ],
          if (created.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            TextWidget(
              color: scheme.onSurfaceVariant,
              fontSize: 12,
              text: 'Created $created',
            ),
          ],
          const Divider(height: 24),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              label: TextWidget(
                text: 'Delete Add',
                color: scheme.error,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
