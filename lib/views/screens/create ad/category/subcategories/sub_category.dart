import 'package:classified_marketplace_demo/controller/create_ad_select_category_contr.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/navigation_transitions.dart';
import 'items/items.dart';

class CreateAdSubCategoryScreen extends StatelessWidget {
  final List subCategoryList;
  const CreateAdSubCategoryScreen({super.key, required this.subCategoryList});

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
                offset: Offset(-ResponsiveSize.w * 8, 0),
                child: IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: ResponsiveSize.h * 22,
                    color: AppColors.titleColor,
                  ),
                ),
              ),
              20.height,
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Now choose the right category for your ad:',
                color: AppColors.titleColor,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Home / ${controller.selectedCategory}',
                color: AppColors.subtitleColor,
                fontSize: AppFontSize.discription,
                fontWeight: AppFontweight.normal.font,
              ),
              20.height,
              ...List.generate(
                subCategoryList.length,
                (index) => InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      RightToLeftTransition(CreateAdSubCategoryItemsScreen()),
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
                            : const BorderSide(
                                color: AppColors.textFieldBorderColor,
                                width: 1,
                              ),
                      ),
                    ),
                    child: Row(
                      children: [
                        TextWidget(
                          text: subCategoryList[index],
                          color: AppColors.titleColor,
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
