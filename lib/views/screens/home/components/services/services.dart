import 'package:classified_marketplace_demo/models/onboarding_model.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/marketplace_section.dart';
import 'package:flutter/material.dart';

class HomeServices extends StatelessWidget {
  const HomeServices({super.key});

  static const List<OnBoardingScreenModel> items = <OnBoardingScreenModel>[
    OnBoardingScreenModel(image: AppAssets.service1, title: 'Plumber Services'),
    OnBoardingScreenModel(
      image: AppAssets.service2,
      title: 'Best local cooker',
    ),
    OnBoardingScreenModel(
      image: AppAssets.service3,
      title: 'Director Manager',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const MarketplaceSection(
      title: 'Services',
      items: items,
      price: 38000,
      metadata: <String>['02'],
    );
  }
}
