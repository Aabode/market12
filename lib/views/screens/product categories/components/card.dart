import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../widgets/custom_text.dart';

class ProductCategoriesCard extends StatelessWidget {
  final String image, title;
  const ProductCategoriesCard({
    super.key,
    required this.image,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ResponsiveSize.h * 150,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7.68),
        color: AppColors.cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 7.09),
            spreadRadius: 0,
            blurRadius: 26.59,
            color: const Color(0xff505588).withOpacity(0.1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: ResponsiveSize.h * 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(
                  image == AppAssets.trevelsTrip ||
                          image == AppAssets.numberPlates
                      ? 14
                      : 5.0,
                ),
                child: Image.asset(image),
              ),
            ),
            6.height,
            LimitedLinesText(
              maxLine: 1,
              fontSize: AppFontSize.title,
              color: AppColors.titleColor,
              fontWeight: AppFontweight.semi_bold.font,
              text: title,
            ),
            TextWidget(
              fontSize: AppFontSize.extraSmalldiscription,
              color: AppColors.titleColor,
              fontWeight: AppFontweight.medium.font,
              text: '(1200 Ads)',
            ),
          ],
        ),
      ),
    );
  }
}
