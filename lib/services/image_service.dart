import 'dart:math';
import 'dart:typed_data';

import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageServiceException implements Exception {
  const ImageServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Validates, compresses, and manages objects in the two private buckets.
/// Authorization is still enforced by PostgreSQL and Storage policies.
class ImageService {
  ImageService({SupabaseClient? client, NetworkService? networkService})
      : _providedClient = client,
        _networkService = networkService;

  static const int maxSourceBytes = 12 * 1024 * 1024;
  static const int maxUploadBytes = 5 * 1024 * 1024;
  static const String advertisementBucket = 'advertisement-images';
  static const String profileBucket = 'profile-images';

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _advertisementPathPattern = RegExp(
    r'^advertisements/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
    r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/'
    r'[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$',
  );
  static final Random _random = Random.secure();

  final SupabaseClient? _providedClient;
  final NetworkService? _networkService;

  SupabaseClient get _client => _providedClient ?? SupabaseService.requireClient;

  Future<T> _request<T>(Future<T> Function() action) {
    final network = _networkService;
    return network == null ? action() : network.run(action);
  }

  User get _currentUser {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const ImageServiceException('Please sign in again.');
    }
    return user;
  }

  static bool isSafeAdvertisementPath(String path) =>
      _advertisementPathPattern.hasMatch(path);

  static bool isSafeProfilePath(String path, String userId) {
    if (!_uuidPattern.hasMatch(userId)) return false;
    final normalizedUserId = userId.toLowerCase();
    final pattern = '^profiles/${RegExp.escape(normalizedUserId)}/' +
        r'[A-Za-z0-9_-]+[.](jpg|jpeg|png|webp)$';
    return RegExp(pattern).hasMatch(path) &&
        path.startsWith('profiles/$normalizedUserId/');
  }

  /// Validates magic bytes before invoking the native compressor. This rejects
  /// renamed non-image files and unsupported formats such as GIF/SVG.
  static void validateSourceBytes(Uint8List source) {
    if (source.isEmpty) {
      throw const ImageServiceException('The selected image is empty.');
    }
    if (source.length > maxSourceBytes) {
      throw const ImageServiceException('The selected image is too large.');
    }
    if (!_hasSupportedSignature(source)) {
      throw const ImageServiceException(
        'Choose a JPEG, PNG, or WebP image.',
      );
    }
  }

  static bool _hasSupportedSignature(Uint8List source) {
    final isJpeg = source.length >= 3 &&
        source[0] == 0xff &&
        source[1] == 0xd8 &&
        source[2] == 0xff;
    const pngSignature = <int>[0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    var pngMatches = source.length >= pngSignature.length;
    for (var index = 0;
        pngMatches && index < pngSignature.length;
        index++) {
      pngMatches = source[index] == pngSignature[index];
    }
    final isWebp = source.length >= 12 &&
        source[0] == 0x52 &&
        source[1] == 0x49 &&
        source[2] == 0x46 &&
        source[3] == 0x46 &&
        source[8] == 0x57 &&
        source[9] == 0x45 &&
        source[10] == 0x42 &&
        source[11] == 0x50;
    return isJpeg || pngMatches || isWebp;
  }

  /// Normalizes an allowed source image to a bounded JPEG. The second pass
  /// reduces quality/dimensions if an unusually detailed image exceeds 5 MB.
  Future<Uint8List> compressImage(
    Uint8List source, {
    int maxDimension = 1600,
  }) async {
    validateSourceBytes(source);
    if (maxDimension < 256 || maxDimension > 4096) {
      throw const ImageServiceException('Invalid compression dimensions.');
    }

    final Uint8List? compressed = await FlutterImageCompress.compressWithList(
      source,
      minWidth: maxDimension,
      minHeight: maxDimension,
      quality: 82,
      format: CompressFormat.jpeg,
      autoCorrectionAngle: true,
    );
    if (compressed == null || compressed.isEmpty || !_isJpeg(compressed)) {
      throw const ImageServiceException('The image could not be compressed.');
    }
    if (compressed.length <= maxUploadBytes) return compressed;

    final Uint8List? smaller = await FlutterImageCompress.compressWithList(
      source,
      minWidth: 1000,
      minHeight: 1000,
      quality: 65,
      format: CompressFormat.jpeg,
      autoCorrectionAngle: true,
    );
    if (smaller == null || smaller.isEmpty || !_isJpeg(smaller)) {
      throw const ImageServiceException('The image could not be compressed.');
    }
    if (smaller.length > maxUploadBytes) {
      throw const ImageServiceException(
        'The compressed image is still too large.',
      );
    }
    return smaller;
  }

  static bool _isJpeg(Uint8List bytes) =>
      bytes.length >= 3 && bytes[0] == 0xff && bytes[1] == 0xd8 && bytes[2] == 0xff;

  Future<String> uploadProfileImage(Uint8List source) async {
    final user = _currentUser;
    final compressed = await compressImage(source, maxDimension: 1200);
    final previousProfile = await _request(
      () => _client
          .from('profiles')
          .select('avatar_path')
          .eq('id', user.id)
          .maybeSingle(),
    );
    final previousPath = previousProfile?['avatar_path']?.toString();
    final path = 'profiles/${user.id.toLowerCase()}/${_newToken()}.jpg';
    var uploaded = false;
    try {
      await _request(
        () => _client.storage.from(profileBucket).uploadBinary(
              path,
              compressed,
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
                cacheControl: 'private, no-store',
              ),
            ),
      );
      uploaded = true;
      final updated = await _request(
        () => _client
            .from('profiles')
            .update(<String, dynamic>{
              'avatar_path': path,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', user.id)
            .select('id'),
      );
      if (updated.isEmpty) {
        throw const ImageServiceException('Profile not found or access denied.');
      }
      if (previousPath != null &&
          previousPath != path &&
          isSafeProfilePath(previousPath, user.id)) {
        try {
          await _request(
            () => _client.storage
                .from(profileBucket)
                .remove(<String>[previousPath]),
          );
        } on Object {
          // The new profile is already valid. A leftover private object is
          // still covered by the owner-namespace account-deletion cleanup.
        }
      }
      return path;
    } catch (_) {
      if (uploaded) {
        try {
          await _request(
            () => _client.storage.from(profileBucket).remove(<String>[path]),
          );
        } catch (_) {
          // Preserve the original upload/profile error.
        }
      }
      rethrow;
    }
  }

  Future<void> deleteProfileImage(String path) async {
    final user = _currentUser;
    if (!isSafeProfilePath(path, user.id)) {
      throw const ImageServiceException('Invalid profile image path.');
    }
    // Clear the database reference first and require an affected row. This
    // avoids deleting a private object while leaving a dangling avatar_path.
    final updated = await _request(
      () => _client
          .from('profiles')
          .update(<String, dynamic>{
            'avatar_path': null,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', user.id)
          .eq('avatar_path', path)
          .select('id'),
    );
    if (updated.isEmpty) {
      throw const ImageServiceException('Profile image is not current.');
    }
    try {
      await _request(
        () => _client.storage.from(profileBucket).remove(<String>[path]),
      );
    } on Object {
      throw const ImageServiceException(
        'The profile was updated, but the private image could not be removed.',
      );
    }
  }

  Future<String> getProfileImageSignedUrl(
    String path, {
    int expiresIn = 3600,
  }) async {
    final user = _currentUser;
    if (!isSafeProfilePath(path, user.id)) {
      throw const ImageServiceException('Invalid profile image path.');
    }
    return _request(
      () => _client.storage.from(profileBucket).createSignedUrl(
            path,
            _safeExpiry(expiresIn),
          ),
    );
  }

  Future<List<Map<String, dynamic>>> fetchAdvertisementImages(
    String advertisementId,
  ) async {
    _validateUuid(advertisementId, 'advertisement');
    final rows = await _request(
      () => _client
          .from('advertisement_images')
          .select()
          .eq('advertisement_id', advertisementId)
          .order('position'),
    );
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<String> uploadAdvertisementImage(
    String advertisementId,
    Uint8List source, {
    int position = 0,
  }) async {
    final user = _currentUser;
    _validateUuid(advertisementId, 'advertisement');
    if (position < 0 || position >= 5) {
      throw const ImageServiceException('Invalid advertisement image order.');
    }
    final ownedAd = await _request(
      () => _client
          .from('advertisements')
          .select('id')
          .eq('id', advertisementId)
          .eq('owner_id', user.id)
          .maybeSingle(),
    );
    if (ownedAd == null) {
      throw const ImageServiceException(
        'Advertisement not found or access denied.',
      );
    }

    final compressed = await compressImage(source);
    final path =
        'advertisements/${user.id.toLowerCase()}/${advertisementId.toLowerCase()}/${_newToken()}.jpg';
    var uploaded = false;
    try {
      await _request(
        () => _client.storage.from(advertisementBucket).uploadBinary(
              path,
              compressed,
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
                cacheControl: 'private, no-store',
              ),
            ),
      );
      uploaded = true;
      final inserted = await _request(
        () => _client
            .from('advertisement_images')
            .insert(<String, dynamic>{
              'advertisement_id': advertisementId,
              'storage_path': path,
              'bucket': advertisementBucket,
              'content_type': 'image/jpeg',
              'byte_size': compressed.length,
              'position': position,
            })
            .select('id'),
      );
      if (inserted.isEmpty) {
        throw const ImageServiceException(
          'Image metadata could not be created.',
        );
      }
      return path;
    } catch (_) {
      if (uploaded) {
        try {
          await _request(() => _client.storage.from(advertisementBucket).remove(<String>[path]));
        } catch (_) {
          // Preserve the original upload/metadata error.
        }
      }
      rethrow;
    }
  }

  Future<void> deleteAdvertisementImage(String imageId) async {
    _validateUuid(imageId, 'image');
    final user = _currentUser;
    final row = await _request(
      () => _client
          .from('advertisement_images')
          .select('advertisement_id, storage_path')
          .eq('id', imageId)
          .maybeSingle(),
    );
    if (row == null) {
      throw const ImageServiceException('Image not found or access denied.');
    }
    final advertisementId = row['advertisement_id'].toString();
    final path = row['storage_path'].toString();
    if (!isSafeAdvertisementPath(path) ||
        !_pathBelongsToAdvertisement(path, user.id, advertisementId)) {
      throw const ImageServiceException('Invalid advertisement image path.');
    }
    final deleted = await _request(
      () => _client
          .from('advertisement_images')
          .delete()
          .eq('id', imageId)
          .eq('advertisement_id', advertisementId)
          .select('id'),
    );
    if (deleted.isEmpty) {
      throw const ImageServiceException('Image not found or access denied.');
    }
    try {
      await _request(
        () => _client.storage
            .from(advertisementBucket)
            .remove(<String>[path]),
      );
    } on Object {
      throw const ImageServiceException(
        'The image metadata was removed, but the private object could not be deleted.',
      );
    }
  }

  Future<String> getAdvertisementImageSignedUrl(
    String path, {
    int expiresIn = 3600,
  }) async {
    if (!isSafeAdvertisementPath(path)) {
      throw const ImageServiceException('Invalid advertisement image path.');
    }
    // Storage RLS permits this only for an approved ad or its owner.
    return _request(
      () => _client.storage.from(advertisementBucket).createSignedUrl(
            path,
            _safeExpiry(expiresIn),
          ),
    );
  }

  static bool _pathBelongsToAdvertisement(
    String path,
    String userId,
    String advertisementId,
  ) {
    final parts = path.split('/');
    return parts.length == 4 &&
        parts[1] == userId.toLowerCase() &&
        parts[2] == advertisementId.toLowerCase();
  }

  static void _validateUuid(String value, String label) {
    if (!_uuidPattern.hasMatch(value)) {
      throw ImageServiceException('Invalid $label identifier.');
    }
  }

  static int _safeExpiry(int expiresIn) {
    if (expiresIn < 60) return 60;
    if (expiresIn > 604800) return 604800;
    return expiresIn;
  }

  static String _newToken() {
    const alphabet = '0123456789abcdef';
    return List<String>.generate(
      24,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
  }
}
