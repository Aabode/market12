import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../utils/app_font_sizes.dart';
import '../../utils/app_font_weights.dart';
import '../../utils/responsive_sizes.dart';
import 'app_image.dart';
import 'custom_text.dart';

class EmptyScreen extends StatelessWidget {
  final String image, title, subTitle;
  const EmptyScreen({
    super.key,
    required this.image,
    required this.title,
    required this.subTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        Center(
          child: AppImage(
            image,
            width: ResponsiveSize.w * 208,
            height: ResponsiveSize.h * 208,
            fit: BoxFit.contain,
          ),
        ),
        30.height,
        Center(
          child: TextWidget(
            text: title,
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: AppFontSize.largetitle + ResponsiveSize.setSp(4),
            fontWeight: AppFontweight.bold.font,
          ),
        ),
        Center(
          child: TextWidget(
            text: subTitle,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: AppFontSize.screenTitle,
            fontWeight: AppFontweight.normal.font,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
