import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import '../errors/failure.dart';

/// Stores session tokens in the platform keystore (iOS Keychain / Android Keystore).
/// Tokens are never written to SharedPreferences, logs or analytics.
class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _guard(() => _storage.read(key: SecureKeys.accessToken));

  Future<String?> readRefreshToken() => _guard(() => _storage.read(key: SecureKeys.refreshToken));

  Future<void> saveTokens({required String accessToken, required String refreshToken}) =>
      _guard(() async {
        await _storage.write(key: SecureKeys.accessToken, value: accessToken);
        await _storage.write(key: SecureKeys.refreshToken, value: refreshToken);
      });

  Future<void> clear() => _guard(() async {
        await _storage.delete(key: SecureKeys.accessToken);
        await _storage.delete(key: SecureKeys.refreshToken);
      });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw StorageFailure('Secure storage error: $error');
    }
  }
}

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  ),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(ref.watch(secureStorageProvider)),
);
