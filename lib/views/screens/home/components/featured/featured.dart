import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/marketplace_section.dart';
import 'package:flutter/material.dart';

class HomeFeatured extends StatelessWidget {
  const HomeFeatured({super.key});

  static const List<OnBoardingScreenModel> items = <OnBoardingScreenModel>[
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct1,
      title: 'Car upholstery and tailoring',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct2,
      title: 'Studio for rent in Kabul',
    ),
    OnBoardingScreenModel(
      image: AppAssets.featuredProduct3,
      title: 'New electric motorcycles',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const MarketplaceSection(
      title: 'Featured',
      items: items,
      price: 55132184,
      metadata: <String>['New', '02'],
    );
  }
}
