class TenantDetail {
  const TenantDetail({
    required this.tenantId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.identityNo,
    required this.dateOfBirth,
    required this.permanentAddress,
    required this.createdAt,
    required this.updatedAt,
    required this.roomContexts,
  });

  final int tenantId;
  final String fullName;
  final String? phone;
  final String? email;
  final String? identityNo;
  final DateTime? dateOfBirth;
  final String? permanentAddress;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<TenantRoomContext> roomContexts;

  factory TenantDetail.fromJson(Map<String, dynamic> json) {
    final rawContexts = json['roomContexts'];
    return TenantDetail(
      tenantId: _asInt(json['tenantId']),
      fullName: json['fullName']?.toString() ?? '',
      phone: _asNullableString(json['phone']),
      email: _asNullableString(json['email']),
      identityNo: _asNullableString(json['identityNo']),
      dateOfBirth: _asDate(json['dateOfBirth']),
      permanentAddress: _asNullableString(json['permanentAddress']),
      createdAt: _asDate(json['createdAt']),
      updatedAt: _asDate(json['updatedAt']),
      roomContexts: rawContexts is List
          ? rawContexts
                .whereType<Map>()
                .map((item) => TenantRoomContext.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class TenantRoomContext {
  const TenantRoomContext({
    required this.propertyId,
    required this.propertyName,
    required this.roomId,
    required this.roomName,
    required this.contractId,
    required this.contractStartDate,
    required this.contractEndDate,
    required this.isPrimary,
    required this.occupancyStatus,
  });

  final int propertyId;
  final String propertyName;
  final int roomId;
  final String roomName;
  final int? contractId;
  final DateTime? contractStartDate;
  final DateTime? contractEndDate;
  final bool isPrimary;
  final String occupancyStatus;

  factory TenantRoomContext.fromJson(Map<String, dynamic> json) {
    return TenantRoomContext(
      propertyId: _asInt(json['propertyId']),
      propertyName: json['propertyName']?.toString() ?? '',
      roomId: _asInt(json['roomId']),
      roomName: json['roomName']?.toString() ?? '',
      contractId: _asNullableInt(json['contractId']),
      contractStartDate: _asDate(json['contractStartDate']),
      contractEndDate: _asDate(json['contractEndDate']),
      isPrimary: json['isPrimary'] == true,
      occupancyStatus: json['occupancyStatus']?.toString() ?? '',
    );
  }
}

class UpdateTenantRequest {
  const UpdateTenantRequest({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.identityNo,
    required this.dateOfBirth,
    required this.permanentAddress,
  });

  final String fullName;
  final String phone;
  final String email;
  final String identityNo;
  final DateTime dateOfBirth;
  final String permanentAddress;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'identityNo': identityNo.trim(),
      'dateOfBirth': _dateOnly(dateOfBirth),
      'permanentAddress': permanentAddress.trim(),
    };
  }
}

int _asInt(Object? value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  return int.tryParse(value?.toString() ?? '');
}

String? _asNullableString(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

DateTime? _asDate(Object? value) {
  final text = value?.toString();
  if (text == null || text.isEmpty) return null;
  return DateTime.tryParse(text);
}

String _dateOnly(DateTime value) {
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
