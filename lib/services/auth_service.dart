import 'dart:async';

import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Safe authentication errors suitable for displaying in a screen.
class AuthServiceException implements Exception {
  const AuthServiceException(
    this.message, {
    this.code,
    this.requiresAuthentication = false,
  });

  final String message;
  final String? code;
  final bool requiresAuthentication;

  @override
  String toString() => message;
}

/// Email/password authentication and own-profile operations.
///
/// Supabase Auth owns passwords and refresh tokens. This service never writes a
/// password to preferences, secure storage, profiles, or logs.
class AuthService {
  static const String deleteConfirmationPhrase = 'DELETE MY ACCOUNT';
  static const int maxEmailLength = 254;
  static const int maxPasswordLength = 256;

  AuthService({SupabaseClient? client, NetworkService? networkService})
      : _providedClient = client,
        _networkService = networkService;

  final SupabaseClient? _providedClient;
  final NetworkService? _networkService;
  final StreamController<AuthServiceException> _errorController =
      StreamController<AuthServiceException>.broadcast();

  SupabaseClient get _client => _providedClient ?? SupabaseService.requireClient;

  Future<T> _request<T>(Future<T> Function() action) {
    final network = _networkService;
    return network == null ? action() : network.run(action);
  }

  Future<void> _clearLocalAuth() async {
    try {
      await SupabaseService.clearLocalAuth();
    } on Object {
      // The server-side session is already invalid after account deletion.
      // Keep the safe auth result if the platform secure store is unavailable.
    }
  }

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  Stream<AuthServiceException> get errors => _errorController.stream;
  User? get currentUser => _client.auth.currentUser;

  /// Listens for session refresh/sign-out events and consumes auth stream
  /// errors into a safe error object. The caller owns and disposes the
  /// returned subscription with the screen/controller lifecycle.
  StreamSubscription<AuthState> listenToAuthStateChanges(
    void Function(AuthState state) onEvent, {
    void Function(AuthServiceException error)? onError,
  }) {
    return _client.auth.onAuthStateChange.listen(
      onEvent,
      onError: (Object error, StackTrace stackTrace) {
        final translated = error is AuthException
            ? _translateAuthError(error)
            : const AuthServiceException(
                'The authentication session changed because of a connection error.',
              );
        _errorController.add(translated);
        onError?.call(translated);
      },
    );
  }

