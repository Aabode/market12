import 'package:classified_marketplace_demo/controllers/home_categories_controller.dart';
import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/screens/product%20categories/product_categories.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/category_chip.dart';
import 'package:classified_marketplace_demo/views/widgets/navigation_transitions.dart';
import 'package:classified_marketplace_demo/views/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeCategory extends StatelessWidget {
  const HomeCategory({super.key});

  static const List<OnBoardingScreenModel> categories =
      <OnBoardingScreenModel>[
    OnBoardingScreenModel(image: AppAssets.allCategory, title: 'All Items'),
    OnBoardingScreenModel(image: AppAssets.vehicles, title: 'Vehicles'),
    OnBoardingScreenModel(image: AppAssets.realEstate, title: 'Properties'),
    OnBoardingScreenModel(image: AppAssets.electronics, title: 'Electronics'),
    OnBoardingScreenModel(image: AppAssets.animals, title: 'Animals'),
    OnBoardingScreenModel(image: AppAssets.services, title: 'Services'),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HomeCategoryController>()
        ? Get.find<HomeCategoryController>()
        : Get.put(HomeCategoryController());

    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Category',
            onShowAll: () => Navigator.push(
              context,
              RightToLeftTransition(ProductCategoriesScreen()),
            ),
          ),
          const SizedBox(height: 12),
          if (categories.isEmpty)
            const AppStateView(
              state: AppViewState.empty,
              title: 'No categories',
              message: 'No items found',
            )
          else
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: categories.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 12),
                itemBuilder: (context, index) => CategoryChip(
                  image: categories[index].image,
                  title: categories[index].title,
                  selected: controller.currentCategory.value == index,
                  onTap: () => controller.ontap(index),
                ),
              ),
            ),
        ],
      );
    });
  }
}
