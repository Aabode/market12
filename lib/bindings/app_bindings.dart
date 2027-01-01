import 'package:classified_marketplace_demo/controllers/create_ad_select_category_controller.dart';
import 'package:classified_marketplace_demo/controllers/home_controller.dart';
import 'package:classified_marketplace_demo/controllers/my_ads_controller.dart';
import 'package:classified_marketplace_demo/controllers/notification_controller.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:get/get.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HomeController>()) {
      Get.lazyPut<HomeController>(() => HomeController());
    }
  }
}

class MyAdsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MyAdsController>()) {
      Get.lazyPut<MyAdsController>(() => MyAdsController(
            repository: Get.isRegistered<MarketplaceRepository>()
                ? Get.find<MarketplaceRepository>()
                : null,
            authService: Get.isRegistered<AuthService>()
                ? Get.find<AuthService>()
                : null,
          ));
    }
  }
}

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NotificationController>()) {
      Get.lazyPut<NotificationController>(() => NotificationController(
            repository: Get.isRegistered<MarketplaceRepository>()
                ? Get.find<MarketplaceRepository>()
                : null,
            authService: Get.isRegistered<AuthService>()
                ? Get.find<AuthService>()
                : null,
          ));
    }
  }
}

class CreateAdCategoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CreateAddSelectCategoryController>()) {
      Get.put<CreateAddSelectCategoryController>(
        CreateAddSelectCategoryController(),
        permanent: true,
      );
    }
  }
}
