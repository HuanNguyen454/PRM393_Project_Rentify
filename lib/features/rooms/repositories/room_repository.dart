import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/room_models.dart';

final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  return ApiRoomRepository(ref.watch(apiClientProvider));
});

abstract class RoomRepository {
  Future<RoomManagementResponse> getRooms(int propertyId);
  Future<RoomDetail> getRoomDetail(int propertyId, int roomId);
  Future<Map<String, dynamic>> createRoomMultipart(
    int propertyId,
    RoomRequest request,
  );
  Future<RoomStructureResult> configureRooms(
    int propertyId,
    RoomStructureRequest request, {
    required bool isUpdateMode,
  });
  Future<Map<String, dynamic>> updateRoom(
    int propertyId,
    int roomId,
    RoomRequest request,
  );
  Future<Map<String, dynamic>> updateMeterReading(
    int propertyId,
    int roomId,
    RoomMeterReadingRequest request,
  );
  Future<RoomFee> upsertRoomFeeSetting(
    int propertyId,
    int roomId,
    RoomFeeSettingRequest request,
  );
  Future<void> deleteRoomFeeSetting(
    int propertyId,
    int roomId,
    int feeSettingId,
  );
  Future<Map<String, dynamic>> deleteRoom(int propertyId, int roomId);
  Future<Map<String, dynamic>> restoreRoom(int propertyId, int roomId);
  Future<Map<String, dynamic>> setMaintenance(int propertyId, int roomId);
  Future<Map<String, dynamic>> endMaintenance(int propertyId, int roomId);
  Future<Map<String, dynamic>> rentRoom(
    int propertyId,
    int roomId,
    RentRoomRequest request,
  );
  Future<Map<String, dynamic>> cancelRental(
    int propertyId,
    int roomId,
    CancelRoomRentalRequest request,
  );
  Future<List<RoomFurniture>> getRoomFurnitures(int propertyId, int roomId);
  Future<RoomFurniture> getRoomFurnitureDetail(
    int propertyId,
    int roomId,
    int furnitureId,
  );
  Future<RoomFurniture> createRoomFurniture(
    int propertyId,
    int roomId,
    RoomFurnitureRequest request,
  );
  Future<RoomFurniture> updateRoomFurniture(
    int propertyId,
    int roomId,
    int furnitureId,
    RoomFurnitureRequest request,
  );
  Future<void> deleteRoomFurniture(int propertyId, int roomId, int furnitureId);
  Future<List<FurnitureStatusOption>> getFurnitureStatuses();
  Future<List<FurnitureCatalogOption>> getFurnitureCatalogs();
}

