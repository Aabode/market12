import 'package:classified_marketplace_demo/views/screens/home/components/featured/featured.dart';
import 'package:classified_marketplace_demo/views/screens/home/components/popular%20vehicles/popular_vehicles.dart';
import 'package:classified_marketplace_demo/views/screens/home/components/properties/properties.dart';
import 'package:classified_marketplace_demo/views/screens/home/components/services/services.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../utils/responsive_sizes.dart';
import 'components/appbar/appbar.dart';
import 'components/categories/category.dart';
import 'components/commercial/commercial.dart';
import 'components/header/header.dart';
import 'components/limited offer banner/banner.dart';
import 'components/search bar/search_field.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 110),
        child: const HomeAppBar(),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            15.height,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenPadding),
              child: const HomeSearchField(),
            ),
            20.height,
            const HomeHeader(),
            10.height,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeCategory(),
                  10.height,
                  HomeFeatured(),
                  10.height,
                  HomePopularVehicles(),
                  20.height,
                  const LimitedOfferBanner(),
                  10.height,
                  HomeProperties(),
                  10.height,
                  HomeServices(),
                  10.height,
                  HomeCommercial(),
                  40.height,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
