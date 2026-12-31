import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/category.dart';
import 'package:classified_marketplace_demo/views/screens/my%20ads/my_ads.dart';
import 'package:classified_marketplace_demo/views/screens/profile/components/logout_diaglog.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_btn.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../models/onboarding_model.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../widgets/navigation_transitions.dart';

// ignore: must_be_immutable
class ProfileSettings extends StatelessWidget {
  ProfileSettings({super.key});
  List<OnBoardingScreenModel> settings = [
    OnBoardingScreenModel(image: AppAssets.myAdds, title: 'Add advertise'),
    OnBoardingScreenModel(image: AppAssets.myAdds, title: 'My adds'),
    OnBoardingScreenModel(image: AppAssets.favourite, title: 'Favourite'),
    OnBoardingScreenModel(image: AppAssets.blockUsers, title: 'Block User'),
    OnBoardingScreenModel(image: AppAssets.chats, title: 'Chat'),
    OnBoardingScreenModel(image: AppAssets.credit, title: 'Bidding Credit'),
    OnBoardingScreenModel(
      image: AppAssets.paidPackages,
      title: 'Paid Packages',
    ),
    OnBoardingScreenModel(image: AppAssets.promoteAdd, title: 'Promoted Ads'),
    OnBoardingScreenModel(
      image: AppAssets.bankAccount,
      title: 'Bank Account Detail',
    ),
    OnBoardingScreenModel(
      image: AppAssets.support,
      title: 'Support chat & help Center',
    ),
    OnBoardingScreenModel(image: AppAssets.languages, title: 'Language'),
    OnBoardingScreenModel(image: AppAssets.changeMode, title: 'Change Mode'),
    OnBoardingScreenModel(image: AppAssets.aboutUs, title: 'About Us'),
    OnBoardingScreenModel(
      image: AppAssets.share,
      title: 'Share Qatar Services App',
    ),
    OnBoardingScreenModel(
      image: AppAssets.favourite,
      title: 'Rate Qatar Services App',
    ),
    OnBoardingScreenModel(
      image: AppAssets.privacyPolicy,
      title: 'Privacy Policy',
    ),
    OnBoardingScreenModel(image: AppAssets.termsOfUse, title: 'Terms of Use'),
  ];
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ResponsiveSize.w * 5),
      child: Column(
        children: [
          ListView.builder(
            itemCount: settings.length,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () {
                  switch (index) {
                    case 0:
                      Navigator.push(
                        context,
                        BottomToTopTransition(const CreateAdCategoryScreen()),
                      );
                      break;
                    case 1:
                      Navigator.push(
                        context,
                        BottomToTopTransition(MyAdsScreen()),
                      );
                      break;
                    case 2:
                      break;
                    case 3:
                      break;
                    case 4:
                      break;
                    case 5:
                      // Navigator.push(context,
                      //     BottomToTopTransition(RecentChatsScreen()));
                      break;
                    case 6:
                      break;
                    case 7:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const PricingPlansScreen()));
                      break;
                    case 8:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const PricingPlansScreen()));
                      break;
                    case 9:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const PricingPlansScreen()));
                      break;
                    case 10:
                      break;
                    case 11:
                      break;
                    case 12:
                      break;
                    case 13:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const AboutUsScreen()));
                      break;
                    case 14:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const AboutUsScreen()));
                      break;
                    case 15:
                      // Navigator.push(context,
                      //     BottomToTopTransition(const AboutUsScreen()));
                      break;
                    case 16:
                      break;
                    default:
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveSize.h * 12,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: AppColors.textFieldBorderColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: ResponsiveSize.h * 40,
                        width: ResponsiveSize.w * 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.textFieldFillColor,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.asset(settings[index].image),
                          ),
                        ),
                      ),
                      12.width,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextWidget(
                              text: settings[index].title,
                              color: AppColors.titleColor,
                              fontSize: AppFontSize.title,
                              fontWeight: AppFontweight.medium.font,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.subtitleColor,
                        size: ResponsiveSize.h * 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          30.height,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: ResponsiveSize.w * 60),
            child: CustomButton(
              icon: Padding(
                padding: EdgeInsets.only(right: ResponsiveSize.w * 10),
                child: Image.asset(
                  AppAssets.logout,
                  height: ResponsiveSize.h * 22,
                ),
              ),
              centerContent: 'Log Out',
              onPressed: () {
                logoutDiaglog(context);
              },
            ),
          ),
          55.height,
        ],
      ),
    );
  }
}
