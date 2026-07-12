import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/contract_models.dart';

final contractRepositoryProvider = Provider<ContractRepository>((ref) {
  return ApiContractRepository(ref.watch(apiClientProvider));
});

abstract class ContractRepository {
  Future<List<ContractListItem>> getContracts({
    int? propertyId,
    String? status,
    bool expiringOnly = false,
  });

  Future<List<ContractListItem>> getHistory({
    int? propertyId,
    int? roomId,
    int? tenantId,
    String? status,
  });

  Future<ContractDetail> getDetail(int id);
  Future<ContractMutationResult> endContract(int id);
  Future<ContractMutationResult> renewContract(
    int id,
    RenewContractRequest data,
  );
}

class ApiContractRepository implements ContractRepository {
  const ApiContractRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ContractListItem>> getContracts({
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
  Future<List<ContractListItem>> getHistory({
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
  Future<ContractDetail> getDetail(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/contracts/$id',
    );
    return ContractDetail.fromJson(response);
  }

  @override
  Future<ContractMutationResult> endContract(int id) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/contracts/$id/end',
    );
    return ContractMutationResult.fromJson(response);
  }

  @override
  Future<ContractMutationResult> renewContract(
    int id,
    RenewContractRequest data,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/contracts/$id/renew',
      data: data.toJson(),
    );
    return ContractMutationResult.fromJson(response);
  }

  List<ContractListItem> _asList(List<dynamic> response) {
    return response
        .whereType<Map>()
        .map((item) => ContractListItem.fromJson(item.cast<String, dynamic>()))
        .toList();
  }
}
