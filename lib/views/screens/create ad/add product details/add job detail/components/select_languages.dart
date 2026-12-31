import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../../utils/app_colors.dart';
import '../../../../../../utils/app_font_sizes.dart';
import '../../../../../../utils/app_font_weights.dart';
import '../../../../../../utils/responsive_sizes.dart';
import '../../../../../widgets/custom_checkbox.dart';

class CreateAdAddJobDetailSelectLanguages extends StatefulWidget {
  const CreateAdAddJobDetailSelectLanguages({super.key});

  @override
  State<CreateAdAddJobDetailSelectLanguages> createState() =>
      _CreateAdAddJobDetailSelectLanguagesState();
}

class _CreateAdAddJobDetailSelectLanguagesState
    extends State<CreateAdAddJobDetailSelectLanguages> {
  ExpansionTileController controller1 = ExpansionTileController();
  bool isicon = false;
  List<String> languages = [
    'English',
    'Arabic',
    'Hindi',
    'Russian',
    'French',
    'Italian',
  ];
  List<bool> languegesSelected = List.generate(6, (index) => false);
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      collapsedShape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.textFieldBorderColor,
          width: 1,
        ),
      ),
      collapsedBackgroundColor: Colors.transparent,
      shape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.textFieldBorderColor,
          width: 1,
        ),
      ),
      maintainState: true,
      childrenPadding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.topLeft,
      trailing: Padding(
        padding: EdgeInsets.only(right: ResponsiveSize.w * 10),
        child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Icon(
            !isicon
                ? Icons.arrow_drop_down_rounded
                : Icons.arrow_drop_up_rounded,
            color: AppColors.titleColor,
            size: ResponsiveSize.h * 25,
          ),
        ),
      ),
      onExpansionChanged: (bool onexpanded) {
        setState(() {
          isicon = onexpanded;
        });
      },
      tilePadding: const EdgeInsets.only(left: 16),
      clipBehavior: Clip.none,
      controller: controller1,
      backgroundColor: Colors.transparent,
      title: Row(
        children: [
          Image.asset(
            AppAssets.language,
            color: AppColors.primaryColor,
            height: ResponsiveSize.h * 22,
          ),
          12.width,
          TextWidget(
            text: 'Language',
            color: languegesSelected.contains(true)
                ? AppColors.titleColor
                : AppColors.textFieldhintColor,
            fontSize: AppFontSize.textFieldFontSize,
            fontWeight: AppFontweight.medium.font,
          ),
        ],
      ),
      children: <Widget>[
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          clipBehavior: Clip.none,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: ResponsiveSize.h * 40,
            mainAxisSpacing: ResponsiveSize.w * 0,
            crossAxisSpacing: ResponsiveSize.w * 10,
          ),
          itemCount: languages.length,
          itemBuilder: (BuildContext context, int index) {
            return Row(
              children: [
                CustomCheckBox(
                  checkBoxColor: AppColors.primaryColor,
                  onPressed: () {
                    setState(() {
                      languegesSelected[index] = !languegesSelected[index];
                    });
                  },
                  value: languegesSelected[index] == true ? true : false,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        languegesSelected[index] = !languegesSelected[index];
                      });
                    },
                    child: TextWidget(
                      color: AppColors.subtitleColor,
                      fontSize: AppFontSize.discription,
                      fontWeight: AppFontweight.normal.font,
                      text: languages[index],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
