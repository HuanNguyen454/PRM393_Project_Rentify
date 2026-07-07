import 'package:flutter_test/flutter_test.dart';
import 'package:prm393_project_rentify/features/invoices/models/payment_status.dart';

void main() {
  group('InvoicePaymentStatus', () {
    test('maps paid statuses', () {
      expect(InvoicePaymentStatus.isPaid('Paid'), isTrue);
      expect(InvoicePaymentStatus.isPaid('pending'), isFalse);
      expect(InvoicePaymentStatus.label('Paid'), 'Da thanh toan');
    });

    test('maps unpaid statuses', () {
      expect(InvoicePaymentStatus.isUnpaid('Pending'), isTrue);
      expect(InvoicePaymentStatus.isUnpaid('Overdue'), isTrue);
      expect(InvoicePaymentStatus.label('Overdue'), 'Qua han');
    });
  });
}
