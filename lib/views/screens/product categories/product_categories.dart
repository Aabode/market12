import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../models/onboarding_model.dart';
import '../../../utils/responsive_sizes.dart';
import '../../widgets/custom_appbar.dart';
import 'components/card.dart';

// ignore: must_be_immutable
class ProductCategoriesScreen extends StatelessWidget {
  ProductCategoriesScreen({super.key});
  List<OnBoardingScreenModel> categories = [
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
    // OnBoardingScreenModel(image: AppAssets.kids, title: 'Kids'),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Categories'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            children: [
              10.height,
              GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                clipBehavior: Clip.none,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: ResponsiveSize.h * 150,
                  crossAxisSpacing: ResponsiveSize.w * 20,
                  mainAxisSpacing: ResponsiveSize.h * 20,
                ),
                itemCount: categories.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: () {},
                    child: ProductCategoriesCard(
                      image: categories[index].image,
                      title: categories[index].title,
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
