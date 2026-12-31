import 'package:classified_marketplace_demo/views/screens/authentication/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const ClassifiedmarketplaceApp());
}

class ClassifiedmarketplaceApp extends StatelessWidget {
  const ClassifiedmarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: const Size(375, 812));
    return GetMaterialApp(
      title: 'Classified Marketplace App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ).copyWith(scaffoldBackgroundColor: AppColors.backgroundColor),
      home: const OnboardingScreen(),
    );
  }
}
