import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/invoice_models.dart';
import '../view_models/invoices_view_model.dart';

class InvoiceHistoryScreen extends ConsumerWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final query = InvoiceHistoryQuery(month: now.month, year: now.year);
    final history = ref.watch(invoiceHistoryProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử hóa đơn')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(invoiceHistoryProvider(query).future),
        child: AsyncValueView<List<InvoiceHistoryItem>>(
          value: history,
          data: (items) {
            final paid = items
                .where((item) => item.invoiceStatus.toLowerCase() == 'paid')
                .length;
            final unpaid = items
                .where(
                  (item) =>
                      item.invoiceStatus.toLowerCase() == 'pending' ||
                      item.invoiceStatus.toLowerCase() == 'overdue',
                )
                .length;
            final paidTotal = items.fold<double>(
              0,
              (sum, item) => sum + (item.paidAmount ?? 0),
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.extent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 72,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    MetricTile(
                      label: 'Tổng HĐ',
                      value: '${items.length}',
                      icon: Icons.receipt_long_outlined,
                    ),
                    MetricTile(
                      label: 'Đã thu',
                      value: '$paid',
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF10B981),
                    ),
                    MetricTile(
                      label: 'Chưa thu',
                      value: '$unpaid',
                      icon: Icons.schedule_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                    MetricTile(
                      label: 'Tổng đã thu',
                      value: formatInvoiceMoney(paidTotal),
                      icon: Icons.payments_outlined,
                      color: const Color(0xFFD46211),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Giao dịch tháng ${now.month}/${now.year}',
                  subtitle: '${items.length} hóa đơn',
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: Text('Chưa có lịch sử hóa đơn.')),
                  )
                else
                  for (final item in items) ...[
                    Card(
                      child: InkWell(
                        onTap: () =>
                            context.push('/app/invoices/${item.invoiceId}'),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.roomName} · ${item.propertyName}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(label: item.statusLabel),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(item.tenantName),
                              if (item.tenantPhone != null) ...[
                                const SizedBox(height: 2),
                                Text(item.tenantPhone!),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                '${item.periodLabel} · Tao: ${formatInvoiceDate(item.invoiceCreatedAt)}',
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatInvoiceMoney(item.totalAmount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (item.paidAmount != null)
                                    Text(
                                      'Đã TT: ${formatInvoiceMoney(item.paidAmount!)}',
                                      style: const TextStyle(
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}
