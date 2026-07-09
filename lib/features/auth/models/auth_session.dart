class AuthSession {
  const AuthSession({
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
}