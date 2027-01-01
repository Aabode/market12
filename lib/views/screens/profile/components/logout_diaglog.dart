// ignore_for_file: deprecated_member_use

import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../widgets/custom_text.dart';

// ignore: strict_top_level_inference
Future logoutDiaglog(context) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, setState) {
          final scheme = Theme.of(context).colorScheme;
          return Dialog(
            elevation: 0,
            clipBehavior: Clip.none,
            backgroundColor: Colors.transparent,
            child: SizedBox(
              height: 260,
              width: 290,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 210,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          TextWidget(
                            text: 'Logout',
                            color: scheme.primary,
                            fontSize: AppFontSize.screenTitle,
                            fontWeight: AppFontweight.extra_bold.font,
                          ),
                          const SizedBox(height: 5),
                          TextWidget(
                            text: 'Do you want to logout?',
                            color: scheme.onSurface,
                            fontSize: AppFontSize.discription,
                            fontWeight: AppFontweight.medium.font,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  Get.back();
                                },
                                child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: AppColors.redColor.withOpacity(0.10),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 20,
                                      color: AppColors.redColor,
                                    ),
                                  ),
                                ),
                              ),
                              30.width,
                              InkWell(
                                onTap: () async {
                                  final auth = Get.isRegistered<AuthService>()
                                      ? Get.find<AuthService>()
                                      : null;
                                  if (auth != null) {
                                    try {
                                      await auth.signOut();
                                    } catch (_) {
                                      // Keep the dialog open so the user can retry.
                                      return;
                                    }
                                  }
                                  Get.back();
                                },
                                child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: const Color(
                                      0xff00A006,
                                    ).withOpacity(0.10),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.done_rounded,
                                      size: 20,
                                      color: Color(0xff00A006),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface,
                      ),
                      child: Center(
                        child: Container(
                          height: 65,
                          width: 65,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.yellowColor,
                          ),
                          child: Center(
                            child: Image.asset(
                              AppAssets.logout,
                              color: scheme.onSecondary,
                              height: 35,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Transform.translate(
                      offset: const Offset(0, -10),
                      child: Transform.scale(
                        scale: 2,
                        child: Image.asset(
                          AppAssets.logoutDiaglogConfeti,
                          height: 50,
                          width: double.infinity,
                        ),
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
