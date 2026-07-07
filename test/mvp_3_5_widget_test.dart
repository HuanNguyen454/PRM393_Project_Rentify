import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prm393_project_rentify/features/properties/models/property_models.dart';
import 'package:prm393_project_rentify/features/properties/repositories/property_repository.dart';
import 'package:prm393_project_rentify/features/properties/views/property_settings_screen.dart';
import 'package:prm393_project_rentify/features/properties/views/properties_screen.dart';
import 'package:prm393_project_rentify/features/rooms/models/room_models.dart';
import 'package:prm393_project_rentify/features/rooms/repositories/room_repository.dart';
import 'package:prm393_project_rentify/features/rooms/views/room_detail_screen.dart';
import 'package:prm393_project_rentify/features/rooms/views/rooms_screen.dart';
import 'package:prm393_project_rentify/features/tenants/views/tenants_screen.dart';

void main() {
  testWidgets('Properties screen shows property list', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          propertyRepositoryProvider.overrideWithValue(
            _FakePropertyRepository(),
          ),
        ],
        child: const MaterialApp(home: PropertiesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Khu A'), findsOneWidget);
    expect(find.textContaining('Quan 7'), findsOneWidget);
  });

  testWidgets('Rooms screen shows rooms grouped by floor', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          roomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        ],
        child: const MaterialApp(home: RoomsScreen(propertyId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Tang 1'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Tang 1'), findsOneWidget);
    expect(find.text('P101'), findsOneWidget);
  });

  testWidgets('Room detail shows tenants', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          roomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        ],
        child: const MaterialApp(
          home: RoomDetailScreen(propertyId: 1, roomId: 10),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Nguyen Van A'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Nguyen Van A'), findsOneWidget);
    expect(find.textContaining('Dai dien'), findsOneWidget);
  });

  testWidgets('Property settings shows fee settings', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          propertyRepositoryProvider.overrideWithValue(
            _FakePropertyRepository(),
          ),
          roomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        ],
        child: const MaterialApp(home: PropertySettingsScreen(propertyId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thong tin khu tro'), findsOneWidget);
    expect(find.text('Dien'), findsOneWidget);
  });

  testWidgets('Property tenants screen shows tenants by property', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          propertyRepositoryProvider.overrideWithValue(
            _FakePropertyRepository(),
          ),
          roomRepositoryProvider.overrideWithValue(_FakeRoomRepository()),
        ],
        child: const MaterialApp(home: TenantsScreen(propertyId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Nguyen Van A'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Nguyen Van A'), findsOneWidget);
    expect(find.textContaining('Tang 1'), findsOneWidget);
  });
}

class _FakePropertyRepository implements PropertyRepository {
  @override
  Future<PropertyFeeSetting> addFeeSetting(
    int propertyId,
    PropertyFeeSettingRequest request,
  ) async {
    return _fee;
  }

  @override
  Future<PropertyCard> createProperty(PropertyRequest request) async {
    return _property;
  }

  @override
  Future<Map<String, dynamic>> deleteProperty(int propertyId) async {
    return {'propertyId': propertyId};
  }

  @override
  Future<Map<String, dynamic>> deleteFeeSetting(
    int propertyId,
    int feeSettingId,
  ) async {
    return {'feeSettingId': feeSettingId};
  }

  @override
  Future<List<PropertyFeeSetting>> getFeeSettings(int propertyId) async {
    return const [_fee];
  }

  @override
  Future<PropertyManagementResponse> getProperties() async {
    return const PropertyManagementResponse(
      summary: PropertySummary(
        totalProperties: 1,
        totalRooms: 1,
        occupiedRooms: 1,
        occupancyRate: 100,
      ),
      properties: [_property],
    );
  }

  @override
  Future<Map<String, dynamic>> restoreProperty(int propertyId) async {
    return {'propertyId': propertyId};
  }

  @override
  Future<PropertyCard> updateProperty(
    int propertyId,
    PropertyRequest request,
  ) async {
    return _property;
  }

  @override
  Future<PropertyFeeSetting> updateFeeSetting(
    int propertyId,
    int feeSettingId,
    PropertyFeeSettingRequest request,
  ) async {
    return _fee;
  }
}

class _FakeRoomRepository implements RoomRepository {
  @override
  Future<Map<String, dynamic>> cancelRental(
    int propertyId,
    int roomId,
    CancelRoomRentalRequest request,
  ) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> createRoomMultipart(
    int propertyId,
    RoomRequest request,
  ) async {
    return {};
  }

  @override
  Future<RoomStructureResult> configureRooms(
    int propertyId,
    RoomStructureRequest request, {
    required bool isUpdateMode,
  }) async {
    return RoomStructureResult(
      propertyId: propertyId,
      createdCount: request.roomsPerFloor.fold(0, (sum, count) => sum + count),
      deletedCount: 0,
    );
  }

  @override
  Future<Map<String, dynamic>> deleteRoom(int propertyId, int roomId) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> deleteRoomFeeSetting(
    int propertyId,
    int roomId,
    int feeSettingId,
  ) async {
    return {};
  }

  @override
  Future<void> deleteRoomFurniture(
    int propertyId,
    int roomId,
    int furnitureId,
  ) async {}

  @override
  Future<Map<String, dynamic>> endMaintenance(
    int propertyId,
    int roomId,
  ) async {
    return {};
  }

