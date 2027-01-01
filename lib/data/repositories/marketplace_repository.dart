import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/core/validation/user_input_validator.dart';
import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:classified_marketplace_demo/services/public_category_cache.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase/PostgreSQL access for marketplace data.
///
/// Public catalog responses are safe to display, but this repository deliberately
/// does not cache profiles, favorites, conversations, messages, reports, or
/// notifications. Those remain server-enforced and user-specific.
class MarketplaceRepository {
  MarketplaceRepository({
    SupabaseClient? client,
    PublicCategoryCache? categoryCache,
    NetworkService? networkService,
    PublicMarketplaceCache? publicCache,
  })  : _providedClient = client,
        _categoryCache = categoryCache ?? PublicCategoryCache(),
        _networkService = networkService,
        publicCache = publicCache ?? PublicMarketplaceCache();

  final SupabaseClient? _providedClient;
  final PublicCategoryCache _categoryCache;
  final NetworkService? _networkService;
  final PublicMarketplaceCache publicCache;

  PublicCategoryCache get categoryCache => _categoryCache;

  NetworkService? get networkService => _networkService;

  SupabaseClient get _client => _providedClient ?? SupabaseService.requireClient;

  Future<T> _request<T>(Future<T> Function() action) {
    final network = _networkService;
    return network == null ? action() : network.run(action);
  }

  User get _currentUser {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Authentication required.');
    return user;
  }

  /// Calls the security-invoker PostgreSQL function. RLS remains authoritative
  /// for public, owner, and draft visibility.
  Future<Map<String, dynamic>> searchAdvertisements({
    String? query,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    String? provinceId,
    int? cityId,
    String? condition,
    DateTime? postedAfter,
    String? status = 'approved',
    String? ownerId,
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
  }) async {
    final safePage = page < 1 ? 1 : page;
    final safePageSize = pageSize < 1 ? 20 : (pageSize > 50 ? 50 : pageSize);
    final trimmedQuery = query?.trim();
    final params = <String, dynamic>{
      'p_page': safePage,
      'p_page_size': safePageSize,
      'p_sort': sort,
      if (trimmedQuery != null && trimmedQuery.isNotEmpty)
        'p_query': trimmedQuery,
      if (categoryId != null && categoryId.isNotEmpty)
        'p_category_id': categoryId,
      if (minPrice != null) 'p_min_price': minPrice,
      if (maxPrice != null) 'p_max_price': maxPrice,
      if (provinceId != null && provinceId.isNotEmpty)
        'p_province_id': provinceId,
      if (cityId != null) 'p_city_id': cityId,
      if (condition != null && condition.isNotEmpty)
        'p_condition': condition,
      if (postedAfter != null)
        'p_posted_after': postedAfter.toUtc().toIso8601String(),
      if (status != null) 'p_status': status,
      if (ownerId != null && ownerId.isNotEmpty) 'p_owner_id': ownerId,
    };
    final result = await _request(
      () => _client.rpc('search_advertisements_v2', params: params),
    );
    if (result is Map<String, dynamic>) return result;
    if (result is Map) return Map<String, dynamic>.from(result);
    throw StateError('Unexpected search response from Supabase.');
  }

