import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_session.dart';
import '../repositories/auth_repository.dart';

final authViewModelProvider =
    NotifierProvider<AuthViewModel, AsyncValue<AuthSession?>>(
      AuthViewModel.new,
    );

class AuthViewModel extends Notifier<AsyncValue<AuthSession?>> {
  late final AuthRepository _repository;

  @override
  AsyncValue<AuthSession?> build() {
    _repository = ref.watch(authRepositoryProvider);
    return const AsyncData(null);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.login(email: email, password: password),
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncData(null);
  }
}
