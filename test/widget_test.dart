import 'package:classified_marketplace_demo/controllers/locale_controller.dart';
import 'package:classified_marketplace_demo/data/reference/afghanistan_location_data.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/utils/app_market.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/utils/marketplace_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Afghan market defaults and price format', () {
    expect(AppMarket.countryCode, 'AF');
    expect(AppMarket.defaultCountry, 'Afghanistan');
    expect(AppMarket.defaultLocation, 'Afghanistan');
    expect(AppMarket.callingCode, '+93');
    expect(AppMarket.currencyCode, 'AFN');
    expect(AppMarket.formatPrice(1204), '1,204 ؋');
    expect(AppMarket.formatPrice(55132184), '55,132,184 ؋');
  });

  test('Marketplace rows handle nullable prices and reject storage paths', () {
    final row = <String, dynamic>{
      'title': 'Test item',
      'price': 1204,
      'image': 'advertisements/owner/ad/token.jpg',
    };
    expect(MarketplaceData.title(row), 'Test item');
    expect(MarketplaceData.formatPrice(row), '1,204 ؋');
    expect(MarketplaceData.imageUrl(row), isNull);
    expect(
      MarketplaceData.formatPrice(<String, dynamic>{'price': null}),
      'Price not set',
    );
    row['image_url'] = 'https://example.com/item.jpg';
    expect(MarketplaceData.imageUrl(row), 'https://example.com/item.jpg');
  });

  test('Afghan location reference has 34 provinces and no city dataset', () {
    final provinces = AfghanistanLocationData.provinces;
    expect(provinces, hasLength(34));
    expect(provinces.map((province) => province.id).toSet(), hasLength(34));
    expect(
      provinces.every(
        (province) =>
            province.nameEn.isNotEmpty &&
            province.nameFa != null &&
            province.namePs != null,
      ),
      isTrue,
    );
  });

  test('Province names support Dari, Pashto, and English', () {
    final kunduz = AfghanistanLocationData.provinces.firstWhere(
      (province) => province.id == 'kunduz',
    );
    expect(kunduz.nameFor('fa'), 'کندز');
    expect(kunduz.nameFor('ps'), 'کندوز');
    expect(kunduz.nameFor('en'), 'Kunduz');
  });

  test('Dari translations cover navigation and dialogs', () {
    expect(AppLocalization.translateForLanguage('Home', 'fa'), 'خانه');
    expect(
      AppLocalization.translateForLanguage('Select Language', 'fa'),
      'انتخاب زبان',
    );
    expect(
      AppLocalization.translateForLanguage('Post Your Add', 'fa'),
      'انتشار آگهی',
    );
    expect(
      AppLocalization.translateForLanguage('Cancel', 'fa'),
      'لغو کردن',
    );
    expect(AppLocalization.translateForLanguage('Province', 'fa'), 'ولایت');
    expect(
      AppLocalization.translateForLanguage('Save location', 'fa'),
      'ذخیره موقعیت',
    );
    expect(AppLocalization.translateForLanguage('Appearance', 'fa'), 'ظاهر');
  });

  test('Dari and Pashto use RTL while English uses LTR', () {
    expect(LocaleController.isRtlLanguage('fa'), isTrue);
    expect(LocaleController.isRtlLanguage('ps'), isTrue);
    expect(LocaleController.isRtlLanguage('en'), isFalse);
  });

  test('Light and dark themes have distinct color schemes', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(
      AppTheme.light.scaffoldBackgroundColor,
      isNot(AppTheme.dark.scaffoldBackgroundColor),
    );
  });

  test('Pashto translations and English fallback', () {
    expect(AppLocalization.translateForLanguage('Home', 'ps'), 'کور');
    expect(
      AppLocalization.translateForLanguage('Select Language', 'ps'),
      'ژبه غوره کړئ',
    );
    expect(AppLocalization.translateForLanguage('City', 'ps'), 'ښار');
    expect(
      AppLocalization.translateForLanguage('Save location', 'ps'),
      'موقعیت خوندي کړئ',
    );
    expect(AppLocalization.translateForLanguage('Loading', 'ps'), 'بارول');
    expect(AppLocalization.translateForLanguage('Home', 'en'), 'Home');
    expect(
      AppLocalization.translateForLanguage('Unknown source string', 'fa'),
      'Unknown source string',
    );
  });
}
