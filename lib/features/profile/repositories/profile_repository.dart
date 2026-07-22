import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/profile_models.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ApiProfileRepository(ref.watch(apiClientProvider));
});

abstract class ProfileRepository {
  Future<UserProfileResponse?> getProfile();
  Future<UserProfileResponse?> updateProfile(UpdateUserProfileRequest request);
}

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfileResponse?> getProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>('api/profile');
    return UserProfileResponse.fromJson(response);
  }

  @override
  Future<UserProfileResponse?> updateProfile(
    UpdateUserProfileRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/profile',
      data: request.toJson(),
    );
    return UserProfileResponse.fromJson(response);
  }
}
