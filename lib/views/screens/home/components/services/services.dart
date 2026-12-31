import 'package:classified_marketplace_demo/views/screens/home/components/services/components/card.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../models/onboarding_model.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';

// ignore: must_be_immutable
class HomeServices extends StatelessWidget {
  HomeServices({super.key});
  List<OnBoardingScreenModel> servicesList = [
    OnBoardingScreenModel(image: AppAssets.service1, title: 'Plumber Services'),
    OnBoardingScreenModel(
      image: AppAssets.service2,
      title: 'Best Turkish Cooker',
    ),
    OnBoardingScreenModel(image: AppAssets.service3, title: 'Director Manager'),
    OnBoardingScreenModel(image: AppAssets.service1, title: 'Plumber Services'),
    OnBoardingScreenModel(
      image: AppAssets.service2,
      title: 'Best Turkish Cooker',
    ),
    OnBoardingScreenModel(image: AppAssets.service3, title: 'Director Manager'),
  ];
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextWidget(
              fontSize: AppFontSize.sectiontitle,
              color: AppColors.titleColor,
              fontWeight: AppFontweight.semi_bold.font,
              text: 'Services',
            ),
            IconButton(
              onPressed: () {},
              icon: Row(
                children: [
                  TextWidget(
                    fontSize: AppFontSize.extraSmalldiscription,
                    fontWeight: AppFontweight.medium.font,
                    text: 'Show all',
                    color: AppColors.primaryColor,
                  ),
                  5.width,
                  Image.asset(
                    AppAssets.arrowRight,
                    height: ResponsiveSize.h * 12,
                    color: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
          ],
        ),
        5.height,
        SizedBox(
          height: ResponsiveSize.h * 195,
          child: ListView.builder(
            itemCount: servicesList.length,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 0 : ResponsiveSize.w * 15,
                ),
                child: GestureDetector(
                  onTap: () {},
                  child: HomeServicescard(
                    productImage: servicesList[index].image,
                    productName: servicesList[index].title,
                    productPrice: '38,000 QAR',
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
