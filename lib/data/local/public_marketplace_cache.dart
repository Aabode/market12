import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A public-catalog cache record. Private/user-specific data must never be
/// passed to this cache.
class PublicCacheRecord {
  final Object value;
  final DateTime cachedAt;

  const PublicCacheRecord(this.value, this.cachedAt);
}

/// Best-effort persistent cache for public categories and approved public
/// advertisement searches. Storage failures never prevent the network result
/// from being returned; an in-memory copy remains available for this session.
class PublicMarketplaceCache {
  PublicMarketplaceCache({
    SharedPreferences? preferences,
    this.ttl = const Duration(minutes: 5),
  }) : _providedPreferences = preferences;

  static const String _prefix = 'public_marketplace:';
  static const String _searchPrefix = '${_prefix}search:v1:';
  static const String _categoriesKey = '${_prefix}categories:v1';

  static bool _isSearchKey(String key) => key.startsWith(_searchPrefix);

  final SharedPreferences? _providedPreferences;
  final Duration ttl;
  SharedPreferences? _preferences;
  final Map<String, _CacheEntry> _memory = <String, _CacheEntry>{};

  Future<List<Map<String, dynamic>>?> readCategories({
    bool allowExpired = false,
  }) async {
    final record = await _read(_categoriesKey, allowExpired: allowExpired);
    final value = record?.value;
    if (value is! List) return null;
    try {
      return value
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList(growable: false);
    } on Object {
      return null;
    }
  }

  Future<PublicCacheRecord?> readSearch(
    String key, {
    bool allowExpired = false,
  }) async {
    // Do not let a caller turn this public cache into a general-purpose
    // SharedPreferences reader for credentials, profiles, or messages.
    if (!_isSearchKey(key)) return null;
    return _read(key, allowExpired: allowExpired);
  }

  Future<void> writeCategories(List<Map<String, dynamic>> rows) =>
      _write(_categoriesKey, rows);

  Future<void> writeSearch(String key, Map<String, dynamic> value) async {
    if (!_isSearchKey(key)) return;
    await _write(key, value);
  }

  /// Removes one public-search entry, including its in-memory copy. The key
  /// guard prevents this method from becoming a general preferences deleter.
  Future<void> removeSearch(String key) async {
    if (!_isSearchKey(key)) return;
    _memory.remove(key);
    try {
      final preferences = await _preferencesOrNull();
      if (preferences != null) await preferences.remove(key);
    } on Object {
      // Cache invalidation is best-effort when device storage is unavailable.
    }
  }

  Future<void> clear() async {
    _memory.clear();
    try {
      final preferences = await _preferencesOrNull();
      if (preferences == null) return;
      final keys = preferences
          .getKeys()
          .where((key) => key.startsWith(_prefix))
          .toList(growable: false);
      for (final key in keys) {
        await preferences.remove(key);
      }
    } on Object {
      // Clearing is best-effort when device storage is unavailable.
    }
  }

  /// The raw query is never written to preferences. A stable FNV-1a hash keeps
  /// keys bounded and avoids persisting user-entered search text.
  static String searchKey({
    String? query,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? provinceId,
    int? cityId,
    String? condition,
    DateTime? postedAfter,
    String? status,
    String? ownerId,
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
  }) {
    final canonical = <String?>[
      query?.trim().toLowerCase(),
      categoryId,
      minPrice?.toString(),
      maxPrice?.toString(),
      provinceId,
      cityId?.toString(),
      condition,
      postedAfter?.toUtc().toIso8601String(),
      status,
      ownerId,
      '$page',
      '$pageSize',
      sort,
    ].join('|');
    return '$_searchPrefix${_hash(canonical)}';
  }

  static String _hash(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash ^= unit;
      hash *= 0x01000193;
    }
    return (hash & 0x7fffffff).toRadixString(16).padLeft(8, '0');
  }

  Future<PublicCacheRecord?> _read(
    String key, {
    required bool allowExpired,
  }) async {
    final now = DateTime.now().toUtc();
    final memory = _memory[key];
    if (memory != null && (allowExpired || now.isBefore(memory.expiresAt))) {
      return PublicCacheRecord(memory.value, memory.cachedAt);
    }

    final preferences = await _preferencesOrNull();
    final raw = preferences?.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final cachedAt = DateTime.tryParse(decoded['cachedAt']?.toString() ?? '');
      final value = decoded['value'];
      if (cachedAt == null || value == null) return null;
      final expiresAt = cachedAt.toUtc().add(ttl);
      if (!allowExpired && !now.isBefore(expiresAt)) return null;
      final entry = _CacheEntry(
        value: value as Object,
        cachedAt: cachedAt.toUtc(),
        expiresAt: expiresAt,
      );
      _memory[key] = entry;
      return PublicCacheRecord(entry.value, entry.cachedAt);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, Object value) async {
    try {
      final cachedAt = DateTime.now().toUtc();
      final encodedValue = jsonEncode(value);
      final entry = _CacheEntry(
        value: jsonDecode(encodedValue) as Object,
        cachedAt: cachedAt,
        expiresAt: cachedAt.add(ttl),
      );
      _memory[key] = entry;
      final preferences = await _preferencesOrNull();
      if (preferences == null) return;
      await preferences.setString(
        key,
        jsonEncode(<String, dynamic>{
          'cachedAt': cachedAt.toIso8601String(),
          'value': value,
        }),
      );
    } on Object {
      // Cache is strictly best-effort; the caller still has fresh data.
    }
  }

  Future<SharedPreferences?> _preferencesOrNull() async {
    final provided = _providedPreferences ?? _preferences;
    if (provided != null) {
      _preferences = provided;
      return provided;
    }
    try {
      final preferences = await SharedPreferences.getInstance();
      _preferences = preferences;
      return preferences;
    } on Object {
      return null;
    }
  }
}

class _CacheEntry {
  const _CacheEntry({
    required this.value,
    required this.cachedAt,
    required this.expiresAt,
  });

  final Object value;
  final DateTime cachedAt;
  final DateTime expiresAt;
}
