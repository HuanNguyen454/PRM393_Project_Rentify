import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/property_models.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return ApiPropertyRepository(ref.watch(apiClientProvider));
});

abstract class PropertyRepository {
  Future<PropertyManagementResponse> getProperties();
  Future<PropertyCard> createProperty(PropertyRequest request);
  Future<PropertyCard> updateProperty(int propertyId, PropertyRequest request);
  Future<Map<String, dynamic>> deleteProperty(int propertyId);
  Future<Map<String, dynamic>> restoreProperty(int propertyId);
  Future<List<PropertyFeeSetting>> getFeeSettings(int propertyId);
  Future<PropertyFeeSetting> addFeeSetting(
    int propertyId,
    PropertyFeeSettingRequest request,
  );
  Future<PropertyFeeSetting> updateFeeSetting(
    int propertyId,
    int feeSettingId,
    PropertyFeeSettingRequest request,
  );
  Future<Map<String, dynamic>> deleteFeeSetting(
    int propertyId,
    int feeSettingId,
  );
}

class ApiPropertyRepository implements PropertyRepository {
  const ApiPropertyRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<PropertyManagementResponse> getProperties() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/properties',
    );
    return PropertyManagementResponse.fromJson(response);
  }

  @override
  Future<PropertyCard> createProperty(PropertyRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/properties',
      data: request.toJson(),
    );
    return PropertyCard.fromJson(response);
  }

  @override
  Future<PropertyCard> updateProperty(
    int propertyId,
    PropertyRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId',
      data: request.toJson(),
    );
    return PropertyCard.fromJson(response);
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

  @override
  Future<List<PropertyFeeSetting>> getFeeSettings(int propertyId) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/properties/$propertyId/fee-settings',
    );
    return response
        .whereType<Map>()
        .map((item) => PropertyFeeSetting.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<PropertyFeeSetting> addFeeSetting(
    int propertyId,
    PropertyFeeSettingRequest request,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/properties/$propertyId/fee-settings',
      data: request.toJson(),
    );
    return PropertyFeeSetting.fromJson(response);
  }

  @override
  Future<PropertyFeeSetting> updateFeeSetting(
    int propertyId,
    int feeSettingId,
    PropertyFeeSettingRequest request,
  ) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      'api/properties/$propertyId/fee-settings/$feeSettingId',
      data: request.toJson(),
    );
    return PropertyFeeSetting.fromJson(response);
  }

  @override
  Future<Map<String, dynamic>> deleteFeeSetting(
    int propertyId,
    int feeSettingId,
  ) {
    return _apiClient.delete<Map<String, dynamic>>(
      'api/properties/$propertyId/fee-settings/$feeSettingId',
    );
  }
}
