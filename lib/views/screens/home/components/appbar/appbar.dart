import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/screens/location/location.dart';
import 'package:classified_marketplace_demo/views/widgets/navigation_transitions.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';
import '../../../notification/notification.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ResponsiveSize.h * 110,
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenPadding - ResponsiveSize.w * 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    // Navigator.push(
                    //     context, TopToBottomTransition(MyAddsScreen()));
                  },
                  icon: Image.asset(
                    AppAssets.menu,
                    height: ResponsiveSize.h * 35,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextWidget(
                        fontSize: AppFontSize.sectiontitle,
                        color: AppColors.subtitleColor,
                        fontWeight: AppFontweight.medium.font,
                        text: 'Welcome home',
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            BottomToTopTransition(SetLocation()),
                          );
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: ResponsiveSize.h * 20,
                              color: AppColors.primaryColor,
                            ),
                            TextWidget(
                              fontSize: AppFontSize.discription,
                              color: AppColors.titleColor,
                              fontWeight: AppFontweight.semi_bold.font,
                              text: 'Wallace, Australia',
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: ResponsiveSize.h * 20,
                              color: AppColors.primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      TopToBottomTransition(const NotificationScreen()),
                    );
                  },
                  child: Container(
                    height: ResponsiveSize.h * 50,
                    width: ResponsiveSize.w * 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.textFieldBorderColor,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Badge(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        backgroundColor: AppColors.redColor,
                        label: TextWidget(
                          fontSize: AppFontSize.extremeSmalldiscription - 2,
                          color: Colors.white,
                          fontWeight: AppFontweight.semi_bold.font,
                          text: '5',
                        ),
                        child: Image.asset(
                          AppAssets.notification,
                          height: ResponsiveSize.h * 25,
                        ),
                      ),
                    ),
                  ),
                ),
                5.width,
              ],
            ),
            10.height,
          ],
        ),
      ),
    );
  }
}
