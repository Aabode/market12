import 'dart:async';

import 'package:classified_marketplace_demo/services/secure_supabase_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Initializes the Supabase-only backend with non-secret configuration.
///
/// SUPABASE_URL and SUPABASE_ANON_KEY are Dart defines. The anon/publishable
/// key is safe for a client; the service_role secret must never be added here.
/// Sessions and PKCE values use the platform secure store rather than
/// SharedPreferences.
class SupabaseService {
  const SupabaseService._();

  static bool _initialized = false;
  static String? _initializationError;
  static SecureSupabaseStorage? _secureStorage;

  static bool get isInitialized => _initialized;

  /// Removes the SDK session and all PKCE values owned by this app. Other
  /// secure-storage entries remain untouched.
  static Future<void> clearLocalAuth() async {
    final storage = _secureStorage ?? SecureSupabaseStorage();
    _secureStorage = storage;
    await storage.removePersistedSession();
  }

  /// A safe, non-sensitive initialization error for an offline/error state.
  static String? get initializationError => _initializationError;

  static SupabaseClient? get client {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } on Object {
      _initialized = false;
      _initializationError =
          'Supabase is unavailable. Check the client configuration and network.';
      return null;
    }
  }

  static SupabaseClient get requireClient {
    final current = client;
    if (current == null) {
      throw StateError(
        'Supabase is not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return current;
  }

  static Future<void> initialize({
    Duration? timeout,
  }) async {
    if (_initialized) return;
    _initializationError = null;

    final url = String.fromEnvironment('SUPABASE_URL');
    final anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (url.isEmpty && anonKey.isEmpty) {
      // The existing offline province reference remains available.
      return;
    }
    if (url.isEmpty || anonKey.isEmpty) {
      _initializationError =
          'Supabase configuration is incomplete; check both client defines.';
      return;
    }

    try {
      final secureStorage = SecureSupabaseStorage();
      _secureStorage = secureStorage;
      await Supabase.initialize(
        url: url,
        publishableKey: anonKey,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          autoRefreshToken: true,
          persistSession: true,
          localStorage: secureStorage,
          pkceAsyncStorage: secureStorage,
          detectSessionInUri: true,
        ),
      ).timeout(
        timeout ?? const Duration(seconds: 12),
        onTimeout: () => throw TimeoutException('Supabase initialization timed out.'),
      );
      _initialized = true;
      _initializationError = null;
    } catch (_) {
      // Supabase marks its singleton initialized before auth session recovery
      // finishes. Dispose that partial initialization so a later retry does not
      // hit the SDK's "already initialized" early return.
      try {
        if (Supabase.instance.isInitialized) {
          await Supabase.instance.dispose();
        }
      } on AssertionError {
        // The SDK was not initialized; there is nothing to dispose.
      } catch (_) {
        // Preserve the safe public error rather than exposing SDK internals.
      }
      // Do not print credentials or raw auth responses. The app can retain its
      // offline UI while exposing a safe configuration/network error state.
      _initialized = false;
      _initializationError =
          'Supabase could not be initialized; check the client configuration and network.';
    }
  }
}
