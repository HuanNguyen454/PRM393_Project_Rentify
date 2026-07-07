import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  return ApiRoomRepository(ref.watch(apiClientProvider));
});

abstract class RoomRepository {
  Future<Map<String, dynamic>> getRooms(int propertyId);
  Future<Map<String, dynamic>> getRoomDetail(int propertyId, int roomId);
  Future<Map<String, dynamic>> updateRoom(
    int propertyId,
    int roomId,
    Map<String, dynamic> data,
  );
  Future<Map<String, dynamic>> deleteRoom(int propertyId, int roomId);
  Future<Map<String, dynamic>> restoreRoom(int propertyId, int roomId);
}

class ApiRoomRepository implements RoomRepository {
  const ApiRoomRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Map<String, dynamic>> getRooms(int propertyId) {
    return _apiClient.get<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms',
    );
  }

  @override
  Future<Map<String, dynamic>> getRoomDetail(int propertyId, int roomId) {
    return _apiClient.get<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId',
    );
  }

  @override
  Future<Map<String, dynamic>> updateRoom(
    int propertyId,
    int roomId,
    Map<String, dynamic> data,
  ) {
    return _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/rooms/$roomId',
      data: data,
    );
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
}
