import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_response.dart';
import '../models/auth_requests.dart';
import '../models/auth_session.dart';
import '../models/login_request.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthSession?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthSession?> {
  late final AuthRepository _repository;
  late final TokenStorage _tokenStorage;

  @override
  Future<AuthSession?> build() async {
    _repository = ref.watch(authRepositoryProvider);
    _tokenStorage = ref.watch(tokenStorageProvider);

    return _tokenStorage.readSession();
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    state = const AsyncLoading();

    try {
      final response = await _repository.login(
        LoginRequest(email: email, password: password, rememberMe: rememberMe),
      );

      if (response.accessToken.isEmpty) {
        throw const AppException('API đăng nhập không trả về access token.');
      }

      final session = _toSession(response);

      if (rememberMe) {
        await _tokenStorage.saveSession(session);
      } else {
        await _tokenStorage.clear();
        await _tokenStorage.saveMemorySession(session);
      }

      state = AsyncData(session);

      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
    state = const AsyncData(null);
  }

  Future<bool> googleLogin(GoogleLoginRequest request) async {
    try {
      final response = await _repository.googleLogin(request);
      if (response.accessToken.isEmpty) {
        throw const AppException('API Google login không trả về access token.');
      }

      final session = _toSession(response);
      await _tokenStorage.saveSession(session);
      state = AsyncData(session);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<void> requestRegistrationOtp(RegisterRequest request) async {
    await _repository.requestRegistrationOtp(request);
  }

  Future<bool> verifyRegistrationOtp(
    VerifyRegistrationOtpRequest request,
  ) async {
    try {
      final response = await _repository.verifyRegistrationOtp(request);
      if (response.accessToken.isEmpty) {
        throw const AppException('API đăng ký không trả về access token.');
      }

      final session = _toSession(response);
      await _tokenStorage.saveSession(session);
      state = AsyncData(session);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    await _repository.forgotPassword(request);
  }

  Future<void> resetPassword(ResetPasswordRequest request) async {
    await _repository.resetPassword(request);
  }

  AuthSession _toSession(AuthResponse response) {
    return AuthSession(
      accessToken: response.accessToken,
      expiresAtUtc: response.expiresAtUtc,
      userId: response.userId,
      landlordId: response.landlordId,
      fullName: response.fullName,
      email: response.email,
      roles: response.roles,
    );
  }
}
