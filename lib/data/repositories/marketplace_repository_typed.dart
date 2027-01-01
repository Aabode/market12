import 'dart:convert';

import 'package:classified_marketplace_demo/core/state/data_result.dart';
import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/models/advertisement_search_result.dart';
import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/models/category.dart';

import 'marketplace_repository.dart';

/// Typed query boundary used by controllers. The original row-based methods
/// remain available for compatibility with existing integrations.
extension MarketplaceRepositoryTypedQueries on MarketplaceRepository {
  Future<AdvertisementSearchResult> searchAdvertisementResult({
    String? query,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? provinceId,
    int? cityId,
    String? condition,
    DateTime? postedAfter,
    String? status = 'approved',
    String? ownerId,
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
  }) async {
    final result = await searchAdvertisements(
      query: query,
      categoryId: categoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      provinceId: provinceId,
      cityId: cityId,
      condition: condition,
      postedAfter: postedAfter,
      status: status,
      ownerId: ownerId,
      page: page,
      pageSize: pageSize,
      sort: sort,
    );
    return AdvertisementSearchResult.fromJson(result);
  }

  Future<List<Advertisement>> searchAdvertisementModels({
    String? query,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? provinceId,
    int? cityId,
    String? condition,
    DateTime? postedAfter,
    String? status = 'approved',
    String? ownerId,
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
  }) async {
    final result = await searchAdvertisementResult(
      query: query,
      categoryId: categoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      provinceId: provinceId,
      cityId: cityId,
      condition: condition,
      postedAfter: postedAfter,
      status: status,
      ownerId: ownerId,
      page: page,
      pageSize: pageSize,
      sort: sort,
    );
    return result.items;
  }

  Future<List<Category>> fetchCategoryModels({
    bool forceRefresh = false,
  }) async {
    final rows = await fetchCategories(forceRefresh: forceRefresh);
    return rows.map(Category.fromJson).toList(growable: false);
  }

  /// Returns fresh network data when possible and clearly marks cached data.
  /// Only approved, non-owner searches are eligible for persistent caching.
  Future<DataResult<AdvertisementSearchResult>>
      searchAdvertisementResultWithCache({
    String? query,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? provinceId,
    int? cityId,
    String? condition,
    DateTime? postedAfter,
    String? status = 'approved',
    String? ownerId,
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
    bool forceRefresh = false,
  }) async {
    final cacheable = status == 'approved' && ownerId == null;
    final key = cacheable
        ? PublicMarketplaceCache.searchKey(
            query: query,
            categoryId: categoryId,
            minPrice: minPrice,
            maxPrice: maxPrice,
            provinceId: provinceId,
            cityId: cityId,
            condition: condition,
            postedAfter: postedAfter,
            status: status,
            ownerId: ownerId,
            page: page,
            pageSize: pageSize,
            sort: sort,
          )
        : '';

    if (cacheable && !forceRefresh) {
      final cached = await _cachedSearch(publicCache, key);
      if (cached != null) return DataResult(cached, fromCache: true);
    }

    try {
      final result = await searchAdvertisementResult(
        query: query,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
        provinceId: provinceId,
        cityId: cityId,
        condition: condition,
        postedAfter: postedAfter,
        status: status,
        ownerId: ownerId,
        page: page,
        pageSize: pageSize,
        sort: sort,
      );
      if (cacheable && _isPublicSearchResult(result)) {
        await publicCache.writeSearch(
          key,
          _publicSearchJson(result.toJson()),
        );
      }
      return DataResult(result);
    } on Object {
      if (cacheable) {
        final cached = await _cachedSearch(
          publicCache,
          key,
          allowExpired: true,
        );
        if (cached != null) return DataResult(cached, fromCache: true);
      }
      rethrow;
    }
  }

  Future<DataResult<List<Category>>> fetchCategoryModelsWithCache({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await publicCache.readCategories();
      final categories = _categoriesFromRows(cached);
      if (categories != null) return DataResult(categories, fromCache: true);
    }

    try {
      final result = await fetchCategoryModels(forceRefresh: forceRefresh);
      await publicCache.writeCategories(
        result.map((category) => category.toJson()).toList(growable: false),
      );
      return DataResult(result);
    } on Object {
      final cached = await publicCache.readCategories(allowExpired: true);
      final categories = _categoriesFromRows(cached);
      if (categories != null) return DataResult(categories, fromCache: true);
      rethrow;
    }
  }

