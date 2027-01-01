class Advertisement {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String? categoryId;
  final String? provinceId;
  final int? cityId;
  final String? provinceNameDari;
  final String? provinceNamePashto;
  final String? provinceNameEnglish;
  final String? cityNameDari;
  final String? cityNamePashto;
  final String? cityNameEnglish;
  final String condition;
  final num? price;
  final String currency;
  final String status;
  final String? moderationNote;
  final String? imageUrl;
  final String? imagePath;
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
    this.provinceId,
    this.cityId,
    this.provinceNameDari,
    this.provinceNamePashto,
    this.provinceNameEnglish,
    this.cityNameDari,
    this.cityNamePashto,
    this.cityNameEnglish,
    this.condition = 'not_applicable',
    this.price,
    this.currency = 'AFN',
    this.status = 'draft',
    this.moderationNote,
    this.imageUrl,
    this.imagePath,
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
      provinceId: _string(json['province_id']),
      cityId: json['city_id'] is int
          ? json['city_id'] as int
          : int.tryParse(json['city_id']?.toString() ?? ''),
      provinceNameDari: _string(json['province_name_fa']),
      provinceNamePashto: _string(json['province_name_ps']),
      provinceNameEnglish: _string(json['province_name_en']),
      cityNameDari: _string(json['city_name_fa']),
      cityNamePashto: _string(json['city_name_ps']),
      cityNameEnglish: _string(json['city_name_en']),
      condition: json['condition']?.toString() ?? 'not_applicable',
      price: _number(json['price']),
      currency: json['currency']?.toString() ?? 'AFN',
      status: json['status']?.toString() ?? 'draft',
      moderationNote: _string(json['moderation_note']),
      imageUrl: _httpsUrl(json['image_url'] ?? json['image'] ?? json['url']),
      imagePath: _string(json['image_path'] ?? json['storage_path']),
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
        'province_id': provinceId,
        'city_id': cityId,
        'province_name_fa': provinceNameDari,
        'province_name_ps': provinceNamePashto,
        'province_name_en': provinceNameEnglish,
        'city_name_fa': cityNameDari,
        'city_name_ps': cityNamePashto,
        'city_name_en': cityNameEnglish,
        'condition': condition,
        'price': price,
        'currency': currency,
        'status': status,
        'moderation_note': moderationNote,
        if (imageUrl != null) 'image_url': imageUrl,
        if (imagePath != null) 'image_path': imagePath,
        'is_featured': isFeatured,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'published_at': publishedAt?.toIso8601String(),
      };

  String get displayTitle => title.trim().isEmpty ? 'Untitled advertisement' : title;

  String? provinceNameFor(String languageCode) => _localizedName(
        languageCode,
        provinceNameDari,
        provinceNamePashto,
        provinceNameEnglish,
      );

  String? cityNameFor(String languageCode) => _localizedName(
        languageCode,
        cityNameDari,
        cityNamePashto,
        cityNameEnglish,
      );

  static String? _localizedName(
    String languageCode,
    String? dari,
    String? pashto,
    String? english,
  ) {
    final value = languageCode == 'fa'
        ? dari
        : languageCode == 'ps'
            ? pashto
            : english;
    return value == null || value.trim().isEmpty ? null : value;
  }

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
