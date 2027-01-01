import 'dart:async';

import 'package:classified_marketplace_demo/controllers/network_controller.dart';
import 'package:classified_marketplace_demo/core/state/async_status.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:get/get.dart';

/// Owns Home screen state and coordinates repository queries. Screens only
/// render these observables and forward user actions.
class HomeController extends GetxController {
  HomeController({MarketplaceRepository? repository})
      : _providedRepository = repository {
    final initialCategory = Get.arguments;
    if (initialCategory is String && initialCategory.isNotEmpty) {
      categoryId.value = initialCategory;
    }
    unawaited(initialize());
  }

  final MarketplaceRepository? _providedRepository;

  final RxList<Advertisement> advertisements = <Advertisement>[].obs;
  final RxList<Category> categories = <Category>[].obs;
  final RxString query = ''.obs;
  final Rx<String?> categoryId = Rx<String?>(null);
  num? minPrice;
  num? maxPrice;
  String? provinceId;
  int? cityId;
  String? condition;
  DateTime? postedAfter;
  String sort = 'newest';
  final Rx<AsyncStatus> advertisementStatus = AsyncStatus.loading.obs;
  final RxBool categoriesLoading = false.obs;
  final Rx<String?> advertisementError = Rx<String?>(null);
  final Rx<String?> categoryError = Rx<String?>(null);
  final RxBool advertisementsFromCache = false.obs;
  final RxBool categoriesFromCache = false.obs;

  Timer? _searchTimer;
  StreamSubscription<void>? _retrySubscription;
  int _requestSequence = 0;
  int _categoryRequestSequence = 0;

  MarketplaceRepository? get _repository {
    if (_providedRepository != null) return _providedRepository;
    return Get.isRegistered<MarketplaceRepository>()
        ? Get.find<MarketplaceRepository>()
        : null;
  }

  NetworkController? get _network {
    return Get.isRegistered<NetworkController>()
        ? Get.find<NetworkController>()
        : null;
  }

  Future<void> initialize() async {
    _retrySubscription = _network?.retries.listen((_) {
      unawaited(refresh());
    });
    await Future.wait<void>(<Future<void>>[
      loadCategories(),
      loadAdvertisements(),
    ]);
  }

  Future<void> loadCategories({bool forceRefresh = false}) async {
    final request = ++_categoryRequestSequence;
    final repository = _repository;
    categoriesFromCache.value = false;
    categoriesLoading.value = true;
    categoryError.value = null;
    if (repository == null) {
      categoriesLoading.value = false;
      categoryError.value =
          'Supabase is not configured. Add the client URL and anon key.';
      return;
    }
    try {
      final result = await repository.fetchCategoryModelsWithCache(
        forceRefresh: forceRefresh,
      );
      if (request != _categoryRequestSequence) return;
      categories.value = result.value;
      categoriesFromCache.value = result.fromCache;
      categoryError.value = null;
    } on Object catch (error) {
      if (request != _categoryRequestSequence) return;
      categoryError.value = AppErrorHandler.from(
        error,
        fallback: 'Categories could not be loaded.',
      ).message;
    } finally {
      if (request == _categoryRequestSequence) {
        categoriesLoading.value = false;
      }
    }
  }

  Future<void> loadAdvertisements() => _loadAdvertisements(forceRefresh: false);

  Future<void> reloadAdvertisements() => _loadAdvertisements(forceRefresh: true);

  Future<void> _loadAdvertisements({required bool forceRefresh}) async {
    final request = ++_requestSequence;
    final repository = _repository;
    advertisementsFromCache.value = false;
    if (repository == null) {
      advertisementStatus.value = AsyncStatus.error;
      advertisementError.value =
          'Supabase is not configured. Add the client URL and anon key.';
      return;
    }

    advertisementStatus.value = AsyncStatus.loading;
    advertisementError.value = null;
    final search = query.value.trim();
    try {
      final result = await repository.searchAdvertisementResultWithCache(
        query: search.isEmpty ? null : search,
        categoryId: categoryId.value,
        minPrice: minPrice,
        maxPrice: maxPrice,
        provinceId: provinceId,
        cityId: cityId,
        condition: condition,
        postedAfter: postedAfter,
        pageSize: 20,
        sort: sort,
        forceRefresh: forceRefresh,
      );
      if (request != _requestSequence) return;
      advertisements.value = result.value.items;
      advertisementsFromCache.value = result.fromCache;
      advertisementStatus.value = result.value.items.isEmpty
          ? AsyncStatus.empty
          : AsyncStatus.success;
    } on Object catch (error) {
      if (request != _requestSequence) return;
      advertisementStatus.value = AsyncStatus.error;
      advertisementError.value = AppErrorHandler.from(
        error,
        fallback: 'Advertisements could not be loaded. Please try again.',
      ).message;
    }
  }

  void onQueryChanged(String value) {
    query.value = value;
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(loadAdvertisements());
    });
  }

  void search(String value) {
    _searchTimer?.cancel();
    query.value = value.trim();
    unawaited(loadAdvertisements());
  }

  void selectCategory(String? id) {
    categoryId.value = id;
    unawaited(loadAdvertisements());
  }

  void applyFilters({
    num? minimumPrice,
    num? maximumPrice,
    String? selectedProvinceId,
    int? selectedCityId,
    String? selectedCondition,
    DateTime? selectedPostedAfter,
    required String selectedSort,
  }) {
    minPrice = minimumPrice;
    maxPrice = maximumPrice;
    provinceId = selectedProvinceId;
    cityId = selectedCityId;
    condition = selectedCondition;
    postedAfter = selectedPostedAfter;
    sort = selectedSort;
    unawaited(loadAdvertisements());
  }

  Future<void> refresh() async {
    await Future.wait<void>(<Future<void>>[
      loadCategories(forceRefresh: true),
      reloadAdvertisements(),
    ]);
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    _retrySubscription?.cancel();
    _requestSequence++;
    _categoryRequestSequence++;
    super.onClose();
  }
}
