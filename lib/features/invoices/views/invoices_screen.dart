import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../models/payment_status.dart';
import '../view_models/invoices_view_model.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(invoiceStatusFilterProvider);
    final invoices = ref.watch(invoicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quan ly hoa don')),
      body: Column(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<PaymentStatusFilter>(
              segments: const [
                ButtonSegment(
                  value: PaymentStatusFilter.all,
                  label: Text('Tat ca'),
                ),
                ButtonSegment(
                  value: PaymentStatusFilter.paid,
                  label: Text('Da thu'),
                ),
                ButtonSegment(
                  value: PaymentStatusFilter.unpaid,
                  label: Text('Chua thu'),
                ),
                ButtonSegment(
                  value: PaymentStatusFilter.overdue,
                  label: Text('Qua han'),
                ),
              ],
              selected: {filter},
              onSelectionChanged: (value) {
                ref
                    .read(invoiceStatusFilterProvider.notifier)
                    .setFilter(value.first);
              },
            ),
          ),
          Expanded(
            child: AsyncValueView<List<Map<String, dynamic>>>(
              value: invoices,
              data: (items) => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final status = item['status']?.toString();
                  return Card(
                    child: ListTile(
                      title: Text('${item['roomName'] ?? 'Phong'}'),
                      subtitle: Text('${item['propertyName'] ?? ''}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${item['totalAmount'] ?? 0}'),
                          Text(InvoicePaymentStatus.label(status)),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemCount: items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
