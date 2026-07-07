import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/payment_status.dart';
import '../repositories/invoice_repository.dart';

final invoiceStatusFilterProvider =
    NotifierProvider<InvoiceStatusFilterNotifier, PaymentStatusFilter>(
      InvoiceStatusFilterNotifier.new,
    );

class InvoiceStatusFilterNotifier extends Notifier<PaymentStatusFilter> {
  @override
  PaymentStatusFilter build() => PaymentStatusFilter.all;

  void setFilter(PaymentStatusFilter filter) {
    state = filter;
  }
}

final invoicesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  final filter = ref.watch(invoiceStatusFilterProvider);
  return ref
      .watch(invoiceRepositoryProvider)
      .getInvoices(status: filter.apiValue);
});
