import 'package:classified_marketplace_demo/bindings/app_bindings.dart';
import 'package:classified_marketplace_demo/modules/my_ads/my_ads_screen.dart';
import 'package:classified_marketplace_demo/modules/notifications/notification_screen.dart';
import 'package:classified_marketplace_demo/modules/splash/splash_screen.dart';
import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/onboarding.dart';
import 'package:classified_marketplace_demo/views/screens/bottom%20navigation%20bar/bottom_navbar.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20animal%20&%20bird%20detail/add_animal_and_bird_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20electronic%20detail/add_electronics_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20family%20needs%20detail/add_family_need_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20job%20detail/add_job_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20number%20plate%20detail/add_number_and_plate_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20service%20detail/add_services_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/add%20product%20details/add%20vehicle%20detail/add_vehicle_detail.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/category.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/subcategories/items/items.dart';
import 'package:classified_marketplace_demo/views/screens/create%20ad/category/subcategories/sub_category.dart';
import 'package:classified_marketplace_demo/views/screens/location/location.dart';
import 'package:classified_marketplace_demo/views/screens/product%20categories/product_categories.dart';
import 'package:classified_marketplace_demo/views/screens/profile/profile.dart';
import 'package:get/get.dart';

class AppRoutes {
  const AppRoutes._();

  static const initial = AppRouteNames.splash;

  static final List<GetPage> pages = <GetPage>[
    GetPage(
      name: AppRouteNames.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRouteNames.onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: AppRouteNames.home,
      page: () => const BottomNavBar(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRouteNames.categories,
      page: () => ProductCategoriesScreen(),
    ),
    GetPage(
      name: AppRouteNames.createAdCategory,
      page: () => const CreateAdCategoryScreen(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdSubCategory,
      page: () => CreateAdSubCategoryScreen(
        subCategoryList: (Get.arguments as List?)?.cast<String>().toList() ??
            const <String>[],
      ),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdSubCategoryItems,
      page: () => const CreateAdSubCategoryItemsScreen(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdVehicle,
      page: () => const CreateAdAddVehicleDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdProperty,
      page: () => const CreateAdAddPropertyDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdElectronics,
      page: () => const CreateAdAddElectronicDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdAnimals,
      page: () => const CreateAdAddAnimalAndBirdDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdServices,
      page: () => const CreateAdAddServiceDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdJobs,
      page: () => const CreateAdAddJobDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdNumberPlates,
      page: () => const CreateAdAddNumberAndPlateDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.createAdFamilyNeeds,
      page: () => const CreateAdAddFamilyNeedDetail(),
      binding: CreateAdCategoryBinding(),
    ),
    GetPage(
      name: AppRouteNames.myAds,
      page: () => const MyAdsScreen(),
      binding: MyAdsBinding(),
    ),
    GetPage(
      name: AppRouteNames.notifications,
      page: () => const NotificationScreen(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: AppRouteNames.profile,
      page: () => const ProfileScreen(),
    ),
    GetPage(
      name: AppRouteNames.location,
      page: () => const SetLocation(),
    ),
    GetPage(
      name: AppRouteNames.signIn,
      page: () => const AuthScreen(),
    ),
  ];
}
