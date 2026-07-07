enum PaymentStatusFilter {
  all,
  paid,
  unpaid,
  pending,
  overdue;

  String? get apiValue => this == PaymentStatusFilter.all ? null : name;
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
      'paid' => 'Da thanh toan',
      'pending' || 'unpaid' => 'Chua thanh toan',
      'overdue' => 'Qua han',
      'cancelled' || 'canceled' => 'Da huy',
      _ => 'Khong ro',
    };
  }
}
