import 'package:classified_marketplace_demo/controller/home_categories_contr.dart';
import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/navigation_transitions.dart';
import '../../../product categories/product_categories.dart';

// ignore: must_be_immutable
class HomeCategory extends StatelessWidget {
  HomeCategory({super.key});
  List<OnBoardingScreenModel> categories = [
    OnBoardingScreenModel(image: AppAssets.allCategory, title: 'All Items'),
    OnBoardingScreenModel(image: AppAssets.vehicles, title: 'Vehicles'),
    OnBoardingScreenModel(image: AppAssets.realEstate, title: 'Properties'),
    OnBoardingScreenModel(image: AppAssets.electronics, title: 'Electronics'),
    OnBoardingScreenModel(image: AppAssets.animals, title: 'Animals'),
    OnBoardingScreenModel(image: AppAssets.services, title: 'Services'),
  ];
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeCategoryController());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextWidget(
              fontSize: AppFontSize.sectiontitle,
              color: AppColors.titleColor,
              fontWeight: AppFontweight.semi_bold.font,
              text: 'Category',
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  RightToLeftTransition(ProductCategoriesScreen()),
                );
              },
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
          height: ResponsiveSize.h * 78,
          child: ListView.builder(
            itemCount: categories.length,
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
                  onTap: () => controller.ontap(index),
                  child: Obx(
                    () => Column(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              switch (index) {
                                case 0:
                                  break;
                                case 1:
                                  break;
                                case 2:
                                  break;
                                case 3:
                                  break;
                                case 4:
                                  break;
                                case 5:
                                  break;
                                default:
                              }
                            },
                            child: Container(
                              width: ResponsiveSize.w * 57,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14.5),
                                color: controller.currentCategory.value == index
                                    ? AppColors.primaryColor
                                    : AppColors.textFieldFillColor,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: index == 0
                                      ? Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Image.asset(
                                            categories[index].image,
                                            color:
                                                controller
                                                        .currentCategory
                                                        .value ==
                                                    index
                                                ? Colors.white
                                                : AppColors.subtitleColor,
                                          ),
                                        )
                                      : Image.asset(categories[index].image),
                                ),
                              ),
                            ),
                          ),
                        ),
                        4.height,
                        TextWidget(
                          fontSize:
                              AppFontSize.extraSmalldiscription -
                              ResponsiveSize.setSp(0.5),
                          color: controller.currentCategory.value == index
                              ? AppColors.titleColor
                              : AppColors.subtitleColor,
                          fontWeight: AppFontweight.medium.font,
                          text: categories[index].title,
                        ),
                      ],
                    ),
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
