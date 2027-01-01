class Province {
  final String id;
  final String nameEn;
  final String? nameFa;
  final String? namePs;
  final bool isActive;

  const Province({
    required this.id,
    required this.nameEn,
    this.nameFa,
    this.namePs,
    this.isActive = true,
  });

  String nameFor(String languageCode) {
    if (languageCode == 'fa') return nameFa ?? nameEn;
    if (languageCode == 'ps') return namePs ?? nameEn;
    return nameEn;
  }

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['id'].toString(),
      nameEn: json['name_en']?.toString() ?? json['nameEn']?.toString() ?? '',
      nameFa: json['name_fa']?.toString() ?? json['nameFa']?.toString(),
      namePs: json['name_ps']?.toString() ?? json['namePs']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name_en': nameEn,
        'name_fa': nameFa,
        'name_ps': namePs,
        'is_active': isActive,
      };
}

class City {
  final int? id;
  final String provinceId;
  final String nameEn;
  final String? nameFa;
  final String? namePs;
  final String? source;
  final String? sourceId;
  final bool isVerified;
  final bool isActive;

  const City({
    this.id,
    required this.provinceId,
    required this.nameEn,
    this.nameFa,
    this.namePs,
    this.source,
    this.sourceId,
    this.isVerified = false,
    this.isActive = true,
  });

  String nameFor(String languageCode) {
    if (languageCode == 'fa') return nameFa ?? nameEn;
    if (languageCode == 'ps') return namePs ?? nameEn;
    return nameEn;
  }

  factory City.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    return City(
      id: rawId is int ? rawId : int.tryParse(rawId?.toString() ?? ''),
      provinceId: json['province_id']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? json['nameEn']?.toString() ?? '',
      nameFa: json['name_fa']?.toString() ?? json['nameFa']?.toString(),
      namePs: json['name_ps']?.toString() ?? json['namePs']?.toString(),
      source: json['source']?.toString(),
      sourceId: json['source_id']?.toString() ?? json['sourceId']?.toString(),
      isVerified: json['is_verified'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (id != null) 'id': id,
        'province_id': provinceId,
        'name_en': nameEn,
        'name_fa': nameFa,
        'name_ps': namePs,
        'source': source,
        'source_id': sourceId,
        'is_verified': isVerified,
        'is_active': isActive,
      };
}

class LocationSelection {
  final Province province;
  final City? city;

  const LocationSelection({required this.province, this.city});
}
