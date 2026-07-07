import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../properties/repositories/property_repository.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/repositories/room_repository.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return AggregatedTenantRepository(
    ref.watch(propertyRepositoryProvider),
    ref.watch(roomRepositoryProvider),
  );
});

abstract class TenantRepository {
  Future<List<RoomTenant>> getTenants();
  Future<List<RoomTenant>> getTenantsByProperty(int propertyId);
}

class AggregatedTenantRepository implements TenantRepository {
  const AggregatedTenantRepository(
    this._propertyRepository,
    this._roomRepository,
  );

  final PropertyRepository _propertyRepository;
  final RoomRepository _roomRepository;

  @override
  Future<List<RoomTenant>> getTenants() async {
    final properties = await _propertyRepository.getProperties();
    final tenants = <RoomTenant>[];

    for (final property in properties.properties) {
      tenants.addAll(await getTenantsByProperty(property.propertyId));
    }

    return tenants;
  }

  @override
  Future<List<RoomTenant>> getTenantsByProperty(int propertyId) async {
    final roomManagement = await _roomRepository.getRooms(propertyId);
    final tenants = <RoomTenant>[];

    for (final floor in roomManagement.floors) {
      final occupiedRooms = floor.rooms.where(
        (room) => room.tenantName != null && room.tenantName!.isNotEmpty,
      );

      for (final room in occupiedRooms) {
        final detail = await _roomRepository.getRoomDetail(
          propertyId,
          room.roomId,
        );
        tenants.addAll(
          detail.tenants.map(
            (tenant) => tenant.copyWithRoom(
              roomId: detail.roomId,
              roomName: detail.roomName,
              propertyId: detail.propertyId,
              propertyName: detail.propertyName,
              floorNumber: floor.floorNumber,
              contractStartDate: detail.contractStartDate,
              contractEndDate: detail.contractEndDate,
            ),
          ),
        );
      }
    }

    return tenants;
  }
}
