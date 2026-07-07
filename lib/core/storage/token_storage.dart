import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});

class TokenStorage {
  const TokenStorage(this._storage);

  static const _accessTokenKey = 'rentify.accessToken';
  static const _expiresAtKey = 'rentify.expiresAtUtc';
  static const _userNameKey = 'rentify.fullName';
  static const _emailKey = 'rentify.email';

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<void> saveSession({
    required String accessToken,
    required String expiresAtUtc,
    required String fullName,
    required String email,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _expiresAtKey, value: expiresAtUtc),
      _storage.write(key: _userNameKey, value: fullName),
      _storage.write(key: _emailKey, value: email),
    ]);
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _expiresAtKey),
      _storage.delete(key: _userNameKey),
      _storage.delete(key: _emailKey),
    ]);
  }
}
