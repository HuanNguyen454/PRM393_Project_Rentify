import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_session.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  );
});

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
    bool rememberMe = true,
  });

  Future<void> requestRegistrationOtp({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool rememberMe = true,
  });

  Future<AuthSession> verifyRegistrationOtp({
    required String email,
    required String otp,
  });

  Future<void> forgotPassword(String email);

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/auth/login',
      data: {'email': email, 'password': password, 'rememberMe': rememberMe},
    );
    final session = AuthSession.fromJson(response);
    await _save(session);
    return session;
  }

  @override
  Future<void> requestRegistrationOtp({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool rememberMe = true,
  }) {
    return _apiClient.post<Object>(
      'api/auth/register/request-otp',
      data: {
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'rememberMe': rememberMe,
      },
    );
  }

  @override
  Future<AuthSession> verifyRegistrationOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/auth/register/verify-otp',
      data: {'email': email, 'otp': otp},
    );
    final session = AuthSession.fromJson(response);
    await _save(session);
    return session;
  }

  @override
  Future<void> forgotPassword(String email) {
    return _apiClient.post<Object>(
      'api/auth/forgot-password',
      data: {'email': email},
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) {
    return _apiClient.post<Object>(
      'api/auth/reset-password',
      data: {'email': email, 'otp': otp, 'newPassword': newPassword},
    );
  }

  @override
  Future<void> logout() => _tokenStorage.clear();

  Future<void> _save(AuthSession session) {
    return _tokenStorage.saveSession(
      accessToken: session.accessToken,
      expiresAtUtc: session.expiresAtUtc.toIso8601String(),
      fullName: session.fullName,
      email: session.email,
    );
  }
}
