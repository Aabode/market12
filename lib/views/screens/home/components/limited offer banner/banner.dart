import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../widgets/custom_text.dart';

class LimitedOfferBanner extends StatelessWidget {
  const LimitedOfferBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ResponsiveSize.h * 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.limitedOfferBannerColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Image.asset(
              AppAssets.bannerStyleComponent,
              height: ResponsiveSize.h * 70,
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Image.asset(
              AppAssets.bannerStyleComponent2,
              height: ResponsiveSize.h * 110,
            ),
          ),
          SizedBox(
            height: ResponsiveSize.h * 180,
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveSize.w * 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(right: ResponsiveSize.w * 40),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withOpacity(0.2),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveSize.h * 5,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppAssets.limitOffer,
                                  height: ResponsiveSize.h * 10,
                                ),
                                6.width,
                                TextWidget(
                                  fontSize: AppFontSize.extremeSmalldiscription,
                                  color: AppColors.whiteTextColor,
                                  fontWeight: AppFontweight.bold.font,
                                  text: 'Limited Offer',
                                ),
                              ],
                            ),
                          ),
                        ),
                        TextWidget(
                          textAlign: TextAlign.start,
                          fontSize:
                              AppFontSize.largetitle + ResponsiveSize.setSp(4),
                          color: AppColors.whiteTextColor,
                          fontWeight: AppFontweight.bold.font,
                          text: 'منزل من أفضل الأثاث',
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            right: ResponsiveSize.w * 20,
                          ),
                          child: TextWidget(
                            fontSize: AppFontSize.extraSmalldiscription,
                            color: AppColors.whiteTextColor,
                            fontWeight: AppFontweight.bold.font,
                            text: 'لذا جرب الآن هذا التطبيق',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Expanded(child: Column()),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: ResponsiveSize.h * 12),
              child: Image.asset(AppAssets.limitedOfferBannerImg),
            ),
          ),
        ],
      ),
    );
  }
}
