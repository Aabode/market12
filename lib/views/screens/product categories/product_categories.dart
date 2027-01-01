import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'components/card.dart';

class ProductCategoriesScreen extends StatelessWidget {
  const ProductCategoriesScreen({super.key});

  static const List<OnBoardingScreenModel> categories =
      <OnBoardingScreenModel>[
    OnBoardingScreenModel(image: AppAssets.realEstate, title: 'Real estate'),
    OnBoardingScreenModel(image: AppAssets.vehicles, title: 'Vehicles'),
    OnBoardingScreenModel(image: AppAssets.services, title: 'Services'),
    OnBoardingScreenModel(image: AppAssets.familyNeeds, title: 'Family needs'),
    OnBoardingScreenModel(image: AppAssets.electronics, title: 'Electronics'),
    OnBoardingScreenModel(image: AppAssets.sports, title: 'sports'),
    OnBoardingScreenModel(
      image: AppAssets.trevelsTrip,
      title: 'Travel & tripe',
    ),
    OnBoardingScreenModel(
      image: AppAssets.numberPlates,
      title: 'Number & Plates',
    ),
    OnBoardingScreenModel(image: AppAssets.animals, title: 'Animals & birds'),
    OnBoardingScreenModel(image: AppAssets.jobs, title: 'Jobs'),
    OnBoardingScreenModel(image: AppAssets.jobseekers, title: 'Jobseeker'),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 700 ? 4 : width >= 500 ? 3 : 2;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Categories'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Padding(
          padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
          child: categories.isEmpty
              ? const AppStateView(
                  state: AppViewState.empty,
                  title: 'No categories',
                  message: 'No items found',
                )
              : GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisExtent: 160,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) => ProductCategoriesCard(
                    image: categories[index].image,
                    title: categories[index].title,
                  ),
                ),
        ),
      ),
    );
  }
}