  String? get _redirectTo {
    final value = String.fromEnvironment('SUPABASE_REDIRECT_TO');
    return value.isEmpty ? null : value;
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async {
    _validateCredentials(email, password);
    final cleanFullName = fullName?.trim();
    final cleanPhone = phone?.trim();
    if (cleanFullName != null && cleanFullName.length > 120) {
      throw const AuthServiceException('Name must contain at most 120 characters.');
    }
    if (cleanPhone != null && cleanPhone.length > 40) {
      throw const AuthServiceException('Phone must contain at most 40 characters.');
    }
    try {
      return await _request(
        () => _client.auth.signUp(
          email: _normalizeEmail(email),
          password: password,
          emailRedirectTo: _redirectTo,
          data: <String, dynamic>{
            if (cleanFullName != null && cleanFullName.isNotEmpty)
              'full_name': cleanFullName,
            if (cleanPhone != null && cleanPhone.isNotEmpty)
              'phone': cleanPhone,
          },
        ),
      );
    } on AppError {
      rethrow;
    } on AuthServiceException {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on Exception {
      throw const AuthServiceException(
        'Network or server error. Please try again.',
      );
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    _validateCredentials(email, password);
    try {
      return await _request(
        () => _client.auth.signInWithPassword(
          email: _normalizeEmail(email),
          password: password,
        ),
      );
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on Exception {
      throw const AuthServiceException(
        'Network or server error. Please try again.',
      );
    }
  }

  Future<void> resetPassword(String email) async {
    _validateEmail(email);
    try {
      await _request(
        () => _client.auth.resetPasswordForEmail(
          _normalizeEmail(email),
          redirectTo: _redirectTo,
        ),
      );
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on Exception {
      throw const AuthServiceException(
        'The reset email could not be sent. Please try again.',
      );
    }
  }

  Future<void> updatePassword(String newPassword) async {
    _validatePassword(newPassword);
    try {
      await _request(
        () => _client.auth.updateUser(UserAttributes(password: newPassword)),
      );
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on Exception {
      throw const AuthServiceException(
        'The password could not be updated. Please try again.',
      );
    }
  }

  Future<Session?> getSession() async {
    try {
      return await _request(() => _client.auth.getSession());
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      final translated = _translateAuthError(error);
      _errorController.add(translated);
      throw translated;
    } on Exception {
      throw const AuthServiceException(
        'The session could not be restored. Check your connection.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _request(() => _client.auth.signOut());
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on Exception {
      throw const AuthServiceException(
        'Sign-out could not be completed. Please try again.',
      );
    } finally {
      // Local sign-out must also remove PKCE values, even when the network
      // sign-out request fails or the app is offline.
      await _clearLocalAuth();
    }
  }

  /// The database trigger normally creates this row. This idempotent fallback
  /// also repairs a missing row after an interrupted signup.
  Future<void> ensureProfile() async {
    final user = currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Please sign in again.',
        requiresAuthentication: true,
      );
    }
    try {
      final profile = await _request(
        () => _client
            .from('profiles')
            .select('id')
            .eq('id', user.id)
            .maybeSingle(),
      );
      if (profile == null) {
        final inserted = await _request(
          () => _client
              .from('profiles')
              .insert(<String, dynamic>{'id': user.id})
              .select('id'),
        );
        if (inserted.isEmpty) {
          throw const AuthServiceException(
            'The profile could not be prepared. Please try again.',
            code: 'profile_unavailable',
          );
        }
      }
    } on AppError {
      rethrow;
    } on AuthServiceException {
      rethrow;
    } on PostgrestException {
      throw const AuthServiceException(
        'The profile could not be prepared. Please try again.',
        code: 'profile_unavailable',
      );
    } on Exception {
      throw const AuthServiceException(
        'The profile could not be prepared. Please try again.',
      );
    }
  }

  Future<Map<String, dynamic>?> getOwnProfile() async {
    final user = currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Please sign in again.',
        requiresAuthentication: true,
      );
    }
    try {
      final row = await _request(
        () => _client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(),
      );
      return row == null ? null : Map<String, dynamic>.from(row);
    } on AppError {
      rethrow;
    } on PostgrestException {
      throw const AuthServiceException(
        'The profile could not be loaded. Please try again.',
        code: 'profile_unavailable',
      );
    } on Exception {
      throw const AuthServiceException(
        'The profile could not be loaded. Please try again.',
        code: 'profile_unavailable',
      );
    }
  }

  Future<void> updateOwnProfile({String? fullName, String? phone}) async {
    final user = currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Please sign in again.',
        requiresAuthentication: true,
      );
    }
    final trimmedName = fullName?.trim();
    final trimmedPhone = phone?.trim();
    if (trimmedName != null && trimmedName.length > 120) {
      throw const AuthServiceException(
        'Name must contain at most 120 characters.',
      );
    }
    if (trimmedPhone != null && trimmedPhone.length > 40) {
      throw const AuthServiceException(
        'Phone must contain at most 40 characters.',
      );
    }
    final values = <String, dynamic>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
      if (trimmedName != null) 'full_name': trimmedName,
      if (trimmedPhone != null) 'phone': trimmedPhone,
    };
    try {
      final updated = await _request(
        () => _client
            .from('profiles')
            .update(values)
            .eq('id', user.id)
            .select('id'),
      );
      if (updated.isEmpty) {
        throw const AuthServiceException(
          'The profile could not be updated. Please try again.',
          code: 'profile_unavailable',
        );
      }
    } on PostgrestException {
      throw const AuthServiceException(
        'The profile could not be updated. Please try again.',
        code: 'profile_unavailable',
      );
    } on AppError {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on AuthServiceException {
      rethrow;
    } on Exception {
      throw const AuthServiceException(
        'The profile could not be updated. Please try again.',
      );
    }
  }

  /// Deletes only the authenticated user's account after an explicit phrase.
  /// The database RPC performs the authoritative identity check and cleanup.
  Future<void> deleteOwnAccount({required String confirmation}) async {
    if (confirmation != deleteConfirmationPhrase) {
      throw const AuthServiceException(
        'Type DELETE MY ACCOUNT to confirm deletion.',
      );
    }
    try {
      await _request(
        () => _client.rpc(
          'delete_own_account',
          params: <String, dynamic>{
            'p_confirmation': deleteConfirmationPhrase,
          },
        ),
      );
    } on AppError {
      rethrow;
    } on AuthServiceException {
      rethrow;
    } on AuthException catch (error) {
      throw _translateAuthError(error);
    } on PostgrestException catch (error) {
      if (error.message.contains('Confirmation phrase does not match')) {
        throw const AuthServiceException(
          'Type DELETE MY ACCOUNT to confirm deletion.',
        );
      }
      if (error.code == '42501' || error.code == 'PGRST301') {
        throw const AuthServiceException(
          'Please sign in again.',
          code: 'authentication_required',
          requiresAuthentication: true,
        );
      }
      throw const AuthServiceException(
        'The account could not be deleted. Please try again.',
        code: 'account_deletion_failed',
      );
    } on Exception {
      throw const AuthServiceException(
        'The account could not be deleted. Please try again.',
        code: 'account_deletion_failed',
      );
    }

    // The RPC has succeeded. A local sign-out failure must not make the UI
    // report that the account still exists or expose an auth response.
    try {
      await _client.auth.signOut().timeout(const Duration(seconds: 5));
    } on Object {
      // The deleted Auth user's tokens are no longer valid server-side.
    }
    await _clearLocalAuth();
  }

  void dispose() {
    _errorController.close();
  }

  static void _validateEmail(String email) {
    final normalized = _normalizeEmail(email);
    if (normalized.length > maxEmailLength || !_isEmail(normalized)) {
      throw const AuthServiceException('Enter a valid email address.');
    }
  }

  static void _validateCredentials(String email, String password) {
    _validateEmail(email);
    _validatePassword(password);
  }

  static void _validatePassword(String password) {
    if (password.length < 8) {
      throw const AuthServiceException(
        'Password must contain at least 8 characters.',
      );
    }
    if (password.length > maxPasswordLength) {
      throw const AuthServiceException(
        'Password must contain at most 256 characters.',
      );
    }
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static bool _isEmail(String email) => RegExp(
        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
      ).hasMatch(email);

  static AuthServiceException _translateAuthError(AuthException error) {
    final code = error.code?.toLowerCase() ?? '';
    final status = error.statusCode;
    final message = error.message.toLowerCase();
    final sessionExpired = status == '401' ||
        status == '403' ||
        code.contains('refresh_token') ||
        code.contains('session') ||
        code.contains('jwt');
    if (sessionExpired) {
      return AuthServiceException(
        'Your session is invalid or has expired. Please sign in again.',
        code: 'session_expired',
        requiresAuthentication: true,
      );
    }
    if (message.contains('invalid login') ||
        message.contains('invalid credentials')) {
      return AuthServiceException(
        'The email or password is incorrect.',
        code: 'invalid_credentials',
      );
    }
    if (message.contains('already registered') ||
        message.contains('already been registered')) {
      return AuthServiceException(
        'An account with this email already exists.',
        code: 'email_exists',
      );
    }
    if (message.contains('password')) {
      return AuthServiceException(
        'The password does not meet the security requirements.',
        code: 'password_invalid',
      );
    }
    return AuthServiceException(
      'Authentication failed. Please try again.',
      code: 'authentication_failed',
    );
  }
}
