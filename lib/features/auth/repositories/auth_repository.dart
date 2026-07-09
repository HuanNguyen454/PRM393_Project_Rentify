import '../../../core/network/api_client.dart';
import '../models/auth_response.dart';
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
}