class ApiRoomRepository implements RoomRepository {
  const ApiRoomRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<RoomManagementResponse> getRooms(int propertyId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms',
    );
    return RoomManagementResponse.fromJson(response);
  }

  @override
  Future<RoomDetail> getRoomDetail(int propertyId, int roomId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId',
    );
    return RoomDetail.fromJson(response);
  }

  @override
  Future<Map<String, dynamic>> createRoomMultipart(
    int propertyId,
    RoomRequest request,
  ) async {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms',
      data: await _formDataWithFiles(
        request.toMultipartFields(),
        request.imagePaths,
      ),
    );
  }

  @override
  Future<RoomStructureResult> configureRooms(
    int propertyId,
    RoomStructureRequest request, {
    required bool isUpdateMode,
  }) async {
    if (isUpdateMode) {
      final response = await _apiClient.put<Map<String, dynamic>>(
        'api/properties/$propertyId/rooms/structure',
        data: request.toJson(),
      );
      return RoomStructureResult.fromUpdateJson(response);
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/batch',
      data: request.toJson(),
    );
    return RoomStructureResult.fromBatchJson(response);
  }

  @override
  Future<Map<String, dynamic>> updateRoom(
    int propertyId,
    int roomId,
    RoomRequest request,
  ) async {
    final data = request.imagePaths.isEmpty
        ? request.toJson()
        : await _formDataWithFiles(
            request.toMultipartFields(),
            request.imagePaths,
          );
    return _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId',
      data: data,
    );
  }

  @override
  Future<Map<String, dynamic>> updateMeterReading(
    int propertyId,
    int roomId,
    RoomMeterReadingRequest request,
  ) {
    return _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/meter-reading',
      data: request.toJson(),
    );
  }

  @override
  Future<RoomFee> upsertRoomFeeSetting(
    int propertyId,
    int roomId,
    RoomFeeSettingRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/fee-settings/${request.feeTypeId}',
      data: request.toJson(),
    );
    return RoomFee.fromJson(response);
  }

  @override
  Future<void> deleteRoomFeeSetting(
    int propertyId,
    int roomId,
    int feeSettingId,
  ) {
    return _apiClient
        .delete<Object?>(
          'api/properties/$propertyId/rooms/$roomId/fee-settings/$feeSettingId',
        )
        .then((_) {});
  }

  @override
  Future<Map<String, dynamic>> deleteRoom(int propertyId, int roomId) {
    return _apiClient.delete<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId',
    );
  }

  @override
  Future<Map<String, dynamic>> restoreRoom(int propertyId, int roomId) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/restore',
    );
  }

  @override
  Future<Map<String, dynamic>> setMaintenance(int propertyId, int roomId) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/maintenance',
    );
  }

  @override
  Future<Map<String, dynamic>> endMaintenance(int propertyId, int roomId) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/maintenance/end',
    );
  }

  @override
  Future<Map<String, dynamic>> rentRoom(
    int propertyId,
    int roomId,
    RentRoomRequest request,
  ) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/rent',
      data: request.toJson(),
    );
  }

  @override
  Future<Map<String, dynamic>> cancelRental(
    int propertyId,
    int roomId,
    CancelRoomRentalRequest request,
  ) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/cancel-rental',
      data: request.toJson(),
    );
  }

  @override
  Future<List<RoomFurniture>> getRoomFurnitures(
    int propertyId,
    int roomId,
  ) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/furnitures',
    );
    return response
        .whereType<Map>()
        .map((item) => RoomFurniture.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<RoomFurniture> getRoomFurnitureDetail(
    int propertyId,
    int roomId,
    int furnitureId,
  ) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/furnitures/$furnitureId',
    );
    return RoomFurniture.fromJson(response);
  }

  @override
  Future<RoomFurniture> createRoomFurniture(
    int propertyId,
    int roomId,
    RoomFurnitureRequest request,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/furnitures',
      data: await _formDataWithFiles(
        request.toMultipartFields(),
        request.imagePaths,
      ),
    );
    return RoomFurniture.fromJson(response);
  }

  @override
  Future<RoomFurniture> updateRoomFurniture(
    int propertyId,
    int roomId,
    int furnitureId,
    RoomFurnitureRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId/furnitures/$furnitureId',
      data: await _formDataWithFiles(
        request.toMultipartFields(),
        request.imagePaths,
      ),
    );
    return RoomFurniture.fromJson(response);
  }

  @override
  Future<void> deleteRoomFurniture(
    int propertyId,
    int roomId,
    int furnitureId,
  ) {
    return _apiClient
        .delete<Object?>(
          'api/properties/$propertyId/rooms/$roomId/furnitures/$furnitureId',
        )
        .then((_) {});
  }

  @override
  Future<List<FurnitureStatusOption>> getFurnitureStatuses() async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/furniture-statuses',
    );
    return response
        .whereType<Map>()
        .map((item) => FurnitureStatusOption.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<List<FurnitureCatalogOption>> getFurnitureCatalogs() async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/furniture-catalogs',
    );
    return response
        .whereType<Map>()
        .map((item) => FurnitureCatalogOption.fromJson(item.cast()))
        .toList();
  }

  Future<FormData> _formDataWithFiles(
    Map<String, dynamic> fields,
    List<String> imagePaths,
  ) async {
    final map = Map<String, dynamic>.from(fields);
    if (imagePaths.isNotEmpty) {
      map['Images'] = [
        for (final path in imagePaths) await MultipartFile.fromFile(path),
      ];
    }
    return FormData.fromMap(map);
  }
}
