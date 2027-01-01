import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../controllers/create_ad_select_category_controller.dart';
import '../../../../../../utils/app_font_sizes.dart';
import '../../../../../../utils/app_font_weights.dart';
import '../../../../../../localization/app_localization.dart';
import '../../../../../../utils/responsive_sizes.dart';
import '../../../../../widgets/custom_text.dart';

class CreateAdSubCategoryItemsScreen extends StatelessWidget {
  const CreateAdSubCategoryItemsScreen({super.key});
  static const List<String> items = <String>[
    'Sedan',
    'SUV',
    'Hatchback',
    'Coupe',
    'Convertible',
    'Pickup Truck',
    'Minivan',
    'Station Wagon',
    'Sports Car',
    'Diesel',
    'Hybrid/Electric',
    'Luxury Car',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = CreateAddSelectCategoryController.instance;
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              50.height,
              Transform.translate(
                offset: Offset(
                  Directionality.of(context) == TextDirection.rtl
                      ? ResponsiveSize.w * 8
                      : -ResponsiveSize.w * 8,
                  0,
                ),
                child: IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_forward_rounded
                        : Icons.arrow_back_rounded,
                    size: ResponsiveSize.h * 22,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              20.height,
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Now choose the right category for your ad:',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              TextWidget(
                textAlign: TextAlign.start,
                text:
                    "${AppLocalization.translate('Home', context)} / ${AppLocalization.translate(controller.selectedCategory.value, context)} / ${AppLocalization.translate('Cars', context)}",
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: AppFontSize.discription,
                fontWeight: AppFontweight.normal.font,
              ),
              20.height,
              ...List.generate(
                items.length,
                (index) => InkWell(
                  onTap: () {
                    controller.goToAddDetailsScreen();
                  },
                  child: Container(
                    height: ResponsiveSize.h * 40,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border(
                        top: index == 0
                            ? const BorderSide(
                                color: Colors.transparent,
                                width: 0,
                              )
                            : BorderSide(
                                color: Theme.of(context).colorScheme.outlineVariant,
                                width: 1,
                              ),
                      ),
                    ),
                    child: Row(
                      children: [
                        TextWidget(
                          text: items[index],
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: AppFontSize.title,
                          fontWeight: AppFontweight.normal.font,
                        ),
                      ],
                    ),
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
