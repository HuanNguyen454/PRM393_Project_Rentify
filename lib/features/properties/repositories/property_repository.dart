import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return ApiPropertyRepository(ref.watch(apiClientProvider));
});

abstract class PropertyRepository {
  Future<Map<String, dynamic>> getProperties();
  Future<Map<String, dynamic>> createProperty(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateProperty(
    int propertyId,
    Map<String, dynamic> data,
  );
  Future<Map<String, dynamic>> deleteProperty(int propertyId);
  Future<Map<String, dynamic>> restoreProperty(int propertyId);
}

class ApiPropertyRepository implements PropertyRepository {
  const ApiPropertyRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Map<String, dynamic>> getProperties() {
    return _apiClient.get<Map<String, dynamic>>('api/properties');
  }

  @override
  Future<Map<String, dynamic>> createProperty(Map<String, dynamic> data) {
    return _apiClient.post<Map<String, dynamic>>('api/properties', data: data);
  }

  @override
  Future<Map<String, dynamic>> updateProperty(
    int propertyId,
    Map<String, dynamic> data,
  ) {
    return _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId',
      data: data,
    );
  }

  @override
  Future<Map<String, dynamic>> deleteProperty(int propertyId) {
    return _apiClient.delete<Map<String, dynamic>>(
      'api/properties/$propertyId',
    );
  }

  @override
  Future<Map<String, dynamic>> restoreProperty(int propertyId) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/restore',
    );
  }
}
