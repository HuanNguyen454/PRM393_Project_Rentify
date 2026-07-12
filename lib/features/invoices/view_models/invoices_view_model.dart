import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice_models.dart';
import '../models/payment_status.dart';
import '../repositories/invoice_repository.dart';

class InvoiceListQuery {
  const InvoiceListQuery({
    this.propertyId,
    this.filter = PaymentStatusFilter.unpaid,
    this.month,
    this.year,
  });

  final int? propertyId;
  final PaymentStatusFilter filter;
  final int? month;
  final int? year;

  InvoiceListQuery copyWith({
    int? propertyId,
    bool clearPropertyId = false,
    PaymentStatusFilter? filter,
    int? month,
    bool clearMonth = false,
    int? year,
    bool clearYear = false,
  }) {
    return InvoiceListQuery(
      propertyId: clearPropertyId ? null : (propertyId ?? this.propertyId),
      filter: filter ?? this.filter,
      month: clearMonth ? null : (month ?? this.month),
      year: clearYear ? null : (year ?? this.year),
    );
  }
}

class InvoiceListQueryNotifier extends Notifier<InvoiceListQuery> {
  @override
  InvoiceListQuery build() {
    final now = DateTime.now();
    return InvoiceListQuery(month: now.month, year: now.year);
  }

  void setFilter(PaymentStatusFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void setPropertyId(int? propertyId) {
    state = state.copyWith(
      propertyId: propertyId,
      clearPropertyId: propertyId == null,
    );
  }

  void setPeriod({int? month, int? year}) {
    state = state.copyWith(
      month: month,
      clearMonth: month == null,
      year: year,
      clearYear: year == null,
    );
  }
}

final invoiceListQueryProvider =
    NotifierProvider<InvoiceListQueryNotifier, InvoiceListQuery>(
      InvoiceListQueryNotifier.new,
    );

final invoicesProvider = FutureProvider<List<InvoiceListItem>>((ref) {
  final query = ref.watch(invoiceListQueryProvider);
  return ref
      .watch(invoiceRepositoryProvider)
      .getInvoices(
        propertyId: query.propertyId,
        status: query.filter.apiValue,
        month: query.month,
        year: query.year,
      );
});

class InvoiceHistoryQuery {
  const InvoiceHistoryQuery({this.propertyId, this.month, this.year});

  final int? propertyId;
  final int? month;
  final int? year;

  @override
  bool operator ==(Object other) {
    return other is InvoiceHistoryQuery &&
        other.propertyId == propertyId &&
        other.month == month &&
        other.year == year;
  }

  @override
  int get hashCode => Object.hash(propertyId, month, year);
}

final invoiceHistoryProvider =
    FutureProvider.family<List<InvoiceHistoryItem>, InvoiceHistoryQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(invoiceRepositoryProvider)
          .getHistory(
            propertyId: query.propertyId,
            month: query.month,
            year: query.year,
          );
    });

final invoiceDetailProvider = FutureProvider.family<InvoiceDetail, int>((
  ref,
  id,
) {
  return ref.watch(invoiceRepositoryProvider).getDetail(id);
});

final invoiceCreateOptionsProvider =
    FutureProvider.family<CreateInvoiceOptions, ({int roomId, int? periodMonth})>((
      ref,
      args,
    ) {
      return ref
          .watch(invoiceRepositoryProvider)
          .getCreateOptions(roomId: args.roomId, periodMonth: args.periodMonth);
    });
