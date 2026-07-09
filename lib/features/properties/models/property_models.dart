class PropertyManagementResponse {
  const PropertyManagementResponse({
    required this.summary,
    required this.properties,
  });

  final PropertySummary summary;
  final List<PropertyCard> properties;

  factory PropertyManagementResponse.fromJson(Map<String, dynamic> json) {
    final rawProperties = json['properties'];
    return PropertyManagementResponse(
      summary: PropertySummary.fromJson(_asMap(json['summary'])),
      properties: rawProperties is List
          ? rawProperties
                .whereType<Map>()
                .map((item) => PropertyCard.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class PropertySummary {
  const PropertySummary({
    required this.totalProperties,
    required this.totalRooms,
    required this.occupiedRooms,
    required this.occupancyRate,
  });

  final int totalProperties;
  final int totalRooms;
  final int occupiedRooms;
  final double occupancyRate;

  factory PropertySummary.fromJson(Map<String, dynamic> json) {
    return PropertySummary(
      totalProperties: _asInt(json['totalProperties']),
      totalRooms: _asInt(json['totalRooms']),
      occupiedRooms: _asInt(json['occupiedRooms']),
      occupancyRate: _asDouble(json['occupancyRate']),
    );
  }
}

class PropertyCard {
  const PropertyCard({
    required this.propertyId,
    required this.shortCode,
    required this.name,
    required this.address,
    required this.status,
    required this.totalRooms,
    required this.occupancyRate,
  });

  final int propertyId;
  final String shortCode;
  final String name;
  final String address;
  final String status;
  final int totalRooms;
  final double occupancyRate;

  factory PropertyCard.fromJson(Map<String, dynamic> json) {
    return PropertyCard(
      propertyId: _asInt(json['propertyId']),
      shortCode: json['shortCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      totalRooms: _asInt(json['totalRooms']),
      occupancyRate: _asDouble(json['occupancyRate']),
    );
  }
}

class PropertyRequest {
  const PropertyRequest({
    required this.name,
    required this.address,
    this.description,
  });

  final String name;
  final String address;
  final String? description;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      if (description != null) 'description': description,
      'feeSettings': <Map<String, dynamic>>[],
    };
  }
}

class PropertyFeeSetting {
  const PropertyFeeSetting({
    required this.feeSettingId,
    required this.propertyId,
    required this.feeTypeId,
    required this.feeTypeName,
    required this.calculationMethod,
    required this.unitPrice,
    required this.baseAmount,
    this.effectiveFrom,
    this.effectiveTo,
    this.message,
  });

  final int feeSettingId;
  final int propertyId;
  final int feeTypeId;
  final String feeTypeName;
  final String calculationMethod;
  final double unitPrice;
  final double baseAmount;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String? message;

  factory PropertyFeeSetting.fromJson(Map<String, dynamic> json) {
    return PropertyFeeSetting(
      feeSettingId: _asInt(json['feeSettingId']),
      propertyId: _asInt(json['propertyId']),
      feeTypeId: _asInt(json['feeTypeId']),
      feeTypeName: json['feeTypeName']?.toString() ?? '',
      calculationMethod: json['calculationMethod']?.toString() ?? 'per_room',
      unitPrice: _asDouble(json['unitPrice']),
      baseAmount: _asDouble(json['baseAmount']),
      effectiveFrom: json['effectiveFrom']?.toString(),
      effectiveTo: json['effectiveTo']?.toString(),
      message: json['message']?.toString(),
    );
  }
}

class PropertyFeeSettingRequest {
  const PropertyFeeSettingRequest({
    required this.feeTypeId,
    required this.calculationMethod,
    required this.unitPrice,
    required this.baseAmount,
    this.feeSettingId,
    this.newFeeTypeName,
  });

  final int? feeSettingId;
  final int feeTypeId;
  final String? newFeeTypeName;
  final String calculationMethod;
  final double unitPrice;
  final double baseAmount;

  Map<String, dynamic> toJson() {
    return {
      if (feeSettingId != null) 'feeSettingId': feeSettingId,
      'feeTypeId': feeTypeId,
      if (newFeeTypeName != null && newFeeTypeName!.trim().isNotEmpty)
        'newFeeTypeName': newFeeTypeName!.trim(),
      'calculationMethod': calculationMethod,
      'unitPrice': unitPrice,
      'baseAmount': baseAmount,
    };
  }
}

Map<String, dynamic> _asMap(Object? value) {
  return value is Map ? value.cast<String, dynamic>() : {};
}

int _asInt(Object? value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
