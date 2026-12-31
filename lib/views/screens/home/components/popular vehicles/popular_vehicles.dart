import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../models/onboarding_model.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';
import 'components/card.dart';

// ignore: must_be_immutable
class HomePopularVehicles extends StatelessWidget {
  HomePopularVehicles({super.key});
  List<OnBoardingScreenModel> popularVehicles = [
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle1,
      title: 'Dodge Durango',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle3,
      title: 'Al khoyool Car Care',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle2,
      title: 'في اكس ار جراند تورنق',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle1,
      title: 'Dodge Durango',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle3,
      title: 'Al khoyool Car Care',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle2,
      title: 'في اكس ار جراند تورنق',
    ),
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
              text: 'Popular Vehicles',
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
            itemCount: popularVehicles.length,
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
                  child: HomePopularVehiclescard(
                    productImage: popularVehicles[index].image,
                    productName: popularVehicles[index].title,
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
