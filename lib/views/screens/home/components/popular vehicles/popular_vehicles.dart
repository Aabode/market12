import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/marketplace_section.dart';
import 'package:flutter/material.dart';

class HomePopularVehicles extends StatelessWidget {
  const HomePopularVehicles({super.key});

  static const List<OnBoardingScreenModel> items = <OnBoardingScreenModel>[
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle1,
      title: 'Dodge Durango',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle3,
      title: 'Kabul Car Care',
    ),
    OnBoardingScreenModel(
      image: AppAssets.popularVehicle2,
      title: 'Toyota Land Cruiser',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const MarketplaceSection(
      title: 'Popular Vehicles',
      items: items,
      price: 38000,
      metadata: <String>['123000 km', 'Automatic'],
    );
  }
}
