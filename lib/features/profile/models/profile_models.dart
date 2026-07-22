class UserProfileResponse {
  const UserProfileResponse({
    required this.userId,
    this.landlordId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.displayName,
    this.address,
    this.identityNo,
    this.permanentAddress,
    this.createdAt,
    this.lastActivityAt,
    this.updatedAt,
    required this.roles,
  });

  final int userId;
  final int? landlordId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? displayName;
  final String? address;
  final String? identityNo;
  final String? permanentAddress;
  final DateTime? createdAt;
  final DateTime? lastActivityAt;
  final DateTime? updatedAt;
  final List<String> roles;

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    return UserProfileResponse(
      userId: _toInt(json['userId']),
      landlordId: json['landlordId'] != null ? _toInt(json['landlordId']) : null,
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      displayName: json['displayName']?.toString(),
      address: json['address']?.toString(),
      identityNo: json['identityNo']?.toString(),
      permanentAddress: json['permanentAddress']?.toString(),
      createdAt: _toDateTime(json['createdAt']),
      lastActivityAt: _toDateTime(json['lastActivityAt']),
      updatedAt: _toDateTime(json['updatedAt']),
      roles: (json['roles'] as List? ?? []).map((e) => e.toString()).toList(),
    );
  }

  static int _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

class UpdateUserProfileRequest {
  const UpdateUserProfileRequest({
    required this.fullName,
    this.phoneNumber,
    this.displayName,
    this.address,
    this.identityNo,
    this.permanentAddress,
  });

  final String fullName;
  final String? phoneNumber;
  final String? displayName;
  final String? address;
  final String? identityNo;
  final String? permanentAddress;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'address': address,
      'identityNo': identityNo,
      'permanentAddress': permanentAddress,
    };
  }
}
