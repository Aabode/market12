import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/screens/profile/components/settings.dart';
import 'package:classified_marketplace_demo/views/screens/profile/components/user_info.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_btn.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'components/profile_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int selectedTab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        child: Column(
          children: [
            ProfileHeader(),
            22.height,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenPadding),
              child: Container(
                height: ResponsiveSize.h * 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.textFieldFillColor,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          centerContent: 'Profile',
                          buttonColor: selectedTab == 0
                              ? AppColors.primaryColor
                              : Colors.transparent,
                          onPressed: () {
                            setState(() {
                              selectedTab = 0;
                            });
                          },
                          textColor: selectedTab == 0
                              ? AppColors.whiteTextColor
                              : AppColors.textFieldhintColor,
                        ),
                      ),
                      Expanded(
                        child: CustomButton(
                          centerContent: 'Setting',
                          buttonColor: selectedTab == 1
                              ? AppColors.primaryColor
                              : Colors.transparent,
                          onPressed: () {
                            setState(() {
                              selectedTab = 1;
                            });
                          },
                          textColor: selectedTab == 1
                              ? AppColors.whiteTextColor
                              : AppColors.textFieldhintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenPadding),
                    child: Column(
                      children: [
                        20.height,
                        if (selectedTab == 0) ProfileUserInfo(),
                        if (selectedTab == 1) ProfileSettings(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
