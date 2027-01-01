import 'dart:async';

import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('public cache persists JSON and hashes raw search text', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cache = PublicMarketplaceCache(preferences: preferences);
    final key = PublicMarketplaceCache.searchKey(query: 'Private search text');

    await cache.writeSearch(key, <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'public-ad', 'title': 'Public ad'},
      ],
      'total': 1,
      'page': 1,
      'page_size': 20,
    });

    final record = await cache.readSearch(key);
    expect(record, isNotNull);
    expect(key.contains('Private search text'), isFalse);
    expect(
      preferences.getKeys().any((storedKey) => storedKey.contains('Private')),
      isFalse,
    );
    await cache.clear();
    expect(await cache.readSearch(key), isNull);
  });

  test('search cache keys vary with public filters', () {
    final kabul = PublicMarketplaceCache.searchKey(provinceId: 'kabul');
    final herat = PublicMarketplaceCache.searchKey(provinceId: 'herat');
    final used = PublicMarketplaceCache.searchKey(condition: 'used');

    expect(kabul, isNot(herat));
    expect(kabul, isNot(used));
  });

  test('public cache cannot read or overwrite arbitrary preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'private_profile': 'do not expose',
    });
    final preferences = await SharedPreferences.getInstance();
    final cache = PublicMarketplaceCache(preferences: preferences);

    expect(await cache.readSearch('private_profile'), isNull);
    await cache.writeSearch('private_profile', <String, dynamic>{
      'replacement': 'not allowed',
    });
    await cache.removeSearch('private_profile');

    expect(preferences.getString('private_profile'), 'do not expose');
    expect(
      preferences.getKeys().where((key) => key.startsWith('public_marketplace:')),
      isEmpty,
    );
  });

  test('expired public records remain available only for stale fallback', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cache = PublicMarketplaceCache(
      preferences: preferences,
      ttl: Duration.zero,
    );
    final key = PublicMarketplaceCache.searchKey();
    await cache.writeSearch(key, <String, dynamic>{'items': <dynamic>[]});

    expect(await cache.readSearch(key), isNull);
    expect(
      (await cache.readSearch(key, allowExpired: true))?.value,
      isA<Map>(),
    );
  });

  test('bounded requests turn a hanging future into a safe timeout', () async {
    final pending = Completer<String>();

    await expectLater(
      NetworkService.runWithTimeout(
        () => pending.future,
        const Duration(milliseconds: 10),
      ),
      throwsA(
        isA<AppError>().having(
          (error) => error.code,
          'code',
          AppError.timeoutCode,
        ),
      ),
    );
    pending.complete('late result');
  });

  test('timeout errors become safe retryable messages', () {
    final error = AppErrorHandler.from(TimeoutException('socket'));

    expect(error.code, AppError.timeoutCode);
    expect(error.message, NetworkService.timeoutMessage);
    expect(error.message.contains('socket'), isFalse);
  });
}
