import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return const PendingProfileRepository();
});

abstract class ProfileRepository {
  Future<Map<String, dynamic>?> getProfile();
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data);
}

class PendingProfileRepository implements ProfileRepository {
  const PendingProfileRepository();

  @override
  Future<Map<String, dynamic>?> getProfile() async {
    return null;
  }

  @override
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) {
    throw UnimplementedError('Profile API is not configured yet.');
  }
}
