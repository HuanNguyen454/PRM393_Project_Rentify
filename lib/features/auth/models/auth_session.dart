class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.userId,
    required this.landlordId,
    required this.fullName,
    required this.email,
  });

  final String accessToken;
  final DateTime expiresAtUtc;
  final int userId;
  final int landlordId;
  final String fullName;
  final String email;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      expiresAtUtc:
          DateTime.tryParse(json['expiresAtUtc']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      userId: int.tryParse(json['userId']?.toString() ?? '') ?? 0,
      landlordId: int.tryParse(json['landlordId']?.toString() ?? '') ?? 0,
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}
