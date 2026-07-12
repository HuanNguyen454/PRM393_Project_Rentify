import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../invoices/repositories/invoice_repository.dart';

final paymentStatusRepositoryProvider = Provider<PaymentStatusRepository>((
  ref,
) {
  return InvoiceBackedPaymentStatusRepository(
    ref.watch(invoiceRepositoryProvider),
  );
});

abstract class PaymentStatusRepository {
  Future<List<Map<String, dynamic>>> getPaymentStatuses();
}

class InvoiceBackedPaymentStatusRepository implements PaymentStatusRepository {
  const InvoiceBackedPaymentStatusRepository(this._invoiceRepository);

  final InvoiceRepository _invoiceRepository;

  @override
  Future<List<Map<String, dynamic>>> getPaymentStatuses() async {
    final invoices = await _invoiceRepository.getInvoices();
    return invoices
        .map(
          (item) => {
            'invoiceId': item.invoiceId,
            'roomName': item.roomName,
            'propertyName': item.propertyName,
            'tenantName': item.tenantName,
            'totalAmount': item.totalAmount,
            'status': item.status,
            'dueDate': item.dueDate,
          },
        )
        .toList();
  }
}
