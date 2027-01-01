class Advertisement {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String? categoryId;
  final num? price;
  final String currency;
  final String status;
  final String? moderationNote;
  final String? imageUrl;
  final bool isFeatured;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? publishedAt;

  const Advertisement({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    this.categoryId,
    this.price,
    this.currency = 'AFN',
    this.status = 'draft',
    this.moderationNote,
    this.imageUrl,
    this.isFeatured = false,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    return Advertisement(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: _string(json['description']),
      categoryId: _string(json['category_id']),
      price: _number(json['price']),
      currency: json['currency']?.toString() ?? 'AFN',
      status: json['status']?.toString() ?? 'draft',
      moderationNote: _string(json['moderation_note']),
      imageUrl: _httpsUrl(json['image_url'] ?? json['image'] ?? json['url']),
      isFeatured: json['is_featured'] == true,
      createdAt: _date(json['created_at']),
      updatedAt: _date(json['updated_at']),
      publishedAt: _date(json['published_at']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'owner_id': ownerId,
        'title': title,
        'description': description,
        'category_id': categoryId,
        'price': price,
        'currency': currency,
        'status': status,
        'moderation_note': moderationNote,
        if (imageUrl != null) 'image_url': imageUrl,
        'is_featured': isFeatured,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'published_at': publishedAt?.toIso8601String(),
      };

  String get displayTitle => title.trim().isEmpty ? 'Untitled advertisement' : title;

  static String? _string(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static num? _number(Object? value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static DateTime? _date(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '');

  static String? _httpsUrl(Object? value) {
    final url = _string(value);
    return url != null && url.startsWith('https://') ? url : null;
  }
}
