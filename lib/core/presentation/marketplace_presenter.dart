import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/utils/app_market.dart';

/// Presentation-only formatting for typed marketplace models.
class MarketplacePresenter {
  const MarketplacePresenter._();

  static String formatPrice(Advertisement advertisement) {
    final price = advertisement.price;
    return price == null ? 'Price not set' : AppMarket.formatPrice(price);
  }

  static String date(DateTime? value) {
    if (value == null) return '';
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  static String? imageUrl(Advertisement advertisement) => advertisement.imageUrl;

  static String categoryName(
    Advertisement advertisement,
    Map<String, String> categoriesById,
  ) {
    final id = advertisement.categoryId;
    return id == null ? '' : categoriesById[id] ?? '';
  }
}
