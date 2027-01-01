import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/app_image.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';

class ProductCategoriesCard extends StatelessWidget {
  final String image;
  final String title;
  final VoidCallback? onTap;

  const ProductCategoriesCard({
    super.key,
    required this.image,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Expanded(
                child: AppImage(
                  image,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              LimitedLinesText(
                text: title,
                maxLine: 2,
                textAlign: TextAlign.center,
                color: scheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
