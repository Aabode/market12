import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/models/advertisement_search_result.dart';
import 'package:classified_marketplace_demo/models/app_notification.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('advertisement JSON is typed and rejects storage paths as URLs', () {
    final advertisement = Advertisement.fromJson(<String, dynamic>{
      'id': 'ad-1',
      'owner_id': 'owner-1',
      'title': '  Toyota  ',
      'price': '1204.50',
      'image': 'advertisements/owner-1/ad-1/private.jpg',
      'image_path':
          'advertisements/11111111-1111-4111-8111-111111111111/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/photo.jpg',
      'created_at': '2027-01-01T00:00:00Z',
    });

    expect(advertisement.id, 'ad-1');
    expect(advertisement.price, 1204.5);
    expect(advertisement.imageUrl, isNull);
    expect(advertisement.imagePath, startsWith('advertisements/'));
    expect(advertisement.createdAt, isNotNull);
  });

  test('advertisement location and condition survive JSON conversion', () {
    final advertisement = Advertisement.fromJson(<String, dynamic>{
      'id': 'ad-1',
      'owner_id': 'owner-1',
      'title': 'Local item',
      'province_id': 'kabul',
      'city_id': '12',
      'province_name_fa': 'کابل',
      'province_name_ps': 'کابل',
      'province_name_en': 'Kabul',
      'city_name_en': 'Kabul City',
      'condition': 'new',
    });

    expect(advertisement.provinceId, 'kabul');
    expect(advertisement.cityId, 12);
    expect(advertisement.condition, 'new');
    expect(advertisement.provinceNameFor('fa'), 'کابل');
    expect(advertisement.provinceNameFor('ps'), 'کابل');
    expect(advertisement.provinceNameFor('en'), 'Kabul');
    expect(advertisement.cityNameFor('en'), 'Kabul City');
    expect(advertisement.toJson()['province_id'], 'kabul');
    expect(advertisement.toJson()['city_id'], 12);
  });

  test('search RPC envelope preserves items and pagination', () {
    final result = AdvertisementSearchResult.fromJson(<String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'ad-1', 'owner_id': 'owner-1', 'title': 'Car'},
      ],
      'total': 8,
      'page': 2,
      'page_size': 1,
    });

    expect(result.items, hasLength(1));
    expect(result.items.single.title, 'Car');
    expect(result.total, 8);
    expect(result.page, 2);
    expect(result.pageSize, 1);
  });

  test('moderation status survives advertisement JSON round trips', () {
    final advertisement = Advertisement.fromJson(<String, dynamic>{
      'id': 'ad-1',
      'owner_id': 'owner-1',
      'title': 'Moderated item',
      'status': 'rejected',
      'moderation_note': 'Needs review',
    });

    expect(advertisement.status, 'rejected');
    expect(advertisement.moderationNote, 'Needs review');
    expect(advertisement.toJson()['status'], 'rejected');
    expect(advertisement.toJson()['moderation_note'], 'Needs review');
  });

  test('category localization falls back without changing source names', () {
    const category = Category(
      id: 'category-1',
      slug: 'vehicles',
      name: 'Vehicles',
      nameDari: 'موتر',
      namePashto: 'موټر',
      nameEnglish: 'Vehicles',
    );

    expect(category.nameFor('fa'), 'موتر');
    expect(category.nameFor('ps'), 'موټر');
    expect(category.nameFor('en'), 'Vehicles');
  });

  test('notification read updates create a new immutable value', () {
    final notification = AppNotification(
      id: 'notification-1',
      userId: 'user-1',
      type: 'marketplace',
      title: 'Update',
    );
    final readAt = DateTime.utc(2027, 1, 1);
    final updated = notification.withReadAt(readAt);

    expect(notification.isUnread, isTrue);
    expect(notification.readAt, isNull);
    expect(updated.isUnread, isFalse);
    expect(updated.readAt, readAt);
  });
}
