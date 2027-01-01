import 'package:classified_marketplace_demo/models/location_models.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/data/reference/afghanistan_location_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads location reference data from Supabase and persists a user's selection.
/// City records are never created or inferred in the app.
class LocationRepository {
  LocationRepository({SupabaseClient? client, NetworkService? networkService})
      : _providedClient = client,
        _networkService = networkService;

  final SupabaseClient? _providedClient;
  final NetworkService? _networkService;

  SupabaseClient? get _client => _providedClient ?? SupabaseService.client;

  Future<T> _request<T>(Future<T> Function() action) {
    final network = _networkService;
    return network == null ? action() : network.run(action);
  }

  Future<List<Province>> fetchProvinces() async {
    final client = _client;
    // The offline list is a reference fallback, not a city data source.
    if (client == null) return AfghanistanLocationData.provinces;

    try {
      final rows = await _request(
        () => client
            .from('provinces')
            .select()
            .eq('is_active', true)
            .order('name_en'),
      );
      if (rows.isEmpty) return AfghanistanLocationData.provinces;

      return rows
          .map((row) => Province.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } on Object {
      // Keep the province selector usable if the migration is not applied yet.
      return AfghanistanLocationData.provinces;
    }
  }

  Future<List<City>> fetchCities(String provinceId) async {
    final client = _client;
    // There is deliberately no local city fallback. A city is shown only when
    // an administrator has supplied and verified it in PostgreSQL.
    if (client == null) return <City>[];

    try {
      final rows = await _request(
        () => client
            .from('cities')
            .select()
            .eq('province_id', provinceId)
            .eq('is_active', true)
            .eq('is_verified', true)
            .order('name_en'),
      );
      return rows
          .map((row) => City.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } on Object {
      return <City>[];
    }
  }

  Future<void> saveLocation(LocationSelection selection) async {
    final client = _client;
    if (client == null) return;

    final user = client.auth.currentUser;
    if (user == null) return;

    await _request(
      () => client.from('user_locations').upsert(<String, dynamic>{
            'user_id': user.id,
            'province_id': selection.province.id,
            'city_id': selection.city?.id,
            'updated_at': DateTime.now().toIso8601String(),
          }),
    );
  }
}
