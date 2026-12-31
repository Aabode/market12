import 'package:flutter/material.dart';

import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_textfield.dart';

class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        customTextfield(
            hint: 'What are looking for?',
            borderColor: Colors.transparent,
            borderWidth: 0,
            fillColor: AppColors.textFieldFillColor,
            prefixWidget: Padding(
              padding: const EdgeInsets.all(12),
              child: Image.asset(
                AppAssets.search,
                color: AppColors.textFieldhintColor,
                height: ResponsiveSize.h * 22,
              ),
            ),
            suffixWidget: Container(
              width: 45,
              margin: const EdgeInsets.only(right: 5, top: 5, bottom: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.98),
                color: AppColors.primaryColor,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: Image.asset(
                    AppAssets.filter,
                    color: Colors.white,
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
