import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:get/get.dart';

/// Selected-category state and a UI-independent route decision.
class CreateAddSelectCategoryController extends GetxController {
  static CreateAddSelectCategoryController get instance => Get.find();

  final RxString selectedCategory = ''.obs;

  static const Map<String, String> _detailRoutes = <String, String>{
    'Vehicles': AppRouteNames.createAdVehicle,
    'Properties': AppRouteNames.createAdProperty,
    'Electronics': AppRouteNames.createAdElectronics,
    'Animals & birds': AppRouteNames.createAdAnimals,
    'Services': AppRouteNames.createAdServices,
    'Jobs': AppRouteNames.createAdJobs,
    'Number & Plates': AppRouteNames.createAdNumberPlates,
    'Family Needs': AppRouteNames.createAdFamilyNeeds,
  };

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  String get selectedDetailRoute =>
      _detailRoutes[selectedCategory.value] ?? '';

  /// Kept optional for source compatibility; navigation no longer needs a
  /// BuildContext or imports any detail screen.
  Future<void> goToAddDetailsScreen({Object? context}) async {
    final route = selectedDetailRoute;
    if (route.isNotEmpty) await Get.toNamed(route);
  }
}
