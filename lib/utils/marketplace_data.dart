import 'app_market.dart';

/// Pure presentation helpers for rows returned by Supabase.
///
/// Keeping these conversions in one place prevents a malformed nullable database
/// value from breaking a screen and keeps demo prices/location data out of the
/// marketplace UI.
class MarketplaceData {
  const MarketplaceData._();

  static String id(Map<String, dynamic> row) => row['id']?.toString() ?? '';

  static String title(Map<String, dynamic> row) {
    final value = row['title']?.toString().trim();
    return value == null || value.isEmpty ? 'Untitled advertisement' : value;
  }

  static String description(Map<String, dynamic> row) =>
      row['description']?.toString().trim() ?? '';

  static String status(Map<String, dynamic> row) {
    final value = row['status']?.toString().trim();
    return value == null || value.isEmpty ? 'draft' : value;
  }

  static num? price(Map<String, dynamic> row) {
    final value = row['price'];
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static String formatPrice(Map<String, dynamic> row) {
    final amount = price(row);
    return amount == null ? 'Price not set' : AppMarket.formatPrice(amount);
  }

  /// Returns an HTTPS image only. A Storage path is not a display URL; private
  /// images must be authorized and converted to a signed URL by ImageService.
  static String? imageUrl(Map<String, dynamic> row) {
    for (final key in <String>['image_url', 'image', 'url']) {
      final value = row[key]?.toString().trim();
      if (value != null &&
          value.isNotEmpty &&
          value.startsWith('https://')) {
        return value;
      }
    }
    return null;
  }

  /// A compact, locale-independent date for list metadata.
  static String date(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '';
    final local = parsed.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  static String categoryName(
    Map<String, dynamic> row,
    Map<String, String> categoriesById,
  ) {
    final id = row['category_id']?.toString();
    return id == null ? '' : categoriesById[id] ?? '';
  }
}
