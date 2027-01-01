class Category {
  final String id;
  final String? parentId;
  final String slug;
  final String name;
  final String? nameDari;
  final String? namePashto;
  final String? nameEnglish;
  final String? description;
  final String? icon;
  final bool isActive;
  final int sortOrder;

  const Category({
    required this.id,
    this.parentId,
    required this.slug,
    required this.name,
    this.nameDari,
    this.namePashto,
    this.nameEnglish,
    this.description,
    this.icon,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      parentId: json['parent_id']?.toString(),
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameDari: json['name_dari']?.toString(),
      namePashto: json['name_pashto']?.toString(),
      nameEnglish: json['name_english']?.toString(),
      description: json['description']?.toString(),
      icon: json['icon']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: json['sort_order'] is int
          ? json['sort_order'] as int
          : (int.tryParse(json['sort_order']?.toString() ?? '') ?? 0),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'parent_id': parentId,
        'slug': slug,
        'name': name,
        'name_dari': nameDari,
        'name_pashto': namePashto,
        'name_english': nameEnglish,
        'description': description,
        'icon': icon,
        'is_active': isActive,
        'sort_order': sortOrder,
      };

  String nameFor(String languageCode) {
    final localized = languageCode == 'fa'
        ? nameDari
        : languageCode == 'ps'
            ? namePashto
            : nameEnglish;
    return localized == null || localized.trim().isEmpty ? name : localized;
  }
}
