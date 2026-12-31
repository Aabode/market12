import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_font_sizes.dart';
import '../../utils/app_font_weights.dart';
import '../../utils/responsive_sizes.dart';
import 'custom_text.dart';

// ignore: must_be_immutable
class CustomAppBar extends StatelessWidget {
  final String title;
  bool showBackButton;
  bool showSuffexWidget;
  final Widget suffexWidget;
  CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.showSuffexWidget = false,
    this.suffexWidget = const SizedBox(),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ResponsiveSize.h * 100,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenPadding - ResponsiveSize.w * 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                showBackButton
                    ? IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          size: ResponsiveSize.h * 22,
                          color: AppColors.titleColor,
                        ),
                      )
                    : IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: () {
                          // Get.back();
                        },
                        icon: Icon(
                          Icons.arrow_back_ios_rounded,
                          size: ResponsiveSize.h * 22,
                          color: Colors.transparent,
                        ),
                      ),
                Expanded(
                  child: TextWidget(
                    text: title,
                    color: AppColors.titleColor,
                    fontSize: AppFontSize.screenTitle,
                    fontWeight: AppFontweight.bold.font,
                    textAlign: TextAlign.center,
                  ),
                ),
                showSuffexWidget
                    ? suffexWidget
                    : IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: () {
                          // Get.back();
                        },
                        icon: Icon(
                          Icons.arrow_back_ios_rounded,
                          size: ResponsiveSize.h * 22,
                          color: Colors.transparent,
                        ),
                      ),
              ],
            ),
          ),
          10.height,
        ],
      ),
    );
  }
}
