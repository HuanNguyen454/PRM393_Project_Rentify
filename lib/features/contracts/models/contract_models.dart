import '../../rooms/models/room_models.dart';

enum ContractStatusFilter { active, expired, cancelled, all, expiring }

class ContractStatusLabels {
  const ContractStatusLabels._();

  static String of(String? status) {
    return switch (normalize(status)) {
      'active' => 'Đang hiệu lực',
      'expired' => 'Hết hạn',
      'cancelled' || 'canceled' => 'Đã hủy',
      'pending' => 'Chờ xử lý',
      _ => status?.toString().isNotEmpty == true ? status! : 'Không rõ',
    };
  }

  static String normalize(Object? status) {
    if (status == null) return '';
    if (status is int) {
      return switch (status) {
        0 => 'active',
        1 => 'expired',
        2 => 'cancelled',
        3 => 'pending',
        _ => status.toString(),
      };
    }
    final value = status.toString().trim().toLowerCase();
    return switch (value) {
      '0' => 'active',
      '1' => 'expired',
      '2' => 'cancelled',
      '3' => 'pending',
      _ => value,
    };
  }

  static bool isActive(Object? status) => normalize(status) == 'active';

  static ColorTone tone(Object? status) {
    return switch (normalize(status)) {
      'active' => ColorTone.success,
      'expired' => ColorTone.neutral,
      'cancelled' || 'canceled' => ColorTone.danger,
      'pending' => ColorTone.warning,
      _ => ColorTone.neutral,
    };
  }
}

enum ColorTone { success, warning, danger, neutral }

extension ColorToneX on ColorTone {
  int get colorValue => switch (this) {
    ColorTone.success => 0xFF10B981,
    ColorTone.warning => 0xFFF59E0B,
    ColorTone.danger => 0xFFEF4444,
    ColorTone.neutral => 0xFF6B594E,
  };
}

class ContractListItem {
  const ContractListItem({
    required this.contractId,
    required this.roomName,
    required this.propertyName,
    required this.tenantName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.daysRemaining,
  });

  final int contractId;
  final String roomName;
  final String propertyName;
  final String tenantName;
  final String startDate;
  final String endDate;
  final String status;
  final int daysRemaining;

  bool get isActive => ContractStatusLabels.isActive(status);

  String get statusLabel => ContractStatusLabels.of(status);

  String get remainingLabel {
    if (!isActive) return '-';
    if (daysRemaining < 0) return 'Quá ${-daysRemaining} ngày';
    if (daysRemaining == 0) return 'Hết hạn hôm nay';
    return 'Còn $daysRemaining ngày';
  }

