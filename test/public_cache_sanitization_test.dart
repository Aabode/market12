import 'dart:convert';

import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeMarketplaceRepository extends MarketplaceRepository {
  _FakeMarketplaceRepository(this.result, PublicMarketplaceCache cache)
      : super(publicCache: cache);

  final Map<String, dynamic> result;

  @override
  Future<Map<String, dynamic>> searchAdvertisements({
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
  }) async => result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('public search cache rewrites legacy entries and sanitizes writes', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'unrelated_preference': 'keep',
    });
    final preferences = await SharedPreferences.getInstance();
    final cache = PublicMarketplaceCache(preferences: preferences);
    final key = PublicMarketplaceCache.searchKey();
    await cache.writeSearch(key, <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
          'owner_id': '11111111-1111-4111-8111-111111111111',
          'title': 'Legacy public ad',
          'status': 'approved',
          'image_path':
              'advertisements/11111111-1111-4111-8111-111111111111/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/photo.jpg',
          'image': 'https://signed.example/legacy-image',
          'url': 'https://signed.example/legacy-alias',
          'signed_url': 'https://signed.example/legacy-signed',
          'moderation_note': null,
          'private_note': 'must not be persisted',
        },
      ],
      'total': 1,
      'page': 1,
      'page_size': 20,
    });

    final repository = _FakeMarketplaceRepository(
      <String, dynamic>{
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
            'owner_id': '11111111-1111-4111-8111-111111111111',
            'title': 'Fresh public ad',
            'status': 'approved',
            'image_path':
                'advertisements/11111111-1111-4111-8111-111111111111/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/photo.jpg',
            'image_url': 'https://signed.example/fresh-image',
            'moderation_note': null,
          },
        ],
        'total': 1,
        'page': 1,
        'page_size': 20,
      },
      cache,
    );

    void expectSanitizedStorage() {
      final raw = preferences.getString(key);
      expect(raw, isNotNull);
      final stored = jsonDecode(raw!) as Map;
      final item = ((stored['value'] as Map)['items'] as List).single as Map;
      for (final sensitiveKey in <String>[
        'image_url',
        'imageUrl',
        'image',
        'url',
        'signed_url',
        'signedUrl',
        'moderation_note',
        'moderationNote',
        'private_note',
      ]) {
        expect(item.containsKey(sensitiveKey), isFalse, reason: sensitiveKey);
      }
      expect(item['image_path'], isA<String>());
      expect(preferences.getString('unrelated_preference'), 'keep');
    }

    final legacy = await repository.searchAdvertisementResultWithCache();
    expect(legacy.fromCache, isTrue);
    expect(legacy.value.items.single.imageUrl, isNull);
    expectSanitizedStorage();

    final fresh = await repository.searchAdvertisementResultWithCache(
      forceRefresh: true,
    );
    expect(fresh.fromCache, isFalse);
    expectSanitizedStorage();

    final cached = await repository.searchAdvertisementResultWithCache();
    expect(cached.fromCache, isTrue);
    expect(cached.value.items.single.imageUrl, isNull);
  });
}
