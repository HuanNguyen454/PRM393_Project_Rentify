class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.userId,
    required this.landlordId,
    required this.fullName,
    required this.email,
    required this.roles,
  });

  final String accessToken;
  final String expiresAtUtc;
  final int userId;
  final int landlordId;
  final String fullName;
  final String email;
  final List<String> roles;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken:
          _firstString(json, const [
            'accessToken',
            'token',
            'jwtToken',
            'jwt',
            'access_token',
          ]) ??
          '',
      expiresAtUtc:
          _firstString(json, const [
            'expiresAtUtc',
            'expiresAt',
            'expiration',
            'expires',
          ]) ??
          '',
      userId: _toInt(json['userId']),
      landlordId: _toInt(json['landlordId']),
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roles: (json['roles'] as List? ?? []).map((e) => e.toString()).toList(),
    );
  }
}

String? _firstString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key]?.toString();
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
