import 'advertisement.dart';

/// Typed envelope returned by the search_advertisements PostgreSQL function.
class AdvertisementSearchResult {
  final List<Advertisement> items;
  final int total;
  final int page;
  final int pageSize;

  const AdvertisementSearchResult({
    this.items = const <Advertisement>[],
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory AdvertisementSearchResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (row) => Advertisement.fromJson(
                Map<String, dynamic>.from(row),
              ),
            )
            .toList(growable: false)
        : const <Advertisement>[];
    return AdvertisementSearchResult(
      items: items,
      total: _integer(json['total']) ?? items.length,
      page: _integer(json['page']) ?? 1,
      pageSize: _integer(json['page_size']) ?? items.length,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': items.map((item) => item.toJson()).toList(growable: false),
        'total': total,
        'page': page,
        'page_size': pageSize,
      };

  static int? _integer(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
