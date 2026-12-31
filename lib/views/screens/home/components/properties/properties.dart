import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../models/onboarding_model.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/navigation_transitions.dart';
import 'components/card.dart';

// ignore: must_be_immutable
class HomeProperties extends StatelessWidget {
  HomeProperties({super.key});
  List<OnBoardingScreenModel> propertiesList = [
    OnBoardingScreenModel(
      image: AppAssets.property1,
      title: 'studio For rent in porto ',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property2,
      title: 'Shops and Offices Al',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property3,
      title: 'إيجار نصف فيلا بأم العمد',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property1,
      title: 'studio For rent in porto ',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property2,
      title: 'Shops and Offices Al',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property3,
      title: 'إيجار نصف فيلا بأم العمد',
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
              text: 'Properties',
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
            itemCount: propertiesList.length,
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
                  child: HomePropertiescard(
                    productImage: propertiesList[index].image,
                    productName: propertiesList[index].title,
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
