import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile_models.dart';
import '../repositories/profile_repository.dart';

final profileViewModelProvider =
    AsyncNotifierProvider<ProfileNotifier, UserProfileResponse?>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<UserProfileResponse?> {
  late final ProfileRepository _repository;

  @override
  Future<UserProfileResponse?> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    return _repository.getProfile();
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getProfile());
  }

  Future<bool> updateProfile(UpdateUserProfileRequest request) async {
    final previousState = state;
    state = const AsyncLoading();

    try {
      final updatedProfile = await _repository.updateProfile(request);
      state = AsyncData(updatedProfile);
      return true;
    } catch (error) {
      state = previousState;
      rethrow;
    }
  }
}
