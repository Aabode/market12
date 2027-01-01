import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/marketplace_section.dart';
import 'package:flutter/material.dart';

class HomeProperties extends StatelessWidget {
  const HomeProperties({super.key});

  static const List<OnBoardingScreenModel> items = <OnBoardingScreenModel>[
    OnBoardingScreenModel(
      image: AppAssets.property1,
      title: 'Studio for rent in Kabul',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property2,
      title: 'Shops and offices in Herat',
    ),
    OnBoardingScreenModel(
      image: AppAssets.property3,
      title: 'Half villa for rent in Kandahar',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const MarketplaceSection(
      title: 'Properties',
      items: items,
      price: 38000,
      metadata: <String>['80 meter'],
    );
  }
}
