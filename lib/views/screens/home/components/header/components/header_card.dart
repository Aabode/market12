import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/app_image.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';

class HomeHeaderCard extends StatelessWidget {
  final Color cardColor;
  final String image;
  final String title;
  final String? subtitle;
  final String badge;

  const HomeHeaderCard({
    super.key,
    required this.cardColor,
    required this.image,
    required this.title,
    this.subtitle = 'Buy and sell locally in Afghanistan',
    this.badge = 'Limited Offer',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 174,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_offer_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          TextWidget(
                            text: badge,
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    LimitedLinesText(
                      text: title,
                      maxLine: 2,
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 6),
                    LimitedLinesText(
                      text: subtitle,
                      maxLine: 2,
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 112,
              height: 174,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AppImage(
                  image,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
