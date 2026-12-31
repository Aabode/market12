import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../../models/home_header_model.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/responsive_sizes.dart';
import 'components/header_card.dart';

// ignore: must_be_immutable
class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  List<HomeHeaderModel> cards = [
    HomeHeaderModel(
      image: AppAssets.headerElectronics,
      title: '20% Off',
      cardColor: AppColors.headerCardElectronicsGradient,
    ),
    HomeHeaderModel(
      image: AppAssets.headerServices,
      title: '70% Off',
      cardColor: AppColors.headerCardServicesGradient,
    ),
    HomeHeaderModel(
      image: AppAssets.headerVehicle,
      title: '50% Off',
      cardColor: AppColors.headerCardVehicleGradient,
    ),
    HomeHeaderModel(
      image: AppAssets.headerProperty,
      title: '10% Off',
      cardColor: AppColors.headerCardPropertyGradient,
    ),
  ];

  final controller = PageController(initialPage: 2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preload images
    for (var item in cards) {
      precacheImage(AssetImage(item.image), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: ResponsiveSize.h * 180,
          child: PageView.builder(
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            controller: controller,
            itemCount: 4,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return HomeHeaderCard(
                cardColor: cards[index].cardColor,
                image: cards[index].image,
                title: cards[index].title,
              );
            },
          ),
        ),
        10.height,
        Center(
          child: SmoothPageIndicator(
            controller: controller,
            count: 4,
            effect: WormEffect(
              dotHeight: ResponsiveSize.h * 7,
              dotWidth: ResponsiveSize.w * 7,
              activeDotColor: AppColors.primaryColor,
              dotColor: AppColors.textFieldFillColor,
            ),
            onDotClicked: (index) {},
          ),
        ),
      ],
    );
  }
}
