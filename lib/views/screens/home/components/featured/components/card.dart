import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../../utils/app_colors.dart';
import '../../../../../../utils/app_font_sizes.dart';
import '../../../../../../utils/app_font_weights.dart';
import '../../../../../../utils/app_images.dart';
import '../../../../../../utils/responsive_sizes.dart';
import '../../../../../widgets/custom_text.dart';

// ignore: must_be_immutable
class HomeFeaturedcard extends StatelessWidget {
  final String productImage, productName, productPrice;
  const HomeFeaturedcard({
    super.key,
    required this.productImage,
    required this.productName,
    required this.productPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ResponsiveSize.w * 185,
      height: ResponsiveSize.h * 195,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 0),
            spreadRadius: 0,
            blurRadius: 10,
            color: const Color(0xff000000).withOpacity(0.1),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
                image: DecorationImage(
                  image: AssetImage(productImage),
                  fit: BoxFit.fill,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: ResponsiveSize.w * 6,
                    top: ResponsiveSize.h * 6,
                    child: Image.asset(
                      AppAssets.featuredIcon,
                      height: ResponsiveSize.h * 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: ResponsiveSize.w * 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                6.height,
                LimitedLinesText(
                  maxLine: 1,
                  fontSize:
                      AppFontSize.extraSmalldiscription +
                      ResponsiveSize.setSp(1),
                  color: AppColors.titleColor,
                  fontWeight: AppFontweight.semi_bold.font,
                  text: productName,
                ),
                3.height,
                TextWidget(
                  fontSize:
                      AppFontSize.extraSmalldiscription -
                      ResponsiveSize.setSp(0.5),
                  color: AppColors.titleColor,
                  fontWeight: AppFontweight.medium.font,
                  text: productPrice,
                ),
                4.height,
                Row(
                  children: [
                    Image.asset(
                      AppAssets.newProduct,
                      height: ResponsiveSize.h * 14,
                    ),
                    5.width,
                    TextWidget(
                      textAlign: TextAlign.center,
                      fontSize: AppFontSize.extremeSmalldiscription,
                      color: AppColors.subtitleColor,
                      fontWeight: AppFontweight.medium.font,
                      text: 'New',
                    ),
                    10.width,
                    Image.asset(
                      AppAssets.totalChats,
                      height: ResponsiveSize.h * 14,
                    ),
                    5.width,
                    TextWidget(
                      fontSize: AppFontSize.extremeSmalldiscription,
                      color: AppColors.subtitleColor,
                      fontWeight: AppFontweight.medium.font,
                      text: '02',
                    ),
                  ],
                ),
                6.height,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
