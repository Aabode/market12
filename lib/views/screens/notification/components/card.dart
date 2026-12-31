import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/app_images.dart';
import '../../../../utils/responsive_sizes.dart';
import '../../../widgets/custom_text.dart';

class NotificationCard extends StatelessWidget {
  final String message, time;
  const NotificationCard({
    super.key,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2.51),
            spreadRadius: 0,
            blurRadius: 52.68,
            color: const Color(0xff04060F).withOpacity(0.1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              height: ResponsiveSize.h * 59,
              width: ResponsiveSize.w * 59,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryColor,
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Image.asset(
                  AppAssets.notification,
                  color: AppColors.cardColor,
                ),
              ),
            ),
            12.width,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LimitedLinesText(
                    maxLine: 1,
                    fontSize: AppFontSize.title,
                    color: AppColors.titleColor,
                    fontWeight: AppFontweight.bold.font,
                    text: message,
                  ),
                  3.height,
                  TextWidget(
                    fontSize: AppFontSize.extraSmalldiscription,
                    color: AppColors.subtitleColor,
                    fontWeight: AppFontweight.medium.font,
                    text: time,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