  factory ContractListItem.fromJson(Map<String, dynamic> json) {
    return ContractListItem(
      contractId: _asInt(json['contractId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString() ?? '',
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      status: ContractStatusLabels.normalize(json['status']),
      daysRemaining: _asInt(json['daysRemaining']),
    );
  }
}

class ContractOccupant {
  const ContractOccupant({
    required this.occupancyId,
    required this.tenantId,
    required this.tenantName,
    required this.tenantPhone,
    required this.moveInDate,
    required this.moveOutDate,
    required this.isPrimary,
    required this.status,
  });

  final int occupancyId;
  final int tenantId;
  final String tenantName;
  final String? tenantPhone;
  final String moveInDate;
  final String? moveOutDate;
  final bool isPrimary;
  final String status;

  factory ContractOccupant.fromJson(Map<String, dynamic> json) {
    return ContractOccupant(
      occupancyId: _asInt(json['occupancyId']),
      tenantId: _asInt(json['tenantId']),
      tenantName: json['tenantName']?.toString() ?? '',
      tenantPhone: json['tenantPhone']?.toString(),
      moveInDate: json['moveInDate']?.toString() ?? '',
      moveOutDate: json['moveOutDate']?.toString(),
      isPrimary: json['isPrimary'] == true,
      status: json['status']?.toString() ?? '',
    );
  }
}

class ContractDetail {
  const ContractDetail({
    required this.contractId,
    required this.roomId,
    required this.roomName,
    required this.propertyName,
    required this.propertyAddress,
    required this.tenantId,
    required this.tenantName,
    required this.tenantPhone,
    required this.tenantIdentityNo,
    required this.tenantDateOfBirth,
    required this.tenantAddress,
    required this.landlordName,
    required this.landlordPhone,
    required this.landlordIdentityNo,
    required this.landlordAddress,
    required this.rentPrice,
    required this.billingDay,
    required this.depositAmount,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.occupants,
    required this.feeSettings,
    required this.furnitures,
  });

  final int contractId;
  final int roomId;
  final String roomName;
  final String propertyName;
  final String propertyAddress;
  final int tenantId;
  final String tenantName;
  final String? tenantPhone;
  final String? tenantIdentityNo;
  final String? tenantDateOfBirth;
  final String? tenantAddress;
  final String landlordName;
  final String? landlordPhone;
  final String? landlordIdentityNo;
  final String? landlordAddress;
  final double rentPrice;
  final int billingDay;
  final double depositAmount;
  final String startDate;
  final String endDate;
  final String status;
  final List<ContractOccupant> occupants;
  final List<RoomFee> feeSettings;
  final List<RoomFurniture> furnitures;

  bool get isActive => ContractStatusLabels.isActive(status);

  String get statusLabel => ContractStatusLabels.of(status);

  List<int> get occupantTenantIds =>
      occupants.map((occupant) => occupant.tenantId).toList();

  factory ContractDetail.fromJson(Map<String, dynamic> json) {
    return ContractDetail(
      contractId: _asInt(json['contractId']),
      roomId: _asInt(json['roomId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      propertyAddress: json['propertyAddress']?.toString() ?? '',
      tenantId: _asInt(json['tenantId']),
      tenantName: json['tenantName']?.toString() ?? '',
      tenantPhone: json['tenantPhone']?.toString(),
      tenantIdentityNo: json['tenantIdentityNo']?.toString(),
      tenantDateOfBirth: json['tenantDateOfBirth']?.toString(),
      tenantAddress: json['tenantAddress']?.toString(),
      landlordName: json['landlordName']?.toString() ?? '',
      landlordPhone: json['landlordPhone']?.toString(),
      landlordIdentityNo: json['landlordIdentityNo']?.toString(),
      landlordAddress: json['landlordAddress']?.toString(),
      rentPrice: _asDouble(json['rentPrice']),
      billingDay: _asInt(json['billingDay']),
      depositAmount: _asDouble(json['depositAmount']),
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      status: ContractStatusLabels.normalize(json['status']),
      occupants: json['occupants'] is List
          ? (json['occupants'] as List)
                .whereType<Map>()
                .map((item) => ContractOccupant.fromJson(item.cast()))
                .toList()
          : const [],
      feeSettings: json['feeSettings'] is List
          ? (json['feeSettings'] as List)
                .whereType<Map>()
                .map((item) => RoomFee.fromJson(item.cast()))
                .toList()
          : const [],
      furnitures: json['furnitures'] is List
          ? (json['furnitures'] as List)
                .whereType<Map>()
                .map((item) => RoomFurniture.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class RenewContractRequest {
  const RenewContractRequest({
    required this.depositAmount,
    required this.startDate,
    required this.endDate,
    required this.occupantTenantIds,
  });

  final double depositAmount;
  final String startDate;
  final String endDate;
  final List<int> occupantTenantIds;

  Map<String, dynamic> toJson() {
    return {
      'depositAmount': depositAmount,
      'startDate': startDate,
      'endDate': endDate,
      'occupantTenantIds': occupantTenantIds,
    };
  }
}

class ContractMutationResult {
  const ContractMutationResult({required this.message, this.contractId});

  final String message;
  final int? contractId;

  factory ContractMutationResult.fromJson(Map<String, dynamic> json) {
    return ContractMutationResult(
      message: json['message']?.toString() ?? 'Thành công',
      contractId: _asNullableInt(json['contractId']),
    );
  }
}

String formatContractDate(String? raw) {
  if (raw == null || raw.isEmpty) return '-';
  final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
  final parts = datePart.split('-');
  if (parts.length != 3) return raw;
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

String formatMoney(num amount) => '${amount.toStringAsFixed(0)} VND';

DateTime? parseContractDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
  return DateTime.tryParse(datePart);
}

String toApiDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double _asDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
