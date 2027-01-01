import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      height: ResponsiveSize.h * 100,
      width: double.infinity,
      color: scheme.surface,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenPadding - ResponsiveSize.w * 8,
            ),
            child: Row(
              children: [
                showBackButton
                    ? IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(
                          isRtl
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          size: ResponsiveSize.h * 22,
                          color: scheme.onSurface,
                        ),
                      )
                    : const SizedBox(width: 48),
                Expanded(
                  child: TextWidget(
                    text: title,
                    color: scheme.onSurface,
                    fontSize: AppFontSize.screenTitle,
                    fontWeight: AppFontweight.bold.font,
                    textAlign: TextAlign.center,
                  ),
                ),
                showSuffexWidget
                    ? suffexWidget
                    : const SizedBox(width: 48),
              ],
            ),
          ),
          10.height,
        ],
      ),
    );
  }
}