  /// Creates a pending advertisement. PostgreSQL remains authoritative for
  /// ownership, category, location, validation, and moderation state.
  Future<String> createAdvertisement({
    required String categoryId,
    required String title,
    required String provinceId,
    required String condition,
    String? description,
    String? cityId,
    num? price,
  }) async {
    final user = _currentUser;
    UserInputValidator.requireUuid(categoryId, 'category');
    final cleanTitle = UserInputValidator.requiredText(
      title,
      field: 'Title',
      maxLength: 120,
    );
    if (cleanTitle.length < 3) {
      throw const AppError('Title must contain at least 3 characters.',
          code: 'invalid_input');
    }
    final cleanProvince = UserInputValidator.requiredText(
      provinceId,
      field: 'Province',
      maxLength: 80,
    );
    final cleanDescription = UserInputValidator.optionalText(
      description,
      field: 'Description',
      maxLength: 10000,
    );
    if (price != null && price < 0) {
      throw const AppError('Price cannot be negative.', code: 'invalid_input');
    }
    const allowedConditions = <String>{
      'new',
      'used',
      'refurbished',
      'not_applicable',
    };
    if (!allowedConditions.contains(condition)) {
      throw const AppError('Choose a valid condition.', code: 'invalid_input');
    }
    final parsedCityId = cityId == null || cityId.isEmpty
        ? null
        : int.tryParse(cityId);
    if (cityId != null && cityId.isNotEmpty && parsedCityId == null) {
      throw const AppError('Choose a valid city.', code: 'invalid_input');
    }
    final rows = await _request(
      () => _client
          .from('advertisements')
          .insert(<String, dynamic>{
            'owner_id': user.id,
            'category_id': categoryId,
            'title': cleanTitle,
            'description': cleanDescription,
            'price': price,
            'currency': 'AFN',
            'condition': condition,
            'province_id': cleanProvince,
            'city_id': parsedCityId,
            'status': 'pending',
          })
          .select('id'),
    );
    if (rows.isEmpty || rows.first['id'] == null) {
      throw const AppError('The advertisement could not be created.');
    }
    await publicCache.clear();
    return rows.first['id'].toString();
  }

  Future<List<Map<String, dynamic>>> fetchCategories({
    bool forceRefresh = false,
  }) =>
      _categoryCache.getCategories(_fetchCategories, forceRefresh: forceRefresh);

