import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../../utils/app_colors.dart';
import '../../../../../../utils/app_font_sizes.dart';
import '../../../../../../utils/app_font_weights.dart';
import '../../../../../../utils/app_images.dart';
import '../../../../../../utils/responsive_sizes.dart';
import '../../../../../widgets/custom_text.dart';

class HomeHeaderCard extends StatelessWidget {
  final LinearGradient cardColor;
  final String image, title;
  const HomeHeaderCard({
    super.key,
    required this.cardColor,
    required this.image,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenPadding),
      height: ResponsiveSize.h * 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: cardColor,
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
                          fontSize:
                              AppFontSize.largetitle + ResponsiveSize.setSp(4),
                          color: AppColors.whiteTextColor,
                          fontWeight: AppFontweight.bold.font,
                          text: title,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            right: ResponsiveSize.w * 30,
                          ),
                          child: TextWidget(
                            fontSize: AppFontSize.extraSmalldiscription,
                            color: AppColors.whiteTextColor,
                            fontWeight: AppFontweight.bold.font,
                            text:
                                'To ship cars from Qatar to the UAE and vice versa',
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
              padding: EdgeInsets.symmetric(vertical: ResponsiveSize.h * 6),
              child: Image.asset(image),
            ),
          ),
        ],
      ),
    );
  }
}
