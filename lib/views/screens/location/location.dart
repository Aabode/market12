import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_font_sizes.dart';
import '../../../utils/app_font_weights.dart';
import '../../../utils/app_images.dart';
import '../../../utils/responsive_sizes.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_textfield.dart';

// ignore: must_be_immutable
class SetLocation extends StatelessWidget {
  SetLocation({super.key});
  List<String> locations = [
    'Azad Kashmir, Pakistan',
    'Allama Iqbal Road, Mirpur',
    'Balochistan, Kashmir',
    'Islamabad Capital Territory, Pakistan',
    'Punjab, Pakistan',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Location'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            children: [
              10.height,
              customTextfield(
                hint: 'Search area, city or country',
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
              ),
              20.height,
              Row(
                children: [
                  Image.asset(
                    AppAssets.currentLocation,
                    height: ResponsiveSize.h * 22,
                  ),
                  8.width,
                  TextWidget(
                    fontSize: AppFontSize.sectiontitle,
                    color: AppColors.yellowColor,
                    fontWeight: AppFontweight.semi_bold.font,
                    text: 'Use Current Location',
                  ),
                ],
              ),
              20.height,
              Row(
                children: [
                  TextWidget(
                    fontSize: AppFontSize.sectiontitle,
                    color: AppColors.titleColor,
                    fontWeight: AppFontweight.medium.font,
                    text: 'Recent',
                  ),
                ],
              ),
              ...List.generate(
                locations.length,
                (index) => InkWell(
                  onTap: () {},
                  child: Column(
                    children: [
                      Container(
                        height: ResponsiveSize.h * 40,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.textFieldBorderColor,
                              width: 0.8,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextWidget(
                              color: AppColors.titleColor,
                              fontSize:
                                  AppFontSize.discription -
                                  ResponsiveSize.setHeight(1),
                              fontWeight: AppFontweight.medium.font,
                              text: locations[index],
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: ResponsiveSize.h * 16,
                                color: AppColors.titleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
