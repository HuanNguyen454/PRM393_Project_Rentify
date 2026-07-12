import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../properties/view_models/properties_view_model.dart';
import '../models/invoice_models.dart';
import '../models/payment_status.dart';
import '../view_models/invoices_view_model.dart';
import '../widgets/invoice_list_card.dart';

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(invoiceListQueryProvider);
    final invoices = ref.watch(invoicesProvider);
    final properties = ref.watch(propertiesProvider);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý hóa đơn'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/app/invoices/history'),
            icon: const Icon(Icons.history),
            label: const Text('Lịch sử'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(invoicesProvider.future),
        child: AsyncValueView<List<InvoiceListItem>>(
          value: invoices,
          data: (items) {
            final filtered = _filtered(items);
            final unpaidCount = items.where((item) => item.isUnpaid).length;
            final paidCount = items.where((item) => item.isPaid).length;
            final totalUnpaid = items
                .where((item) => item.isUnpaid)
                .fold<double>(0, (sum, item) => sum + item.totalAmount);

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
                      label: 'Kết quả',
                      value: '${items.length}',
                      icon: Icons.receipt_long_outlined,
                    ),
                    MetricTile(
                      label: 'Chưa thu',
                      value: '$unpaidCount',
                      icon: Icons.schedule_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                    MetricTile(
                      label: 'Đã thu',
                      value: '$paidCount',
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF10B981),
                    ),
                    MetricTile(
                      label: 'Tổng chưa thu',
                      value: formatInvoiceMoney(totalUnpaid),
                      icon: Icons.payments_outlined,
                      color: const Color(0xFFD46211),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Tìm theo phòng, tòa nhà, khách thuê',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                properties.when(
                  data: (data) {
                    return DropdownButtonFormField<int?>(
                      key: ValueKey(query.propertyId),
                      initialValue: query.propertyId,
                      decoration: const InputDecoration(
                        labelText: 'Tòa nhà',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Tất cả tòa nhà'),
                        ),
                        for (final property in data.properties)
                          DropdownMenuItem<int?>(
                            value: property.propertyId,
                            child: Text(property.name),
                          ),
                      ],
                      onChanged: (value) {
                        ref
                            .read(invoiceListQueryProvider.notifier)
                            .setPropertyId(value);
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey('month-${query.month}'),
                        initialValue: query.month,
                        decoration: const InputDecoration(labelText: 'Tháng'),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Tất cả'),
                          ),
                          for (var month = 1; month <= 12; month++)
                            DropdownMenuItem<int?>(
                              value: month,
                              child: Text('Tháng $month'),
                            ),
                        ],
                        onChanged: (month) {
                          ref
                              .read(invoiceListQueryProvider.notifier)
                              .setPeriod(
                                month: month,
                                year: month == null
                                    ? null
                                    : (query.year ?? now.year),
                              );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey('year-${query.year}'),
                        initialValue: query.year,
                        decoration: const InputDecoration(labelText: 'Năm'),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Tất cả'),
                          ),
                          for (var year = now.year; year >= now.year - 3; year--)
                            DropdownMenuItem<int?>(
                              value: year,
                              child: Text('$year'),
                            ),
                        ],
                        onChanged: (year) {
                          ref
                              .read(invoiceListQueryProvider.notifier)
                              .setPeriod(
                                month: year == null
                                    ? null
                                    : (query.month ?? now.month),
                                year: year,
                              );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<PaymentStatusFilter>(
                    segments: const [
                      ButtonSegment(
                        value: PaymentStatusFilter.unpaid,
                        label: Text('Chưa thu'),
                      ),
                      ButtonSegment(
                        value: PaymentStatusFilter.paid,
                        label: Text('Đã thu'),
                      ),
                      ButtonSegment(
                        value: PaymentStatusFilter.overdue,
                        label: Text('Quá hạn'),
                      ),
                      ButtonSegment(
                        value: PaymentStatusFilter.cancelled,
                        label: Text('Đã hủy'),
                      ),
                      ButtonSegment(
                        value: PaymentStatusFilter.all,
                        label: Text('Tất cả'),
                      ),
                    ],
                    selected: {query.filter},
                    onSelectionChanged: (value) {
                      ref
                          .read(invoiceListQueryProvider.notifier)
                          .setFilter(value.first);
                    },
                  ),
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Danh sách hóa đơn',
                  subtitle: '${filtered.length} kết quả',
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(
                      child: Text(
                        'Không có hóa đơn nào. Tạo hóa đơn từ màn chi tiết phòng.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  for (final item in filtered) ...[
                    InvoiceListCard(
                      item: item,
                      onOpen: () =>
                          context.push('/app/invoices/${item.invoiceId}'),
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

  List<InvoiceListItem> _filtered(List<InvoiceListItem> items) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) {
      return item.roomName.toLowerCase().contains(query) ||
          item.propertyName.toLowerCase().contains(query) ||
          (item.tenantName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }
}
