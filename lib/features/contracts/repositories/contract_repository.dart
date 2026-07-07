import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final contractRepositoryProvider = Provider<ContractRepository>((ref) {
  return ApiContractRepository(ref.watch(apiClientProvider));
});

abstract class ContractRepository {
  Future<List<Map<String, dynamic>>> getContracts({
    int? propertyId,
    String? status,
    bool expiringOnly = false,
  });

  Future<List<Map<String, dynamic>>> getHistory({
    int? propertyId,
    int? roomId,
    int? tenantId,
    String? status,
  });

  Future<Map<String, dynamic>> getDetail(int id);
  Future<Map<String, dynamic>> createContract(Map<String, dynamic> data);
  Future<Map<String, dynamic>> endContract(int id);
  Future<Map<String, dynamic>> renewContract(int id, Map<String, dynamic> data);
}

class ApiContractRepository implements ContractRepository {
  const ApiContractRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<Map<String, dynamic>>> getContracts({
    int? propertyId,
    String? status,
    bool expiringOnly = false,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/contracts',
      queryParameters: {
        'propertyId': ?propertyId,
        if (status != null && status.isNotEmpty) 'status': status,
        'expiringOnly': expiringOnly,
      },
    );
    return _asList(response);
  }

  @override
  Future<List<Map<String, dynamic>>> getHistory({
    int? propertyId,
    int? roomId,
    int? tenantId,
    String? status,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/contracts/history',
      queryParameters: {
        'propertyId': ?propertyId,
        'roomId': ?roomId,
        'tenantId': ?tenantId,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return _asList(response);
  }

  @override
  Future<Map<String, dynamic>> getDetail(int id) {
    return _apiClient.get<Map<String, dynamic>>('api/contracts/$id');
  }

  @override
  Future<Map<String, dynamic>> createContract(Map<String, dynamic> data) {
    return _apiClient.post<Map<String, dynamic>>('api/contracts', data: data);
  }

  @override
  Future<Map<String, dynamic>> endContract(int id) {
    return _apiClient.post<Map<String, dynamic>>('api/contracts/$id/end');
  }

  @override
  Future<Map<String, dynamic>> renewContract(
    int id,
    Map<String, dynamic> data,
  ) {
    return _apiClient.post<Map<String, dynamic>>(
      'api/contracts/$id/renew',
      data: data,
    );
  }

  List<Map<String, dynamic>> _asList(List<dynamic> response) {
    return response
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
  }
}
