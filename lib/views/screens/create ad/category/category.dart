import 'package:classified_marketplace_demo/controller/create_ad_select_category_contr.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/components/categories_list.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/subcategories/sub_category.dart';
import 'package:classified_marketplace_demo/views/widgets/navigation_transitions.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/responsive_sizes.dart';
import '../../../widgets/custom_text.dart';

class CreateAdCategoryScreen extends StatelessWidget {
  const CreateAdCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateAddSelectCategoryController());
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
                text: 'What are you listing?',
                color: AppColors.titleColor,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Choose the category that your ad fits into.',
                color: AppColors.subtitleColor,
                fontSize: AppFontSize.discription,
                fontWeight: AppFontweight.normal.font,
              ),
              20.height,
              ...List.generate(
                CreateAdCategoriesList.categoryList.length,
                (index) => InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      RightToLeftTransition(
                        CreateAdSubCategoryScreen(
                          subCategoryList: CreateAdCategoriesList
                              .categoryList[index]
                              .categoryList,
                        ),
                      ),
                    );
                    controller.selectedCategory.value = CreateAdCategoriesList
                        .categoryList[index]
                        .title
                        .toString();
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
                          text:
                              CreateAdCategoriesList.categoryList[index].title,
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
