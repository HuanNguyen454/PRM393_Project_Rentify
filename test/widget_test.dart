import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prm393_project_rentify/features/auth/models/auth_requests.dart';
import 'package:prm393_project_rentify/features/auth/models/auth_response.dart';
import 'package:prm393_project_rentify/features/auth/models/login_request.dart';
import 'package:prm393_project_rentify/features/auth/providers/auth_provider.dart';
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
  Future<void> forgotPassword(ForgotPasswordRequest request) async {}

  @override
  Future<AuthResponse> googleLogin(GoogleLoginRequest request) async {
    return _response(email: 'google@example.com');
  }

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    return _response(email: request.email);
  }

  AuthResponse _response({required String email}) {
    return AuthResponse(
      accessToken: 'token',
      expiresAtUtc: DateTime.now()
          .toUtc()
          .add(const Duration(hours: 1))
          .toIso8601String(),
      userId: 1,
      landlordId: 1,
      fullName: 'Tester',
      email: email,
      roles: const ['Landlord'],
    );
  }

  @override
  Future<void> requestRegistrationOtp(RegisterRequest request) async {}

  @override
  Future<void> resetPassword(ResetPasswordRequest request) async {}

  @override
  Future<AuthResponse> verifyRegistrationOtp(
    VerifyRegistrationOtpRequest request,
  ) async {
    return _response(email: request.email);
  }
}
