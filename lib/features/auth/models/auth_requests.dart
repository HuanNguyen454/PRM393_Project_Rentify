class GoogleLoginRequest {
  const GoogleLoginRequest({required this.accessToken, this.rememberMe = true});

  final String accessToken;
  final bool rememberMe;

  Map<String, dynamic> toJson() {
    return {'accessToken': accessToken, 'rememberMe': rememberMe};
  }
}

class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.password,
    required this.phoneNumber,
  });

  final String fullName;
  final String email;
  final String password;
  final String phoneNumber;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
    };
  }
}

class VerifyRegistrationOtpRequest {
  const VerifyRegistrationOtpRequest({required this.email, required this.otp});

  final String email;
  final String otp;

  Map<String, dynamic> toJson() {
    return {'email': email, 'otp': otp};
  }
}

class ForgotPasswordRequest {
  const ForgotPasswordRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}

class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.email,
    required this.otp,
    required this.newPassword,
  });

  final String email;
  final String otp;
  final String newPassword;

  Map<String, dynamic> toJson() {
    return {'email': email, 'otp': otp, 'newPassword': newPassword};
  }
}
