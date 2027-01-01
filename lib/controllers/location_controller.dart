import 'package:classified_marketplace_demo/models/location_models.dart';
import 'package:classified_marketplace_demo/data/repositories/location_repository.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationController extends GetxController {
  static const String _provinceKey = 'afghan_bazar_province_id';
  static const String _cityKey = 'afghan_bazar_city_id';

  final LocationRepository repository;
  final SharedPreferences? _preferences;

  final RxList<Province> provinces = <Province>[].obs;
  final RxList<City> cities = <City>[].obs;
  final Rx<Province?> selectedProvince = Rx<Province?>(null);
  final Rx<City?> selectedCity = Rx<City?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  LocationController({
    LocationRepository? repository,
    SharedPreferences? preferences,
  })  : repository = repository ?? LocationRepository(),
        _preferences = preferences {
    initialize();
  }

  Future<void> initialize() async {
    await loadProvinces();
    await _restoreSavedLocation();
  }

  Future<void> loadProvinces() async {
    isLoading.value = true;
    try {
      provinces.value = await repository.fetchProvinces();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _restoreSavedLocation() async {
    try {
      final preferences = _preferences ?? await SharedPreferences.getInstance();
      final provinceId = preferences.getString(_provinceKey);
      if (provinceId == null) return;

      Province? province;
      for (final item in provinces.value) {
        if (item.id == provinceId) {
          province = item;
          break;
        }
      }
      if (province == null) return;

      selectedProvince.value = province;
      await _loadCities(province.id);

      final cityId = preferences.getString(_cityKey);
      if (cityId == null || cityId.isEmpty) return;
      for (final city in cities.value) {
        if (city.id?.toString() == cityId) {
          selectedCity.value = city;
          break;
        }
      }
    } on Object {
      // The selector remains usable with an empty in-memory selection.
    }
  }

  Future<void> selectProvince(Province province) async {
    selectedProvince.value = province;
    selectedCity.value = null;
    cities.clear();
    await _loadCities(province.id);
  }

  void selectCity(City city) {
    selectedCity.value = city;
  }

  Future<void> _loadCities(String provinceId) async {
    isLoading.value = true;
    try {
      final result = await repository.fetchCities(provinceId);
      // Ignore a slow response if the user has already changed province.
      if (selectedProvince.value?.id == provinceId) {
        cities.value = result;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveLocation() async {
    final province = selectedProvince.value;
    if (province == null) return;

    isSaving.value = true;
    try {
      try {
        final preferences =
            _preferences ?? await SharedPreferences.getInstance();
        await preferences.setString(_provinceKey, province.id);
        await preferences.setString(
          _cityKey,
          selectedCity.value?.id?.toString() ?? '',
        );
      } on Object {
        // Keep the in-memory selection if device storage is unavailable.
      }

      try {
        // Remote persistence requires Supabase Auth; the local selection remains
        // available until an authenticated user is connected.
        await repository.saveLocation(
          LocationSelection(
            province: province,
            city: selectedCity.value,
          ),
        );
      } on Object {
        // Keep the local selection if the backend is unavailable.
      }
    } finally {
      isSaving.value = false;
    }
  }
}
