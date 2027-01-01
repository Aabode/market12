import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/screens/bottom%20navigation%20bar/bottom_navbar.dart';
import 'package:classified_marketplace_demo/views/widgets/navigation_transitions.dart';
import 'package:get/get.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../models/onboarding_model.dart';
import '../../../utils/app_font_sizes.dart';
import '../../../utils/app_font_weights.dart';
import '../../../utils/responsive_sizes.dart';
import '../../widgets/custom_text.dart';
import 'package:circle_progress_bar/circle_progress_bar.dart';
import 'package:animator/animator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  String currentTitle = '';
  int currentPageIndex = 0;

  List<OnBoardingScreenModel> onBoardingList = [
    OnBoardingScreenModel(
      image: AppAssets.onboarding_1,
      title: 'Buy, sell, request, exchange any item easily',
    ),
    OnBoardingScreenModel(
      image: AppAssets.onboarding_2,
      title: 'Add post and buy as per you,r wish',
    ),
    OnBoardingScreenModel(
      image: AppAssets.onboarding_3,
      title: 'Call or Chat Advertiser directly through app',
    ),
  ];
  @override
  void initState() {
    super.initState();
    currentTitle = onBoardingList[currentPageIndex].title;
    // Future.delayed(const Duration(milliseconds: 600), () {
    //   setState(() {
    //     isImageAnimate = true;
    //   });
    // });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preload images
    for (var item in onBoardingList) {
      precacheImage(AssetImage(item.image), context);
    }
  }

  Future<void> _openMarketplace() async {
    if (!mounted) return;
    await Get.offAllNamed(AppRouteNames.home);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.onboardingBg),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                controller: controller,
                itemCount: onBoardingList.length,
                clipBehavior: Clip.none,
                onPageChanged: (int index) {
                  setState(() {
                    currentPageIndex = index;
                    currentTitle = onBoardingList[index].title;
                  });
                  // Preload next image
                  if (index < onBoardingList.length - 1) {
                    precacheImage(
                      AssetImage(onBoardingList[index + 1].image),
                      context,
                    );
                  }
                },
                itemBuilder: (_, index) {
                  return SizedBox(
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Animator<double>(
                            duration: const Duration(milliseconds: 2000),
                            cycles: 0,
                            curve: Curves.easeInOut,
                            tween: Tween<double>(begin: 0.0, end: 10.0),
                            builder: (context, animatorState, child) => Column(
                              children: [
                                SizedBox(height: animatorState.value * 3),
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: ResponsiveSize.h * 80,
                                    left: ResponsiveSize.w * 30,
                                    right: ResponsiveSize.w * 30,
                                    bottom: ResponsiveSize.h * 30,
                                  ),
                                  child: SizedBox(
                                    child: Transform.translate(
                                      offset: const Offset(0, 30),
                                      child: Transform.scale(
                                        scale: 1.09,
                                        child: Image.asset(
                                          onBoardingList[index].image,
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.40,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveSize.w * 37),
              child: Column(
                children: [
                  Center(
                    child: SmoothPageIndicator(
                      controller: controller,
                      count: onBoardingList.length,
                      effect: WormEffect(
                        dotHeight: ResponsiveSize.h * 9,
                        dotWidth: 15,
                        activeDotColor: scheme.secondary,
                        dotColor: Colors.white.withOpacity(0.35),
                      ),
                      onDotClicked: (index) => controller.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
                  20.height,
                  Center(
                    child: TextWidget(
                      textAlign: TextAlign.center,
                      color: Colors.white,
                      fontSize: AppFontSize.largetitle,
                      fontWeight: AppFontweight.semi_bold.font,
                      text: currentTitle,
                    ),
                  ),
                  20.height,
                  GestureDetector(
                    onTap: currentPageIndex == 2
                        ? _openMarketplace
                        : () {
                            controller.animateToPage(
                              currentPageIndex + 1,
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.linearToEaseOut,
                            );
                          },
                    child: SizedBox(
                      height: ResponsiveSize.h * 67,
                      width: ResponsiveSize.w * 67,
                      child: CircleProgressBar(
                        strokeWidth: 3,
                        backgroundColor: Colors.white.withOpacity(0.25),
                        foregroundColor: scheme.secondary,
                        value:
                            ((currentPageIndex + 1) *
                            1.0 /
                            onBoardingList.length),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(11.0),
                                child: Image.asset(
                                  AppAssets.onboardingArrow,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  10.height,
                  TextButton(
                    onPressed: _openMarketplace,
                    child: TextWidget(
                      color: scheme.secondary,
                      fontSize: AppFontSize.title,
                      fontWeight: AppFontweight.semi_bold.font,
                      text: 'Skip',
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final signedIn = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) => const AuthScreen(),
                        ),
                      );
                      if (signedIn == true && mounted) {
                        Navigator.pushReplacement(
                          context,
                          BottomToTopTransition(const BottomNavBar()),
                        );
                      }
                    },
                    child: TextWidget(
                      color: scheme.secondary,
                      fontSize: AppFontSize.title,
                      fontWeight: AppFontweight.semi_bold.font,
                      text: 'Sign in',
                    ),
                  ),
                  20.height,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
