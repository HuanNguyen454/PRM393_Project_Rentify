class RoomManagementResponse {
  const RoomManagementResponse({
    required this.property,
    required this.stats,
    required this.floors,
  });

  final RoomPropertyHeader property;
  final RoomStats stats;
  final List<RoomFloor> floors;

  List<RoomCard> get allRooms {
    return floors.expand((floor) => floor.rooms).toList();
  }

  factory RoomManagementResponse.fromJson(Map<String, dynamic> json) {
    final rawFloors = json['floors'];
    return RoomManagementResponse(
      property: RoomPropertyHeader.fromJson(_asMap(json['property'])),
      stats: RoomStats.fromJson(_asMap(json['stats'])),
      floors: rawFloors is List
          ? rawFloors
                .whereType<Map>()
                .map((item) => RoomFloor.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class RoomPropertyHeader {
  const RoomPropertyHeader({
    required this.propertyId,
    required this.name,
    required this.address,
    required this.description,
    required this.status,
    required this.numberOfFloors,
  });

  final int propertyId;
  final String name;
  final String address;
  final String description;
  final String status;
  final int numberOfFloors;

  factory RoomPropertyHeader.fromJson(Map<String, dynamic> json) {
    return RoomPropertyHeader(
      propertyId: _asInt(json['propertyId']),
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      numberOfFloors: _asInt(json['numberOfFloors']),
    );
  }
}

class RoomStats {
  const RoomStats({
    required this.totalRooms,
    required this.rentedRooms,
    required this.emptyRooms,
    required this.maintenanceRooms,
  });

  final int totalRooms;
  final int rentedRooms;
  final int emptyRooms;
  final int maintenanceRooms;

  factory RoomStats.fromJson(Map<String, dynamic> json) {
    return RoomStats(
      totalRooms: _asInt(json['totalRooms']),
      rentedRooms: _asInt(json['rentedRooms']),
      emptyRooms: _asInt(json['emptyRooms']),
      maintenanceRooms: _asInt(json['maintenanceRooms']),
    );
  }
}

class RoomFloor {
  const RoomFloor({required this.floorNumber, required this.rooms});

  final int floorNumber;
  final List<RoomCard> rooms;

  factory RoomFloor.fromJson(Map<String, dynamic> json) {
    final rawRooms = json['rooms'];
    return RoomFloor(
      floorNumber: _asInt(json['floorNumber']),
      rooms: rawRooms is List
          ? rawRooms
                .whereType<Map>()
                .map((item) => RoomCard.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class RoomCard {
  const RoomCard({
    required this.roomId,
    required this.roomName,
    required this.status,
    required this.tenantName,
    required this.currentOccupants,
    required this.maxOccupants,
    required this.rentPrice,
  });

  final int roomId;
  final String roomName;
  final String status;
  final String? tenantName;
  final int currentOccupants;
  final int maxOccupants;
  final double rentPrice;

  bool get isAvailable => status.toLowerCase() == 'available';
  bool get isMaintenance => status.toLowerCase() == 'maintenance';
  bool get isDeleted => status.toLowerCase() == 'deleted';

  factory RoomCard.fromJson(Map<String, dynamic> json) {
    return RoomCard(
      roomId: _asInt(json['roomId']),
      roomName: json['roomName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      tenantName: json['tenantName']?.toString(),
      currentOccupants: _asInt(json['currentOccupants']),
      maxOccupants: _asInt(json['maxOccupants']),
      rentPrice: _asDouble(json['rentPrice']),
    );
  }
}

class RoomDetail {
  const RoomDetail({
    required this.roomId,
    required this.propertyId,
    required this.propertyName,
    required this.roomName,
    required this.status,
    required this.rentPrice,
    required this.maxOccupants,
    required this.depositAmount,
    required this.contractStartDate,
    required this.contractEndDate,
    required this.contractId,
    required this.tenants,
    required this.currentPeriodMonth,
    required this.electricUsage,
    required this.waterUsage,
    required this.billingPeriodMonth,
    required this.currentInvoiceId,
    required this.currentInvoiceStatus,
    required this.canCreateInvoice,
    required this.effectiveFees,
    this.roomFeeTypeIds = const {},
    this.currentElectricOld = 0,
    this.currentElectricNew = 0,
    this.currentWaterOld = 0,
    this.currentWaterNew = 0,
    this.previousPeriodMonth,
    this.previousElectricOld,
    this.previousElectricNew,
    this.previousWaterOld,
    this.previousWaterNew,
    this.billingDay = 0,
    this.billingDueDate,
    this.hasBillingMeterReading = false,
    this.billingElectricOld = 0,
    this.billingElectricNew = 0,
    this.billingWaterOld = 0,
    this.billingWaterNew = 0,
    this.billingElectricUsage = 0,
    this.billingWaterUsage = 0,
    this.furnitures = const [],
  });

  final int roomId;
  final int propertyId;
  final String propertyName;
  final String roomName;
  final String status;
  final double rentPrice;
  final int maxOccupants;
  final double? depositAmount;
  final String? contractStartDate;
  final String? contractEndDate;
  final int? contractId;
  final List<RoomTenant> tenants;
  final int? currentPeriodMonth;
  final int electricUsage;
  final int waterUsage;
  final int billingPeriodMonth;
  final int? currentInvoiceId;
  final String? currentInvoiceStatus;
  final bool canCreateInvoice;
  final List<RoomFee> effectiveFees;
  final Set<int> roomFeeTypeIds;
  final int currentElectricOld;
  final int currentElectricNew;
  final int currentWaterOld;
  final int currentWaterNew;
  final int? previousPeriodMonth;
  final int? previousElectricOld;
  final int? previousElectricNew;
  final int? previousWaterOld;
  final int? previousWaterNew;
  final int billingDay;
  final String? billingDueDate;
  final bool hasBillingMeterReading;
  final int billingElectricOld;
  final int billingElectricNew;
  final int billingWaterOld;
  final int billingWaterNew;
  final int billingElectricUsage;
  final int billingWaterUsage;
  final List<RoomFurniture> furnitures;

  bool get hasTenants => tenants.isNotEmpty;
  bool get isMaintenance => status.toLowerCase() == 'maintenance';
  bool get isDeleted => status.toLowerCase() == 'deleted';

  RoomCard toDeletedRoomCard() {
    return RoomCard(
      roomId: roomId,
      roomName: roomName,
      status: 'deleted',
      tenantName: tenants.isEmpty ? null : tenants.first.fullName,
      currentOccupants: tenants.length,
      maxOccupants: maxOccupants,
      rentPrice: rentPrice,
    );
  }

  factory RoomDetail.fromJson(Map<String, dynamic> json) {
    final rawTenants = json['tenants'];
    return RoomDetail(
      roomId: _asInt(json['roomId']),
      propertyId: _asInt(json['propertyId']),
      propertyName: json['propertyName']?.toString() ?? '',
      roomName: json['roomName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      rentPrice: _asDouble(json['rentPrice']),
      maxOccupants: _asInt(json['maxOccupants']),
      depositAmount: _asNullableDouble(json['depositAmount']),
      contractStartDate: json['contractStartDate']?.toString(),
      contractEndDate: json['contractEndDate']?.toString(),
      contractId: _asNullableInt(json['contractId']),
      tenants: rawTenants is List
          ? rawTenants
                .whereType<Map>()
                .map((item) => RoomTenant.fromJson(item.cast()))
                .toList()
          : const [],
      currentPeriodMonth: _asNullableInt(json['currentPeriodMonth']),
      electricUsage: _asInt(json['electricUsage']),
      waterUsage: _asInt(json['waterUsage']),
      billingPeriodMonth: _asInt(json['billingPeriodMonth']),
      currentInvoiceId: _asNullableInt(json['currentInvoiceId']),
      currentInvoiceStatus: json['currentInvoiceStatus']?.toString(),
      canCreateInvoice: json['canCreateInvoice'] == true,
      effectiveFees: json['effectiveFees'] is List
          ? (json['effectiveFees'] as List)
                .whereType<Map>()
                .map((item) => RoomFee.fromJson(item.cast()))
                .toList()
          : const [],
      roomFeeTypeIds: json['roomFeeTypeIds'] is List
          ? (json['roomFeeTypeIds'] as List).map(_asInt).toSet()
          : const {},
      currentElectricOld: _asInt(json['currentElectricOld']),
      currentElectricNew: _asInt(json['currentElectricNew']),
      currentWaterOld: _asInt(json['currentWaterOld']),
      currentWaterNew: _asInt(json['currentWaterNew']),
      previousPeriodMonth: _asNullableInt(json['previousPeriodMonth']),
      previousElectricOld: _asNullableInt(json['previousElectricOld']),
      previousElectricNew: _asNullableInt(json['previousElectricNew']),
      previousWaterOld: _asNullableInt(json['previousWaterOld']),
      previousWaterNew: _asNullableInt(json['previousWaterNew']),
      billingDay: _asInt(json['billingDay']),
      billingDueDate: json['billingDueDate']?.toString(),
      hasBillingMeterReading: json['hasBillingMeterReading'] == true,
      billingElectricOld: _asInt(json['billingElectricOld']),
      billingElectricNew: _asInt(json['billingElectricNew']),
      billingWaterOld: _asInt(json['billingWaterOld']),
      billingWaterNew: _asInt(json['billingWaterNew']),
      billingElectricUsage: _asInt(json['billingElectricUsage']),
      billingWaterUsage: _asInt(json['billingWaterUsage']),
      furnitures: json['furnitures'] is List
          ? (json['furnitures'] as List)
                .whereType<Map>()
                .map((item) => RoomFurniture.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class RoomFee {
  const RoomFee({
    required this.feeSettingId,
    required this.feeTypeId,
    required this.feeTypeName,
    required this.calculationMethod,
    required this.unitPrice,
    required this.baseAmount,
  });

  final int feeSettingId;
  final int feeTypeId;
  final String feeTypeName;
  final String calculationMethod;
  final double unitPrice;
  final double baseAmount;

  factory RoomFee.fromJson(Map<String, dynamic> json) {
    return RoomFee(
      feeSettingId: _asInt(json['feeSettingId']),
      feeTypeId: _asInt(json['feeTypeId']),
      feeTypeName: json['feeTypeName']?.toString() ?? '',
      calculationMethod: json['calculationMethod']?.toString() ?? '',
      unitPrice: _asDouble(json['unitPrice']),
      baseAmount: _asDouble(json['baseAmount']),
    );
  }
}

class RoomTenant {
  const RoomTenant({
    required this.tenantId,
    required this.occupancyId,
    required this.contractId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.isPrimary,
    required this.isTemporaryResidenceRegistered,
    this.roomId,
    this.roomName,
    this.propertyId,
    this.propertyName,
    this.floorNumber,
    this.contractStartDate,
    this.contractEndDate,
  });

  final int tenantId;
  final int? occupancyId;
  final int? contractId;
  final String fullName;
  final String? phone;
  final String? email;
  final bool isPrimary;
  final bool isTemporaryResidenceRegistered;
  final int? roomId;
  final String? roomName;
  final int? propertyId;
  final String? propertyName;
  final int? floorNumber;
  final String? contractStartDate;
  final String? contractEndDate;

  RoomTenant copyWithRoom({
    required int roomId,
    required String roomName,
    required int propertyId,
    required String propertyName,
    int? floorNumber,
    String? contractStartDate,
    String? contractEndDate,
  }) {
    return RoomTenant(
      tenantId: tenantId,
      occupancyId: occupancyId,
      contractId: contractId,
      fullName: fullName,
      phone: phone,
      email: email,
      isPrimary: isPrimary,
      isTemporaryResidenceRegistered: isTemporaryResidenceRegistered,
      roomId: roomId,
      roomName: roomName,
      propertyId: propertyId,
      propertyName: propertyName,
      floorNumber: floorNumber ?? this.floorNumber,
      contractStartDate: contractStartDate ?? this.contractStartDate,
      contractEndDate: contractEndDate ?? this.contractEndDate,
    );
  }

  factory RoomTenant.fromJson(Map<String, dynamic> json) {
    return RoomTenant(
      tenantId: _asInt(json['tenantId']),
      occupancyId: _asNullableInt(json['occupancyId']),
      contractId: _asNullableInt(json['contractId']),
      fullName: json['fullName']?.toString() ?? '',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      isPrimary: json['isPrimary'] == true,
      isTemporaryResidenceRegistered:
          json['isTemporaryResidenceRegistered'] == true,
      contractStartDate: json['contractStartDate']?.toString(),
      contractEndDate: json['contractEndDate']?.toString(),
    );
  }
}

class RoomRequest {
  const RoomRequest({
    required this.roomName,
    required this.rentPrice,
    required this.maxOccupants,
    this.floor,
    this.imagePaths = const [],
  });

  final String roomName;
  final double rentPrice;
  final int maxOccupants;
  final int? floor;
  final List<String> imagePaths;

  Map<String, dynamic> toJson() {
    return {
      'roomName': roomName,
      'rentPrice': rentPrice,
      'maxOccupants': maxOccupants,
      if (floor != null) 'floor': floor,
    };
  }

  Map<String, dynamic> toMultipartFields() {
    return {
      'roomName': roomName,
      'rentPrice': rentPrice,
      'maxOccupants': maxOccupants,
      if (floor != null) 'floor': floor,
    };
  }
}

class RentRoomRequest {
  const RentRoomRequest({
    required this.depositAmount,
    required this.startDate,
    required this.endDate,
    required this.primaryIndex,
    required this.occupants,
    this.initialElectricReading,
    this.initialWaterReading,
  });

  final double depositAmount;
  final DateTime startDate;
  final DateTime endDate;
  final int primaryIndex;
  final int? initialElectricReading;
  final int? initialWaterReading;
  final List<RentRoomTenantRequest> occupants;

  Map<String, dynamic> toJson() {
    return {
      'depositAmount': depositAmount,
      'startDate': _dateOnly(startDate),
      'endDate': _dateOnly(endDate),
      'primaryIndex': primaryIndex,
      if (initialElectricReading != null)
        'initialElectricReading': initialElectricReading,
      if (initialWaterReading != null)
        'initialWaterReading': initialWaterReading,
      'occupants': occupants.map((tenant) => tenant.toJson()).toList(),
    };
  }
}

class RentRoomTenantRequest {
  const RentRoomTenantRequest({
    required this.fullName,
    this.phone,
    this.email,
    this.identityNo,
    this.dateOfBirth,
    this.permanentAddress,
  });

  final String fullName;
  final String? phone;
  final String? email;
  final String? identityNo;
  final DateTime? dateOfBirth;
  final String? permanentAddress;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (email != null && email!.isNotEmpty) 'email': email,
      if (identityNo != null && identityNo!.isNotEmpty)
        'identityNo': identityNo,
      if (dateOfBirth != null) 'dateOfBirth': _dateOnly(dateOfBirth!),
      if (permanentAddress != null && permanentAddress!.isNotEmpty)
        'permanentAddress': permanentAddress,
    };
  }
}

class CancelRoomRentalRequest {
  const CancelRoomRentalRequest({required this.confirmationTenantName});

  final String confirmationTenantName;

  Map<String, dynamic> toJson() {
    return {'confirmationTenantName': confirmationTenantName};
  }
}

class RoomMeterReadingRequest {
  const RoomMeterReadingRequest({
    required this.periodMonth,
    required this.electricOld,
    required this.electricNew,
    required this.waterOld,
    required this.waterNew,
  });

  final int periodMonth;
  final int electricOld;
  final int electricNew;
  final int waterOld;
  final int waterNew;

  Map<String, dynamic> toJson() {
    return {
      'periodMonth': periodMonth,
      'electricOld': electricOld,
      'electricNew': electricNew,
      'waterOld': waterOld,
      'waterNew': waterNew,
    };
  }
}

class RoomFeeSettingRequest {
  const RoomFeeSettingRequest({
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

class RoomFurniture {
  const RoomFurniture({
    required this.roomFurnitureId,
    required this.name,
    required this.quantity,
    required this.status,
    this.roomId,
    this.furnitureCatalogId,
    this.furnitureStatusId,
    this.description,
    this.images = const [],
  });

  final int roomFurnitureId;
  final int? roomId;
  final int? furnitureCatalogId;
  final int? furnitureStatusId;
  final String name;
  final int quantity;
  final String status;
  final String? description;
  final List<RoomFurnitureImage> images;

  factory RoomFurniture.fromJson(Map<String, dynamic> json) {
    return RoomFurniture(
      roomFurnitureId: _asInt(json['roomFurnitureId']),
      roomId: _asNullableInt(json['roomId']),
      furnitureCatalogId: _asNullableInt(json['furnitureCatalogId']),
      furnitureStatusId: _asNullableInt(json['furnitureStatusId']),
      name: json['name']?.toString() ?? json['furnitureName']?.toString() ?? '',
      quantity: _asInt(json['quantity']),
      status:
          json['status']?.toString() ??
          json['furnitureStatus']?.toString() ??
          '',
      description: json['description']?.toString(),
      images: json['images'] is List
          ? (json['images'] as List)
                .whereType<Map>()
                .map((item) => RoomFurnitureImage.fromJson(item.cast()))
                .toList()
          : [
              if (json['thumbnailUrl'] != null)
                RoomFurnitureImage(
                  storedFileId: 0,
                  url: json['thumbnailUrl'].toString(),
                ),
            ],
    );
  }
}

class RoomFurnitureImage {
  const RoomFurnitureImage({
    required this.storedFileId,
    required this.url,
    this.storedFileRefId,
    this.fileName,
    this.storagePath,
  });

  final int storedFileId;
  final int? storedFileRefId;
  final String? fileName;
  final String? storagePath;
  final String url;

  factory RoomFurnitureImage.fromJson(Map<String, dynamic> json) {
    return RoomFurnitureImage(
      storedFileId: _asInt(json['storedFileId']),
      storedFileRefId: _asNullableInt(json['storedFileRefId']),
      fileName: json['fileName']?.toString(),
      storagePath: json['storagePath']?.toString(),
      url: json['url']?.toString() ?? json['storagePath']?.toString() ?? '',
    );
  }
}

class FurnitureStatusOption {
  const FurnitureStatusOption({
    required this.furnitureStatusId,
    required this.name,
  });

  final int furnitureStatusId;
  final String name;

  factory FurnitureStatusOption.fromJson(Map<String, dynamic> json) {
    return FurnitureStatusOption(
      furnitureStatusId: _asInt(json['furnitureStatusId']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class FurnitureCatalogOption {
  const FurnitureCatalogOption({
    required this.furnitureCatalogId,
    required this.name,
  });

  final int furnitureCatalogId;
  final String name;

  factory FurnitureCatalogOption.fromJson(Map<String, dynamic> json) {
    return FurnitureCatalogOption(
      furnitureCatalogId: _asInt(json['furnitureCatalogId']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class RoomFurnitureRequest {
  const RoomFurnitureRequest({
    required this.quantity,
    required this.furnitureStatusId,
    this.name,
    this.furnitureCatalogId,
    this.description,
    this.imagePaths = const [],
    this.deleteImageIds = const [],
  });

  final String? name;
  final int? furnitureCatalogId;
  final int quantity;
  final int furnitureStatusId;
  final String? description;
  final List<String> imagePaths;
  final List<int> deleteImageIds;

  Map<String, dynamic> toMultipartFields() {
    return {
      if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
      if (furnitureCatalogId != null) 'furnitureCatalogId': furnitureCatalogId,
      'quantity': quantity,
      'furnitureStatusId': furnitureStatusId,
      if (description != null && description!.trim().isNotEmpty)
        'description': description!.trim(),
      for (var i = 0; i < deleteImageIds.length; i++)
        'deleteImageIds[$i]': deleteImageIds[i],
    };
  }
}

class RoomStructureRequest {
  const RoomStructureRequest({
    required this.numberOfFloors,
    required this.roomsPerFloor,
    required this.defaultRentPrice,
  });

  final int numberOfFloors;
  final List<int> roomsPerFloor;
  final double defaultRentPrice;

  Map<String, dynamic> toJson() {
    return {
      'numberOfFloors': numberOfFloors,
      'roomsPerFloor': roomsPerFloor,
      'defaultRentPrice': defaultRentPrice,
    };
  }
}

class RoomStructureResult {
  const RoomStructureResult({
    required this.propertyId,
    required this.createdCount,
    required this.deletedCount,
  });

  final int propertyId;
  final int createdCount;
  final int deletedCount;

  factory RoomStructureResult.fromBatchJson(Map<String, dynamic> json) {
    return RoomStructureResult(
      propertyId: _asInt(json['propertyId']),
      createdCount: _asInt(json['totalCreated']),
      deletedCount: 0,
    );
  }

  factory RoomStructureResult.fromUpdateJson(Map<String, dynamic> json) {
    return RoomStructureResult(
      propertyId: _asInt(json['propertyId']),
      createdCount: _asInt(json['createdCount']),
      deletedCount: _asInt(json['deletedCount']),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  return value is Map ? value.cast<String, dynamic>() : {};
}

int _asInt(Object? value) {
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  return int.tryParse(value?.toString() ?? '');
}

double _asDouble(Object? value) {
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _asNullableDouble(Object? value) {
  return double.tryParse(value?.toString() ?? '');
}

String _dateOnly(DateTime value) {
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
