import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/models/auth_session.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});

class TokenStorage {
  TokenStorage(this._storage);

  static const _accessTokenKey = 'rentify.accessToken';
  static const _expiresAtKey = 'rentify.expiresAtUtc';
  static const _userIdKey = 'rentify.userId';
  static const _landlordIdKey = 'rentify.landlordId';
  static const _userNameKey = 'rentify.fullName';
  static const _emailKey = 'rentify.email';
  static const _rolesKey = 'rentify.roles';

  final FlutterSecureStorage _storage;
  AuthSession? _memorySession;

  Future<String?> readAccessToken() {
    final memoryToken = _memorySession?.accessToken;
    if (memoryToken != null && memoryToken.isNotEmpty) {
      return Future.value(memoryToken);
    }
    return _storage.read(key: _accessTokenKey);
  }

  Future<AuthSession?> readSession() async {
    if (_memorySession != null) {
      return _memorySession;
    }

    final accessToken = await _storage.read(key: _accessTokenKey);

    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }

    final expiresAtUtc = await _storage.read(key: _expiresAtKey) ?? '';
    final userId = int.tryParse(await _storage.read(key: _userIdKey) ?? '') ?? 0;
    final landlordId =
        int.tryParse(await _storage.read(key: _landlordIdKey) ?? '') ?? 0;
    final fullName = await _storage.read(key: _userNameKey) ?? '';
    final email = await _storage.read(key: _emailKey) ?? '';
    final rolesText = await _storage.read(key: _rolesKey) ?? '';

    return AuthSession(
      accessToken: accessToken,
      expiresAtUtc: expiresAtUtc,
      userId: userId,
      landlordId: landlordId,
      fullName: fullName,
      email: email,
      roles: rolesText.isEmpty ? [] : rolesText.split(','),
    );
  }

  Future<void> saveSession(AuthSession session) async {
    _memorySession = session;

    await Future.wait([
      _storage.write(key: _accessTokenKey, value: session.accessToken),
      _storage.write(key: _expiresAtKey, value: session.expiresAtUtc),
      _storage.write(key: _userIdKey, value: session.userId.toString()),
      _storage.write(key: _landlordIdKey, value: session.landlordId.toString()),
      _storage.write(key: _userNameKey, value: session.fullName),
      _storage.write(key: _emailKey, value: session.email),
      _storage.write(key: _rolesKey, value: session.roles.join(',')),
    ]);
  }

  Future<void> saveMemorySession(AuthSession session) async {
    _memorySession = session;
  }

  Future<void> clear() async {
    _memorySession = null;

    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _expiresAtKey),
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _landlordIdKey),
      _storage.delete(key: _userNameKey),
      _storage.delete(key: _emailKey),
      _storage.delete(key: _rolesKey),
    ]);
  }
}
