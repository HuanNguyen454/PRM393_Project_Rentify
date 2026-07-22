import '../../../core/network/api_client.dart';
import '../models/auth_response.dart';
import '../models/auth_requests.dart';
import '../models/login_request.dart';

class AuthRepository {
  const AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/auth/login',
      data: request.toJson(),
    );

    return AuthResponse.fromJson(response);
  }

  Future<AuthResponse> googleLogin(GoogleLoginRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/auth/google',
      data: request.toJson(),
    );

    return AuthResponse.fromJson(response);
  }

  Future<void> requestRegistrationOtp(RegisterRequest request) async {
    await _apiClient.post<Map<String, dynamic>>(
      'api/auth/register/request-otp',
      data: request.toJson(),
    );
  }

  Future<AuthResponse> verifyRegistrationOtp(
    VerifyRegistrationOtpRequest request,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/auth/register/verify-otp',
      data: request.toJson(),
    );

    return AuthResponse.fromJson(response);
  }

  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    await _apiClient.post<Map<String, dynamic>>(
      'api/auth/forgot-password',
      data: request.toJson(),
    );
  }

  Future<void> resetPassword(ResetPasswordRequest request) async {
    await _apiClient.post<Map<String, dynamic>>(
      'api/auth/reset-password',
      data: request.toJson(),
    );
  }
}
