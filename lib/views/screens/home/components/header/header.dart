import 'package:classified_marketplace_demo/models/home_header_model.dart';
import 'package:classified_marketplace_demo/theme/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'components/header_card.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  final List<HomeHeaderModel> cards = [
    HomeHeaderModel(
      image: AppAssets.headerElectronics,
      title: '20% Off',
      cardColor: const Color(0xFF8A5A16),
    ),
    HomeHeaderModel(
      image: AppAssets.headerServices,
      title: '70% Off',
      cardColor: const Color(0xFF1D4ED8),
    ),
    HomeHeaderModel(
      image: AppAssets.headerVehicle,
      title: '50% Off',
      cardColor: AppColors.primaryColor,
    ),
    HomeHeaderModel(
      image: AppAssets.headerProperty,
      title: '10% Off',
      cardColor: const Color(0xFF475569),
    ),
  ];

  final PageController controller = PageController(viewportFraction: 0.94);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final item in cards) {
      precacheImage(AssetImage(item.image), context);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 174,
          child: PageView.builder(
            controller: controller,
            itemCount: cards.length,
            physics: const ClampingScrollPhysics(),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: HomeHeaderCard(
                cardColor: cards[index].cardColor,
                image: cards[index].image,
                title: cards[index].title,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SmoothPageIndicator(
          controller: controller,
          count: cards.length,
          effect: WormEffect(
            dotHeight: 6,
            dotWidth: 6,
            activeDotColor: scheme.primary,
            dotColor: scheme.outlineVariant,
          ),
          onDotClicked: (index) => controller.animateToPage(
            index,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          ),
        ),
      ],
    );
  }
}
