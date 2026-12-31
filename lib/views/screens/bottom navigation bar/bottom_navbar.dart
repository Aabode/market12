import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/category.dart';
import 'package:classified_marketplace_demo/views/screens/home/home.dart';
import 'package:classified_marketplace_demo/views/screens/my%20ads/my_ads.dart';
import 'package:classified_marketplace_demo/views/screens/product%20categories/product_categories.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../models/bottom_navbar_model.dart';
import '../../../utils/app_font_sizes.dart';
import '../../../utils/app_font_weights.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/navigation_transitions.dart';
import '../profile/profile.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  List<BottomNavbarModel> items = [
    BottomNavbarModel(
      selectedIcon: AppAssets.selectedHomeIcon,
      unSelectedIcon: AppAssets.unselectedHomeIcon,
      title: 'Home',
    ),
    BottomNavbarModel(
      selectedIcon: AppAssets.selectedCategoryIcon,
      unSelectedIcon: AppAssets.unselectedCategoryIcon,
      title: 'Categories',
    ),
    BottomNavbarModel(
      selectedIcon: AppAssets.createAddIcon,
      unSelectedIcon: AppAssets.createAddIcon,
      title: 'Create Add',
    ),
    BottomNavbarModel(
      selectedIcon: AppAssets.selectedAddsIcon,
      unSelectedIcon: AppAssets.unselectedAddsIcon,
      title: 'My Adds',
    ),
    BottomNavbarModel(
      selectedIcon: AppAssets.selectedProfileIcon,
      unSelectedIcon: AppAssets.unselectedProfileIcon,
      title: 'Profile',
    ),
  ];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preload images
    for (var item in items) {
      precacheImage(AssetImage(item.selectedIcon), context);
      precacheImage(AssetImage(item.unSelectedIcon), context);
    }
  }

  final List<Widget> pages = [
    const HomeScreen(),
    ProductCategoriesScreen(),
    const SizedBox(),
    MyAdsScreen(),
    const ProfileScreen(),
  ];
  int selectedTab = 0;
  var previousIndex = 0;
  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (selectedTab != 0) {
          setState(() {
            selectedTab = previousIndex;
          });
          return false;
        } else {
          return true;
        }
      },
      child: Scaffold(
        body: SizedBox(child: pages[selectedTab]),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Container(
          margin: EdgeInsets.only(top: ResponsiveSize.h * 15),
          height: ResponsiveSize.h * 62,
          width: ResponsiveSize.w * 62,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, -5),
                spreadRadius: 0,
                blurRadius: 12,
                color: const Color(0xff505588).withOpacity(0.1),
              ),
            ],
          ),
          child: FloatingActionButton(
            backgroundColor: AppColors.primaryColor,
            elevation: 0,
            onPressed: () {
              Navigator.push(
                context,
                BottomToTopTransition(const CreateAdCategoryScreen()),
              );
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            child: Image.asset(
              items[2].unSelectedIcon,
              height: ResponsiveSize.h * 20,
              color: Colors.white,
            ),
          ),
        ),
        bottomNavigationBar: Container(
          height: ResponsiveSize.h * 65,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              topLeft: Radius.circular(12),
            ),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                offset: const Offset(18, -7),
                spreadRadius: 0,
                blurRadius: 12,
                color: const Color(0xff505588).withOpacity(0.1),
              ),
            ],
          ),
          child: ListView.builder(
            itemCount: items.length,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: index == 2
                    ? () {
                        Navigator.push(
                          context,
                          BottomToTopTransition(const CreateAdCategoryScreen()),
                        );
                      }
                    : () {
                        setState(() {
                          selectedTab = index;
                        });
                      },
                child: SizedBox(
                  width: MediaQuery.of(context).size.width / 5,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      index == 2
                          ? const SizedBox()
                          : Image.asset(
                              selectedTab == index
                                  ? items[index].selectedIcon
                                  : items[index].unSelectedIcon,
                              height: ResponsiveSize.h * 23,
                              color: selectedTab == index
                                  ? AppColors.primaryColor
                                  : AppColors.subtitleColor,
                            ),
                      3.height,
                      index == 2
                          ? const SizedBox()
                          : TextWidget(
                              fontSize: AppFontSize.extraSmalldiscription,
                              color: selectedTab == index
                                  ? AppColors.primaryColor
                                  : AppColors.subtitleColor,
                              fontWeight: AppFontweight.normal.font,
                              text: items[index].title,
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
