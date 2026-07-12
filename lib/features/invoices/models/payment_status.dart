enum PaymentStatusFilter {
  all,
  unpaid,
  paid,
  cancelled,
  overdue;

  String? get apiValue => switch (this) {
    PaymentStatusFilter.all => null,
    PaymentStatusFilter.unpaid => 'unpaid',
    PaymentStatusFilter.paid => 'paid',
    PaymentStatusFilter.cancelled => 'cancelled',
    PaymentStatusFilter.overdue => 'overdue',
  };
}

class InvoicePaymentStatus {
  const InvoicePaymentStatus._();

  static bool isPaid(String? status) {
    return status?.toLowerCase() == 'paid';
  }

  static bool isUnpaid(String? status) {
    final normalized = status?.toLowerCase();
    return normalized == 'unpaid' ||
        normalized == 'pending' ||
        normalized == 'overdue';
  }

  static String label(String? status) {
    final normalized = status?.toLowerCase();
    return switch (normalized) {
      'paid' => 'Đã thanh toán',
      'pending' || 'unpaid' => 'Chưa thanh toán',
      'overdue' => 'Quá hạn',
      'cancelled' || 'canceled' => 'Đã hủy',
      'draft' => 'Nháp',
      _ => status?.isNotEmpty == true ? status! : 'Không rõ',
    };
  }
}
