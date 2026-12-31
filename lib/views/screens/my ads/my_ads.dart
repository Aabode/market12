import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/screens/my%20ads/components/card.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../models/onboarding_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_font_sizes.dart';
import '../../../utils/app_font_weights.dart';
import '../../../utils/responsive_sizes.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_text.dart';

// ignore: must_be_immutable
class MyAdsScreen extends StatelessWidget {
  MyAdsScreen({super.key});
  List<OnBoardingScreenModel> products = [
    OnBoardingScreenModel(image: AppAssets.usbProduct, title: 'Usb 23 GB'),
    OnBoardingScreenModel(
      image: AppAssets.revoProduct,
      title: 'Toyota Hilux Revo',
    ),
    OnBoardingScreenModel(image: AppAssets.usbProduct, title: 'Usb 23 GB'),
    OnBoardingScreenModel(
      image: AppAssets.revoProduct,
      title: 'Toyota Hilux Revo',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(
          showSuffexWidget: true,
          title: 'My Adds',
          showBackButton: false,
          suffexWidget: Container(
            height: ResponsiveSize.h * 45,
            width: ResponsiveSize.w * 40,
            margin: EdgeInsets.only(right: ResponsiveSize.w * 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.textFieldBorderColor,
                width: 1,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Image.asset(
                  AppAssets.filter,
                  color: AppColors.textFieldhintColor,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              10.height,
              TextWidget(
                color: AppColors.titleColor,
                fontSize: AppFontSize.sectiontitle,
                fontWeight: AppFontweight.medium.font,
                text: 'All Ads(1200)',
              ),
              20.height,
              ListView.builder(
                itemCount: products.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                clipBehavior: Clip.none,
                itemBuilder: (BuildContext context, int index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 0 : ResponsiveSize.h * 20,
                    ),
                    child: MyAdsCard(
                      productImage: products[index].image,
                      productName: products[index].title,
                      productDetail:
                          'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do',
                      productPrice: '1204QAR',
                    ),
                  );
                },
              ),
              40.height,
            ],
          ),
        ),
      ),
    );
  }
}