  @override
  Future<RoomDetail> getRoomDetail(int propertyId, int roomId) async {
    return _roomDetail;
  }

  @override
  Future<List<FurnitureCatalogOption>> getFurnitureCatalogs() async {
    return const [FurnitureCatalogOption(furnitureCatalogId: 1, name: 'Ban')];
  }

  @override
  Future<List<FurnitureStatusOption>> getFurnitureStatuses() async {
    return const [FurnitureStatusOption(furnitureStatusId: 1, name: 'Tot')];
  }

  @override
  Future<RoomFurniture> getRoomFurnitureDetail(
    int propertyId,
    int roomId,
    int furnitureId,
  ) async {
    return _furniture;
  }

  @override
  Future<List<RoomFurniture>> getRoomFurnitures(
    int propertyId,
    int roomId,
  ) async {
    return const [_furniture];
  }

  @override
  Future<RoomManagementResponse> getRooms(int propertyId) async {
    return const RoomManagementResponse(
      property: RoomPropertyHeader(
        propertyId: 1,
        name: 'Khu A',
        address: 'Quan 7',
        description: '',
        status: 'Active',
        numberOfFloors: 1,
      ),
      stats: RoomStats(
        totalRooms: 1,
        rentedRooms: 1,
        emptyRooms: 0,
        maintenanceRooms: 0,
      ),
      floors: [
        RoomFloor(
          floorNumber: 1,
          rooms: [
            RoomCard(
              roomId: 10,
              roomName: 'P101',
              status: 'Occupied',
              tenantName: 'Nguyen Van A',
              currentOccupants: 1,
              maxOccupants: 2,
              rentPrice: 2500000,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Future<Map<String, dynamic>> rentRoom(
    int propertyId,
    int roomId,
    RentRoomRequest request,
  ) async {
    return {};
  }

  @override
  Future<RoomFurniture> createRoomFurniture(
    int propertyId,
    int roomId,
    RoomFurnitureRequest request,
  ) async {
    return _furniture;
  }

  @override
  Future<Map<String, dynamic>> restoreRoom(int propertyId, int roomId) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> setMaintenance(
    int propertyId,
    int roomId,
  ) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> updateRoom(
    int propertyId,
    int roomId,
    RoomRequest request,
  ) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> updateMeterReading(
    int propertyId,
    int roomId,
    RoomMeterReadingRequest request,
  ) async {
    return {};
  }

  @override
  Future<RoomFee> upsertRoomFeeSetting(
    int propertyId,
    int roomId,
    RoomFeeSettingRequest request,
  ) async {
    return const RoomFee(
      feeSettingId: 1,
      feeTypeId: 1,
      feeTypeName: 'Dien',
      calculationMethod: 'per_usage',
      unitPrice: 3500,
      baseAmount: 0,
    );
  }

  @override
  Future<RoomFurniture> updateRoomFurniture(
    int propertyId,
    int roomId,
    int furnitureId,
    RoomFurnitureRequest request,
  ) async {
    return _furniture;
  }
}

const _fee = PropertyFeeSetting(
  feeSettingId: 1,
  propertyId: 1,
  feeTypeId: 1,
  feeTypeName: 'Dien',
  calculationMethod: 'per_usage',
  unitPrice: 3500,
  baseAmount: 0,
);

const _property = PropertyCard(
  propertyId: 1,
  shortCode: 'KA',
  name: 'Khu A',
  address: 'Quan 7',
  status: 'Active',
  totalRooms: 1,
  occupancyRate: 100,
);

const _roomDetail = RoomDetail(
  roomId: 10,
  propertyId: 1,
  propertyName: 'Khu A',
  roomName: 'P101',
  status: 'Occupied',
  rentPrice: 2500000,
  maxOccupants: 2,
  depositAmount: 1000000,
  contractStartDate: '2026-07-07',
  contractEndDate: '2027-07-07',
  contractId: 5,
  currentPeriodMonth: 202607,
  electricUsage: 12,
  waterUsage: 3,
  billingPeriodMonth: 202607,
  currentInvoiceId: null,
  currentInvoiceStatus: null,
  canCreateInvoice: true,
  effectiveFees: [
    RoomFee(
      feeSettingId: 1,
      feeTypeId: 1,
      feeTypeName: 'Dien',
      calculationMethod: 'per_usage',
      unitPrice: 3500,
      baseAmount: 0,
    ),
  ],
  currentElectricOld: 10,
  currentElectricNew: 22,
  currentWaterOld: 5,
  currentWaterNew: 8,
  billingDay: 7,
  billingElectricOld: 10,
  billingElectricNew: 22,
  billingWaterOld: 5,
  billingWaterNew: 8,
  billingElectricUsage: 12,
  billingWaterUsage: 3,
  furnitures: [_furniture],
  tenants: [
    RoomTenant(
      tenantId: 1,
      occupancyId: 1,
      contractId: 5,
      fullName: 'Nguyen Van A',
      phone: '0901234567',
      email: 'a@example.com',
      isPrimary: true,
      isTemporaryResidenceRegistered: true,
    ),
  ],
);

const _furniture = RoomFurniture(
  roomFurnitureId: 1,
  furnitureCatalogId: 1,
  furnitureStatusId: 1,
  name: 'Ban',
  quantity: 1,
  status: 'Tot',
);
