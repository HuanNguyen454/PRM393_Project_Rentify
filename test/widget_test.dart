import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prm393_project_rentify/features/auth/models/auth_session.dart';
import 'package:prm393_project_rentify/features/auth/repositories/auth_repository.dart';
import 'package:prm393_project_rentify/features/auth/views/login_screen.dart';

void main() {
  testWidgets('Login screen validates required fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Vui long nhap email'), findsOneWidget);
    expect(find.text('Vui long nhap mat khau'), findsOneWidget);
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    return AuthSession(
      accessToken: 'token',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(hours: 1)),
      userId: 1,
      landlordId: 1,
      fullName: 'Tester',
      email: email,
    );
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> requestRegistrationOtp({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool rememberMe = true,
  }) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {}

  @override
  Future<AuthSession> verifyRegistrationOtp({
    required String email,
    required String otp,
  }) async {
    return login(email: email, password: 'password');
  }
}
