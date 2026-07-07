import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return ApiInvoiceRepository(ref.watch(apiClientProvider));
});

abstract class InvoiceRepository {
  Future<List<Map<String, dynamic>>> getInvoices({
    int? propertyId,
    String? status,
    int? month,
    int? year,
  });

  Future<List<Map<String, dynamic>>> getHistory();
  Future<Map<String, dynamic>> getDetail(int id);
  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateInvoice(int id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> cancelInvoice(int id);
}

class ApiInvoiceRepository implements InvoiceRepository {
  const ApiInvoiceRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<Map<String, dynamic>>> getInvoices({
    int? propertyId,
    String? status,
    int? month,
    int? year,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/invoices',
      queryParameters: {
        'propertyId': ?propertyId,
        if (status != null && status.isNotEmpty) 'status': status,
        'month': ?month,
        'year': ?year,
      },
    );
    return _asList(response);
  }

  @override
  Future<List<Map<String, dynamic>>> getHistory() async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/invoices/history',
    );
    return _asList(response);
  }

  @override
  Future<Map<String, dynamic>> getDetail(int id) {
    return _apiClient.get<Map<String, dynamic>>('api/invoices/$id');
  }

  @override
  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data) {
    return _apiClient.post<Map<String, dynamic>>('api/invoices', data: data);
  }

  @override
  Future<Map<String, dynamic>> updateInvoice(
    int id,
    Map<String, dynamic> data,
  ) {
    return _apiClient.put<Map<String, dynamic>>('api/invoices/$id', data: data);
  }

  @override
  Future<Map<String, dynamic>> cancelInvoice(int id) {
    return _apiClient.post<Map<String, dynamic>>('api/invoices/$id/cancel');
  }

  List<Map<String, dynamic>> _asList(List<dynamic> response) {
    return response
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
  }
}
