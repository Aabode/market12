import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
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
    'Dari',
    'Pashto',
    'English',
  ];
  List<bool> languegesSelected = List.generate(3, (index) => false);
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      collapsedShape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      collapsedBackgroundColor: Colors.transparent,
      shape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      maintainState: true,
      childrenPadding: const EdgeInsetsDirectional.only(start: 10, end: 10, bottom: 10),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Directionality.of(context) == TextDirection.rtl
          ? Alignment.topRight
          : Alignment.topLeft,
      trailing: Padding(
        padding: EdgeInsetsDirectional.only(end: ResponsiveSize.w * 10),
        child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Icon(
            !isicon
                ? Icons.arrow_drop_down_rounded
                : Icons.arrow_drop_up_rounded,
            color: Theme.of(context).colorScheme.onSurface,
            size: ResponsiveSize.h * 25,
          ),
        ),
      ),
      onExpansionChanged: (bool onexpanded) {
        setState(() {
          isicon = onexpanded;
        });
      },
      tilePadding: const EdgeInsetsDirectional.only(start: 16),
      clipBehavior: Clip.none,
      controller: controller1,
      backgroundColor: Colors.transparent,
      title: Row(
        children: [
          Image.asset(
            AppAssets.language,
            color: Theme.of(context).colorScheme.primary,
            height: ResponsiveSize.h * 22,
          ),
          12.width,
          TextWidget(
            text: 'Language',
            color: languegesSelected.contains(true)
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.onSurfaceVariant,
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
                  checkBoxColor: Theme.of(context).colorScheme.primary,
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
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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
