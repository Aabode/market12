import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../widgets/custom_text.dart';

// ignore: must_be_immutable
class ProfileHeader extends StatelessWidget {
  final bool isEditProfile;

  const ProfileHeader({super.key, this.isEditProfile = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: Image.asset(
              AppAssets.profileHeaderImg,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: ResponsiveSize.h * 50),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isEditProfile
                    ? IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: Container(
                          height: ResponsiveSize.h * 37,
                          width: ResponsiveSize.w * 37,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.whiteTextColor,
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Center(
                              child: Icon(
                                isRtl ? Icons.arrow_forward : Icons.arrow_back,
                                color: AppColors.whiteTextColor,
                              ),
                            ),
                          ),
                        ),
                      )
                    : const IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: null,
                        icon: SizedBox(),
                      ),
                TextWidget(
                  text: 'Profile',
                  color: AppColors.whiteTextColor,
                  fontSize: AppFontSize.screenTitle,
                  fontWeight: AppFontweight.bold.font,
                ),
                isEditProfile
                    ? const IconButton(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onPressed: null,
                        icon: SizedBox(),
                      )
                    : IconButton(
                        onPressed: () {
                          // Navigator.push(
                          //   context,
                          //   RightToLeftTransition(const EditProfileScreen()),
                          // );
                        },
                        icon: Icon(
                          Icons.edit,
                          size: ResponsiveSize.h * 22,
                          color: AppColors.whiteTextColor,
                        ),
                      ),
              ],
            ),
          ),
          Align(
            alignment: isRtl ? Alignment.bottomRight : Alignment.bottomLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                24.width,
                Container(
                  height: 120,
                  width: 120,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Center(
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(AppAssets.profileImg6),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                10.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextWidget(
                        text: 'Afghan Bazar user',
                        color: scheme.onSurface,
                        fontSize: AppFontSize.sectiontitle,
                        fontWeight: AppFontweight.semi_bold.font,
                      ),
                      TextWidget(
                        text: '',
                        color: scheme.onSurfaceVariant,
                        fontSize: AppFontSize.extraSmalldiscription,
                        fontWeight: AppFontweight.normal.font,
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
