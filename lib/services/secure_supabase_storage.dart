import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase session and PKCE storage backed by the platform secure store.
///
/// The SDK owns the session JSON and PKCE verifier values. This class persists
/// only those SDK-owned values; passwords are never passed to or written by this
/// storage implementation. Removing the session also removes every PKCE value
/// owned by this adapter.
/// Android uses the plugin's Keystore-backed RSA-OAEP/AES-GCM defaults and iOS
/// uses Keychain. Android 7.0 (API 24) or newer is required by secure-storage
/// 11.x; the app manifest disables backup of these credentials.
class SecureSupabaseStorage extends LocalStorage implements GotrueAsyncStorage {
  SecureSupabaseStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            FlutterSecureStorage(aOptions: const AndroidOptions());

  static const String _sessionKey = 'afghan_bazar.supabase.session';
  static const String _pkcePrefix = 'afghan_bazar.supabase.pkce.';

  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {
    // Supabase calls this during initialization; ensure the platform channel is
    // ready even when the adapter is used outside main().
    WidgetsFlutterBinding.ensureInitialized();
  }

  @override
  Future<bool> hasAccessToken() async {
    final exists = await _storage.containsKey(key: _sessionKey);
    return exists ?? false;
  }

  @override
  Future<String?> accessToken() => _storage.read(key: _sessionKey);

  @override
  Future<void> removePersistedSession() async {
    try {
      await _storage.delete(key: _sessionKey);
    } finally {
      // GoTrue removes only its default PKCE verifier. Remove every verifier
      // owned by this adapter as well, without touching other app secrets.
      final values = await _storage.readAll();
      for (final key in values.keys.where(
        (key) => key.startsWith(_pkcePrefix),
      )) {
        await _storage.delete(key: key);
      }
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _sessionKey, value: persistSessionString);

  @override
  Future<String?> getItem({required String key}) =>
      _storage.read(key: '$_pkcePrefix$key');

  @override
  Future<void> setItem({required String key, required String value}) =>
      _storage.write(key: '$_pkcePrefix$key', value: value);

  @override
  Future<void> removeItem({required String key}) =>
      _storage.delete(key: '$_pkcePrefix$key');
}
