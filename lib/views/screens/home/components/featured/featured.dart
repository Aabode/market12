import 'package:classified_marketplace_demo/views/screens/home/components/featured/components/card.dart';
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
class HomeFeatured extends StatelessWidget {
  HomeFeatured({super.key});
  List<OnBoardingScreenModel> featuredProducts = [
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct1,
      title: 'تقصيل وتنجيد كنب وستائر',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct2,
      title: 'Studio For rent in porto',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct3,
      title: 'Electric motorcycles new',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct1,
      title: 'تقصيل وتنجيد كنب وستائر',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct2,
      title: 'Studio For rent in porto',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct3,
      title: 'Electric motorcycles new',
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
              text: 'Featured',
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
          height: ResponsiveSize.h * 200,
          child: ListView.builder(
            itemCount: featuredProducts.length,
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
                  child: HomeFeaturedcard(
                    productImage: featuredProducts[index].image,
                    productName: featuredProducts[index].title,
                    productPrice: '55,132,184 QAR',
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
