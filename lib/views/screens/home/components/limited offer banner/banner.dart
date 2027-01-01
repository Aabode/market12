import 'package:classified_marketplace_demo/theme/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/screens/home/components/header/components/header_card.dart';
import 'package:flutter/material.dart';

class LimitedOfferBanner extends StatelessWidget {
  const LimitedOfferBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeHeaderCard(
      cardColor: AppColors.limitedOfferBannerColor,
      image: AppAssets.limitedOfferBannerImg,
      title: 'Best furniture in Afghanistan',
      subtitle: 'Try this app now',
    );
  }
}
