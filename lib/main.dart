import 'package:classified_marketplace_demo/controllers/locale_controller.dart';
import 'package:classified_marketplace_demo/controllers/location_controller.dart';
import 'package:classified_marketplace_demo/controllers/network_controller.dart';
import 'package:classified_marketplace_demo/controllers/theme_controller.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/image_service.dart';
import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/data/repositories/location_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:classified_marketplace_demo/services/realtime_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/routes/app_routes.dart';
import 'package:classified_marketplace_demo/localization/app_localizations_delegate.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/widgets/network_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } on Object {
    // The locale controller keeps an in-memory selection if storage is unavailable.
  }
  Get.put(NetworkService());
  Get.put(NetworkController(service: Get.find<NetworkService>()));
  await SupabaseService.initialize();
  Get.put(LocaleController(preferences: preferences));
  Get.put(ThemeController(preferences: preferences));
  Get.put(
    LocationController(
      preferences: preferences,
      repository: LocationRepository(
        networkService: Get.find<NetworkService>(),
      ),
    ),
  );
  Get.put(AuthService(networkService: Get.find<NetworkService>()));
  final publicCache = PublicMarketplaceCache(preferences: preferences);
  Get.put(publicCache);
  Get.put(
    MarketplaceRepository(
      networkService: Get.find<NetworkService>(),
      publicCache: publicCache,
    ),
  );
  Get.put(ImageService(networkService: Get.find<NetworkService>()));
  Get.put(RealtimeService());
  runApp(const ClassifiedmarketplaceApp());
}

class ClassifiedmarketplaceApp extends StatelessWidget {
  const ClassifiedmarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController());
    final themeController = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : Get.put(ThemeController());

    return Obx(() {
      final selectedLocale = localeController.locale.value;
      final selectedThemeMode = themeController.themeMode.value;
      return GetMaterialApp(
        title: 'Afghan Bazar',
        debugShowCheckedModeBanner: false,
        locale: selectedLocale,
        themeMode: selectedThemeMode,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        supportedLocales: LocaleController.supportedLocales,
        localizationsDelegates: const [
          AppMaterialLocalizationsDelegate(),
          AppWidgetsLocalizationsDelegate(),
          AppCupertinoLocalizationsDelegate(),
        ],
        builder: (context, child) {
          ScreenUtil.init(context, designSize: const Size(375, 812));
          return Directionality(
            textDirection: localeController.isRtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Column(
              children: [
                const OfflineBanner(),
                Expanded(
                  child: child ?? const SizedBox.shrink(),
                ),
              ],
            ),
          );
        },
        initialRoute: AppRoutes.initial,
        getPages: AppRoutes.pages,
      );
    });
  }
}
