import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../properties/repositories/property_repository.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/repositories/room_repository.dart';
import '../models/tenant_models.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return AggregatedTenantRepository(
    ref.watch(apiClientProvider),
    ref.watch(propertyRepositoryProvider),
    ref.watch(roomRepositoryProvider),
  );
});

abstract class TenantRepository {
  Future<List<RoomTenant>> getTenants();
  Future<List<RoomTenant>> getTenantsByProperty(int propertyId);
  Future<TenantDetail> getTenantDetail(int tenantId);
  Future<TenantDetail> updateTenant(int tenantId, UpdateTenantRequest request);
}

class AggregatedTenantRepository implements TenantRepository {
  const AggregatedTenantRepository(
    this._apiClient,
    this._propertyRepository,
    this._roomRepository,
  );

  final ApiClient _apiClient;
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
      final occupiedRooms = floor.rooms.where((room) {
        final status = room.status.toLowerCase();
        final hasTenantName = room.tenantName?.trim().isNotEmpty ?? false;
        return status == 'occupied' ||
            room.currentOccupants > 0 ||
            hasTenantName;
      });

      for (final room in occupiedRooms) {
        final detail = await _roomRepository.getRoomDetail(
          propertyId,
          room.roomId,
        );
        if (detail.tenants.isNotEmpty) {
          tenants.addAll(
            detail.tenants.map(
              (tenant) => tenant.copyWithRoom(
                roomId: detail.roomId,
                roomName: detail.roomName,
                propertyId: detail.propertyId == 0
                    ? propertyId
                    : detail.propertyId,
                propertyName: detail.propertyName,
                floorNumber: floor.floorNumber,
                contractStartDate: detail.contractStartDate,
                contractEndDate: detail.contractEndDate,
              ),
            ),
          );
          continue;
        }

        final tenantName = room.tenantName?.trim();
        if (tenantName != null && tenantName.isNotEmpty) {
          tenants.add(
            RoomTenant(
              tenantId: 0,
              occupancyId: null,
              contractId: detail.contractId,
              fullName: tenantName,
              phone: null,
              email: null,
              isPrimary: true,
              isTemporaryResidenceRegistered: false,
              roomId: room.roomId,
              roomName: room.roomName,
              propertyId: detail.propertyId == 0
                  ? propertyId
                  : detail.propertyId,
              propertyName: detail.propertyName.isEmpty
                  ? roomManagement.property.name
                  : detail.propertyName,
              floorNumber: floor.floorNumber,
              contractStartDate: detail.contractStartDate,
              contractEndDate: detail.contractEndDate,
            ),
          );
        }
      }
    }

    return tenants;
  }

  @override
  Future<TenantDetail> getTenantDetail(int tenantId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/tenants/$tenantId',
    );
    return TenantDetail.fromJson(response);
  }

  @override
  Future<TenantDetail> updateTenant(
    int tenantId,
    UpdateTenantRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/tenants/$tenantId',
      data: request.toJson(),
    );
    return TenantDetail.fromJson(response);
  }
}
