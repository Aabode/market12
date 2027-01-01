/// Short-lived, in-memory cache for active public category reference data.
/// It is intentionally category-specific; never use it for profiles, ads with
/// owner-only states, favorites, messages, reports, or notifications.
class PublicCategoryCache {
  PublicCategoryCache({this.ttl = const Duration(minutes: 5)});

  final Duration ttl;
  List<Map<String, dynamic>>? _value;
  DateTime? _expiresAt;

  Future<List<Map<String, dynamic>>> getCategories(
    Future<List<Map<String, dynamic>>> Function() loader, {
    bool forceRefresh = false,
  }) async {
    final expiresAt = _expiresAt;
    if (!forceRefresh &&
        _value != null &&
        expiresAt != null &&
        DateTime.now().isBefore(expiresAt)) {
      return _value!;
    }

    final fresh = await loader();
    _value = List<Map<String, dynamic>>.unmodifiable(
      fresh.map((row) => Map<String, dynamic>.unmodifiable(row)),
    );
    _expiresAt = DateTime.now().add(ttl);
    return _value!;
  }

  void clear() {
    _value = null;
    _expiresAt = null;
  }
}