  Future<List<Map<String, dynamic>>> _fetchCategories() async {
    final rows = await _request(
      () => _client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('sort_order')
          .order('name_english'),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  /// Owner queries use the owner/status indexes directly and include drafts.
  Future<List<Map<String, dynamic>>> fetchOwnAdvertisements({
    int page = 1,
    int pageSize = 20,
  }) async {
    final user = _currentUser;
    final safePage = page < 1 ? 1 : page;
    final safePageSize = pageSize < 1 ? 20 : (pageSize > 50 ? 50 : pageSize);
    final start = (safePage - 1) * safePageSize;
    final rows = await _request(
      () => _client
          .from('advertisements')
          .select()
          .eq('owner_id', user.id)
          .order('created_at', ascending: false)
          .range(start, start + safePageSize - 1),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  /// Deletes only the authenticated owner's row. RLS remains the final guard
  /// against deleting another user's advertisement.
  Future<void> deleteAdvertisement(String advertisementId) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final user = _currentUser;
    final deleted = await _request(
      () => _client
          .from('advertisements')
          .delete()
          .eq('id', advertisementId)
          .eq('owner_id', user.id)
          .select('id'),
    );
    // PostgREST returns success for a zero-row DELETE. Do not let an
    // unauthorized/stale id look like a successful deletion in the UI.
    if (deleted.isEmpty) {
      throw const AppError(
        'Advertisement not found or access denied.',
        code: 'not_found',
      );
    }
    await publicCache.clear();
  }

  Future<List<Map<String, dynamic>>> fetchFavorites() async {
    final user = _currentUser;
    final rows = await _request(
      () => _client
          .from('favorites')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<List<Advertisement>> fetchFavoriteAdvertisements() async {
    final user = _currentUser;
    final rows = await _request(
      () => _client
          .from('favorites')
          .select('advertisements(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false),
    );
    final advertisements = <Advertisement>[];
    for (final row in rows) {
      final advertisement = row['advertisements'];
      if (advertisement is Map) {
        advertisements.add(
          Advertisement.fromJson(Map<String, dynamic>.from(advertisement)),
        );
      }
    }
    return advertisements;
  }

  Future<bool> isFavorite(String advertisementId) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final user = _currentUser;
    final row = await _request(
      () => _client
          .from('favorites')
          .select('id')
          .eq('user_id', user.id)
          .eq('advertisement_id', advertisementId)
          .maybeSingle(),
    );
    return row != null;
  }

  Future<bool> toggleFavorite(String advertisementId) async {
    if (await isFavorite(advertisementId)) {
      await removeFavorite(advertisementId);
      return false;
    }
    await addFavorite(advertisementId);
    return true;
  }

  Future<void> addFavorite(String advertisementId) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final user = _currentUser;
    await _request(
      () => _client.from('favorites').insert(<String, dynamic>{
            'user_id': user.id,
            'advertisement_id': advertisementId,
          }),
    );
  }

  Future<void> removeFavorite(String advertisementId) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final user = _currentUser;
    await _request(
      () => _client
          .from('favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('advertisement_id', advertisementId),
    );
  }

  Future<String> createConversation(String advertisementId) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final id = await _request(
      () => _client.rpc(
        'create_conversation',
        params: <String, dynamic>{'p_advertisement_id': advertisementId},
      ),
    );
    return id.toString();
  }

  Future<List<Map<String, dynamic>>> fetchConversations() async {
    final user = _currentUser;
    final rows = await _request(
      () => _client
          .from('conversations')
          .select('*, advertisements(title)')
          .or('buyer_id.eq.${user.id},seller_id.eq.${user.id}')
          .order('updated_at', ascending: false),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<String> sendMessage(String conversationId, String body) async {
    UserInputValidator.requireUuid(conversationId, 'conversation');
    final cleanBody = UserInputValidator.requiredText(
      body,
      field: 'Message',
      maxLength: 5000,
    );
    final id = await _request(
      () => _client.rpc(
        'send_message',
        params: <String, dynamic>{
          'p_conversation_id': conversationId,
          'p_body': cleanBody,
        },
      ),
    );
    return id.toString();
  }

  Future<List<Map<String, dynamic>>> fetchMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    UserInputValidator.requireUuid(conversationId, 'conversation');
    final safePage = page < 1 ? 1 : page;
    final safePageSize = pageSize < 1 ? 50 : (pageSize > 100 ? 100 : pageSize);
    final start = (safePage - 1) * safePageSize;
    final rows = await _request(
      () => _client
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at')
          .range(start, start + safePageSize - 1),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<int> markConversationRead(String conversationId) async {
    UserInputValidator.requireUuid(conversationId, 'conversation');
    final count = await _request(
      () => _client.rpc(
        'mark_conversation_read',
        params: <String, dynamic>{'p_conversation_id': conversationId},
      ),
    );
    return count is int ? count : (count as num).toInt();
  }

  Future<List<Map<String, dynamic>>> fetchNotifications({
    bool unreadOnly = false,
    int limit = 50,
  }) async {
    final user = _currentUser;
    final safeLimit = limit < 1 ? 50 : (limit > 100 ? 100 : limit);
    final filter = _client
        .from('notifications')
        .select()
        .eq('user_id', user.id);
    final query = unreadOnly ? filter.isFilter('read_at', null) : filter;
    final rows = await _request(
      () => query.order('created_at', ascending: false).limit(safeLimit),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<void> markNotificationRead(String notificationId) async {
    UserInputValidator.requireUuid(notificationId, 'notification');
    final user = _currentUser;
    final updated = await _request(
      () => _client
          .from('notifications')
          .update(<String, dynamic>{
            'read_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', notificationId)
          .eq('user_id', user.id)
          .select('id'),
    );
    if (updated.isEmpty) {
      throw const AppError(
        'Notification not found or access denied.',
        code: 'not_found',
      );
    }
  }

  /// Reporters cannot read the report after insertion; RLS enforces this even
  /// if a client attempts a subsequent select.
  Future<void> submitReport({
    required String advertisementId,
    required String reason,
    String? details,
  }) async {
    UserInputValidator.requireUuid(advertisementId, 'advertisement');
    final cleanReason = UserInputValidator.requireReportReason(reason);
    final cleanDetails = UserInputValidator.optionalText(
      details,
      field: 'Report details',
      maxLength: 2000,
    );
    final user = _currentUser;
    // INSERT either creates the row or raises an error; unlike UPDATE/DELETE,
    // it has no zero-row success case. Do not SELECT it because reporters have
    // deliberately no SELECT policy on reports.
    await _request(
      () => _client.from('reports').insert(<String, dynamic>{
            'reporter_id': user.id,
            'advertisement_id': advertisementId,
            'reason': cleanReason,
            if (cleanDetails != null) 'details': cleanDetails,
          }),
    );
  }
}
