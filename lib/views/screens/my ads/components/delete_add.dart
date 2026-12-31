// ignore_for_file: deprecated_member_use

import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../widgets/custom_btn.dart';
import '../../../widgets/custom_text.dart';

Future<void> deleteAdDiaglog(BuildContext context) async {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, setState) {
          return Dialog.fullscreen(
            backgroundColor: Colors.transparent,
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: ResponsiveSize.w * 300,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15.19),
                      ),
                      child: Column(
                        children: [
                          30.height,
                          Image.asset(
                            AppAssets.deleteImage,
                            height: ResponsiveSize.h * 76,
                          ),
                          12.height,
                          TextWidget(
                            textAlign: TextAlign.center,
                            fontSize: AppFontSize.title,
                            color: AppColors.titleColor,
                            fontWeight: AppFontweight.bold.font,
                            text: 'Are you sure you want to\nDelete',
                          ),
                          20.height,
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveSize.w * 40,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    centerContent: 'Cancle',
                                    onPressed: () {
                                      Get.back();
                                    },
                                    buttonColor: Colors.transparent,
                                    textColor: AppColors.redColor.withOpacity(
                                      0.8,
                                    ),
                                    borderColor: AppColors.redColor.withOpacity(
                                      0.8,
                                    ),
                                    height: ResponsiveSize.h * 40,
                                    fontSize: AppFontSize.discription,
                                    borderwidth: 1.5,
                                  ),
                                ),
                                12.width,
                                Expanded(
                                  child: CustomButton(
                                    centerContent: 'Yes ',
                                    onPressed: () {
                                      Get.back();
                                    },
                                    buttonColor: AppColors.redColor.withOpacity(
                                      0.8,
                                    ),
                                    height: ResponsiveSize.h * 40,
                                    fontSize: AppFontSize.discription,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          30.height,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
