import 'package:classified_marketplace_demo/controllers/create_ad_select_category_controller.dart';
import 'package:classified_marketplace_demo/modules/create_ad/category_catalog.dart';
import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/responsive_sizes.dart';
import '../../../widgets/custom_text.dart';

class CreateAdCategoryScreen extends StatelessWidget {
  const CreateAdCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CreateAddSelectCategoryController>()
        ? Get.find<CreateAddSelectCategoryController>()
        : Get.put(CreateAddSelectCategoryController(), permanent: true);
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
                text: 'What are you listing?',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Choose the category that your ad fits into.',
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: AppFontSize.discription,
                fontWeight: AppFontweight.normal.font,
              ),
              20.height,
              ...List.generate(
                CreateAdCategoriesList.categoryList.length,
                (index) => InkWell(
                  onTap: () {
                    controller.selectCategory(
                      CreateAdCategoriesList.categoryList[index].title,
                    );
                    Get.toNamed(
                      AppRouteNames.createAdSubCategory,
                      arguments:
                          CreateAdCategoriesList.categoryList[index].categoryList,
                    );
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
                          text:
                              CreateAdCategoriesList.categoryList[index].title,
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