  Future<List<Advertisement>> fetchOwnAdvertisementModels({
    int page = 1,
    int pageSize = 20,
  }) async {
    final rows = await fetchOwnAdvertisements(
      page: page,
      pageSize: pageSize,
    );
    return rows.map(Advertisement.fromJson).toList(growable: false);
  }

  Future<List<AppNotification>> fetchNotificationModels({
    bool unreadOnly = false,
    int limit = 50,
  }) async {
    final rows = await fetchNotifications(
      unreadOnly: unreadOnly,
      limit: limit,
    );
    return rows.map(AppNotification.fromJson).toList(growable: false);
  }
}

Future<AdvertisementSearchResult?> _cachedSearch(
  PublicMarketplaceCache cache,
  String key, {
  bool allowExpired = false,
}) async {
  try {
    final record = await cache.readSearch(key, allowExpired: allowExpired);
    if (record == null) return null;
    final value = record.value;
    if (value is! Map) {
      await cache.removeSearch(key);
      return null;
    }
    final json = Map<String, dynamic>.from(value);
    final rawItems = json['items'];
    if (rawItems is! List || rawItems.any((row) => row is! Map)) {
      await cache.removeSearch(key);
      return null;
    }
    final original = AdvertisementSearchResult.fromJson(json);
    if (!_isPublicSearchResult(original)) {
      await cache.removeSearch(key);
      return null;
    }
    final sanitized = _publicSearchJson(json);
    final cleaned = AdvertisementSearchResult.fromJson(sanitized);
    if (!_isPublicSearchResult(cleaned)) {
      await cache.removeSearch(key);
      return null;
    }
    if (jsonEncode(sanitized) != jsonEncode(json)) {
      // Rewrite legacy entries so signed URLs, moderation notes, and unknown
      // private fields are removed at rest as well as from the returned model.
      await cache.writeSearch(key, sanitized);
    }
    return cleaned;
  } on Object {
    await cache.removeSearch(key);
    return null;
  }
}

bool _isPublicSearchResult(AdvertisementSearchResult result) =>
    result.items.every(
      (item) => item.status == 'approved' && item.moderationNote == null,
    );

const List<String> _publicAdvertisementKeys = <String>[
  'id',
  'owner_id',
  'title',
  'description',
  'category_id',
  'province_id',
  'city_id',
  'province_name_fa',
  'province_name_ps',
  'province_name_en',
  'city_name_fa',
  'city_name_ps',
  'city_name_en',
  'condition',
  'price',
  'currency',
  'image_path',
  'status',
  'is_featured',
  'created_at',
  'updated_at',
  'published_at',
];

Map<String, dynamic> _publicSearchJson(Map<String, dynamic> json) {
  // Use an allowlist rather than trying to recognize every possible private
  // field. Unknown fields, signed URL aliases, and moderation notes are all
  // excluded from the persistent public representation.
  final items = json['items'];
  if (items is! List) return <String, dynamic>{};
  final publicItems = <Map<String, dynamic>>[];
  for (final row in items) {
    if (row is! Map) return <String, dynamic>{};
    final item = Map<String, dynamic>.from(row);
    publicItems.add(<String, dynamic>{
      for (final key in _publicAdvertisementKeys)
        if (item.containsKey(key)) key: item[key],
    });
  }
  return <String, dynamic>{
    'items': publicItems,
    if (json.containsKey('total')) 'total': json['total'],
    if (json.containsKey('page')) 'page': json['page'],
    if (json.containsKey('page_size')) 'page_size': json['page_size'],
  };
}

List<Category>? _categoriesFromRows(List<Map<String, dynamic>>? rows) {
  if (rows == null) return null;
  try {
    return rows.map(Category.fromJson).toList(growable: false);
  } on Object {
    return null;
  }
}
