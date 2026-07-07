import 'package:flutter_test/flutter_test.dart';
import 'package:prm393_project_rentify/features/rooms/models/room_models.dart';

void main() {
  test('RoomManagementResponse parses floors and rooms', () {
    final response = RoomManagementResponse.fromJson({
      'property': {
        'propertyId': 1,
        'name': 'Khu A',
        'address': 'Quan 7',
        'description': '',
        'status': 'Active',
        'numberOfFloors': 1,
      },
      'stats': {
        'totalRooms': 1,
        'rentedRooms': 1,
        'emptyRooms': 0,
        'maintenanceRooms': 0,
      },
      'floors': [
        {
          'floorNumber': 1,
          'rooms': [
            {
              'roomId': 10,
              'roomName': 'P101',
              'status': 'Occupied',
              'tenantName': 'Nguyen Van A',
              'currentOccupants': 1,
              'maxOccupants': 2,
              'rentPrice': 2500000,
            },
          ],
        },
      ],
    });

    expect(response.property.name, 'Khu A');
    expect(response.floors.single.floorNumber, 1);
    expect(response.allRooms.single.roomName, 'P101');
    expect(response.allRooms.single.tenantName, 'Nguyen Van A');
  });

  test('RoomDetail parses meter, fees, furnitures and tenants', () {
    final detail = RoomDetail.fromJson({
      'roomId': 10,
      'propertyId': 1,
      'propertyName': 'Khu A',
      'roomName': 'P101',
      'status': 'Occupied',
      'rentPrice': 2500000,
      'maxOccupants': 2,
      'currentElectricOld': 10,
      'currentElectricNew': 25,
      'electricUsage': 15,
      'currentWaterOld': 4,
      'currentWaterNew': 8,
      'waterUsage': 4,
      'billingPeriodMonth': 202607,
      'billingElectricOld': 10,
      'billingElectricNew': 25,
      'billingWaterOld': 4,
      'billingWaterNew': 8,
      'billingElectricUsage': 15,
      'billingWaterUsage': 4,
      'effectiveFees': [
        {
          'feeSettingId': 1,
          'feeTypeId': 2,
          'feeTypeName': 'Dien',
          'calculationMethod': 'per_usage',
          'unitPrice': 3500,
          'baseAmount': 0,
        },
      ],
      'furnitures': [
        {
          'roomFurnitureId': 3,
          'name': 'Ban',
          'quantity': 1,
          'status': 'Tot',
          'images': [
            {'storedFileId': 9, 'url': '/uploads/furnitures/a.jpg'},
          ],
        },
      ],
      'tenants': [
        {'tenantId': 7, 'fullName': 'Nguyen Van A', 'isPrimary': true},
      ],
    });

    expect(detail.billingElectricUsage, 15);
    expect(detail.effectiveFees.single.feeTypeName, 'Dien');
    expect(detail.furnitures.single.images.single.storedFileId, 9);
    expect(detail.tenants.single.fullName, 'Nguyen Van A');
  });

  test('RentRoomRequest maps to backend request shape', () {
    final request = RentRoomRequest(
      depositAmount: 1000000,
      startDate: DateTime(2026, 7, 7),
      endDate: DateTime(2027, 7, 7),
      primaryIndex: 0,
      occupants: const [
        RentRoomTenantRequest(
          fullName: 'Nguyen Van A',
          phone: '0901234567',
          email: 'a@example.com',
          identityNo: '123456789012',
        ),
      ],
    );

    expect(request.toJson(), {
      'depositAmount': 1000000.0,
      'startDate': '2026-07-07',
      'endDate': '2027-07-07',
      'primaryIndex': 0,
      'occupants': [
        {
          'fullName': 'Nguyen Van A',
          'phone': '0901234567',
          'email': 'a@example.com',
          'identityNo': '123456789012',
        },
      ],
    });
  });

  test('RoomStructureRequest maps to backend batch request shape', () {
    const request = RoomStructureRequest(
      numberOfFloors: 3,
      roomsPerFloor: [5, 4, 2],
      defaultRentPrice: 2500000,
    );

    expect(request.toJson(), {
      'numberOfFloors': 3,
      'roomsPerFloor': [5, 4, 2],
      'defaultRentPrice': 2500000.0,
    });
  });

  test('Meter, room fee, and furniture requests map to backend shape', () {
    const meter = RoomMeterReadingRequest(
      periodMonth: 202607,
      electricOld: 10,
      electricNew: 25,
      waterOld: 4,
      waterNew: 8,
    );
    const fee = RoomFeeSettingRequest(
      feeTypeId: 2,
      calculationMethod: 'per_usage',
      unitPrice: 3500,
      baseAmount: 0,
    );
    const furniture = RoomFurnitureRequest(
      name: 'Ban hoc',
      quantity: 1,
      furnitureStatusId: 1,
      description: 'Moi',
    );

    expect(meter.toJson()['periodMonth'], 202607);
    expect(fee.toJson()['calculationMethod'], 'per_usage');
    expect(furniture.toMultipartFields()['name'], 'Ban hoc');
  });
}
