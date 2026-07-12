import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/invoice_models.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return ApiInvoiceRepository(ref.watch(apiClientProvider));
});

abstract class InvoiceRepository {
  Future<List<InvoiceListItem>> getInvoices({
    int? propertyId,
    String? status,
    int? month,
    int? year,
  });

  Future<List<InvoiceHistoryItem>> getHistory({
    int? propertyId,
    String? status,
    int? month,
    int? year,
  });

  Future<InvoiceDetail> getDetail(int id);

  Future<CreateInvoiceOptions> getCreateOptions({
    required int roomId,
    int? periodMonth,
  });

  Future<InvoiceMutationResult> createInvoice(CreateInvoiceRequest data);

  Future<InvoiceMutationResult> cancelInvoice(int id);

  Future<InvoiceMutationResult> markCashPaid(int id);

  Future<InvoiceMutationResult> sendEmail(int id);
}

class ApiInvoiceRepository implements InvoiceRepository {
  const ApiInvoiceRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<InvoiceListItem>> getInvoices({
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
    return response
        .whereType<Map>()
        .map((item) => InvoiceListItem.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<List<InvoiceHistoryItem>> getHistory({
    int? propertyId,
    String? status,
    int? month,
    int? year,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      'api/invoices/history',
      queryParameters: {
        'propertyId': ?propertyId,
        if (status != null && status.isNotEmpty) 'status': status,
        'month': ?month,
        'year': ?year,
      },
    );
    return response
        .whereType<Map>()
        .map((item) => InvoiceHistoryItem.fromJson(item.cast()))
        .toList();
  }

  @override
  Future<InvoiceDetail> getDetail(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/invoices/$id',
    );
    return InvoiceDetail.fromJson(response);
  }

  @override
  Future<CreateInvoiceOptions> getCreateOptions({
    required int roomId,
    int? periodMonth,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/invoices/create-options',
      queryParameters: {
        'roomId': roomId,
        'periodMonth': ?periodMonth,
      },
    );
    return CreateInvoiceOptions.fromJson(response);
  }

  @override
  Future<InvoiceMutationResult> createInvoice(CreateInvoiceRequest data) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/invoices',
      data: data.toJson(),
    );
    return InvoiceMutationResult.fromJson(response);
  }

  @override
  Future<InvoiceMutationResult> cancelInvoice(int id) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/invoices/$id/cancel',
    );
    return InvoiceMutationResult.fromJson(response);
  }

  @override
  Future<InvoiceMutationResult> markCashPaid(int id) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/invoices/$id/payments/cash',
    );
    return InvoiceMutationResult.fromJson(response);
  }

  @override
  Future<InvoiceMutationResult> sendEmail(int id) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      'api/invoices/$id/send-email',
    );
    return InvoiceMutationResult.fromJson(response);
  }
}
