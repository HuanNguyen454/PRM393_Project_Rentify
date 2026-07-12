import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/invoice_models.dart';
import '../repositories/invoice_repository.dart';
import '../view_models/invoices_view_model.dart';

class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final int invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(invoiceDetailProvider(invoiceId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết hóa đơn'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(invoiceDetailProvider(invoiceId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView<InvoiceDetail>(
        value: detail,
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'HD #${data.invoiceId}',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        StatusBadge(
                          label: data.statusLabel,
                          color: switch (data.status.toLowerCase()) {
                            'paid' => const Color(0xFF10B981),
                            'overdue' => const Color(0xFFEF4444),
                            'cancelled' || 'canceled' =>
                              const Color(0xFF6B594E),
                            _ => const Color(0xFFF59E0B),
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${data.roomName} · ${data.propertyName}'),
                    const SizedBox(height: 4),
                    Text(
                      data.periodLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (data.canMarkCashPaid)
                  FilledButton.icon(
                    onPressed: () => _markCashPaid(context, ref, data),
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Thu tiền mặt'),
                  ),
                if (data.canResendEmail)
                  OutlinedButton.icon(
                    onPressed: () => _sendEmail(context, ref),
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('Gửi lại email'),
                  ),
                if (data.canCancel)
                  FilledButton.tonalIcon(
                    onPressed: () => _cancelInvoice(context, ref, data),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Hủy hóa đơn'),
                    style: FilledButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () => context.push(
                    '/app/properties/${data.propertyId}/rooms/${data.roomId}',
                  ),
                  icon: const Icon(Icons.meeting_room_outlined),
                  label: const Text('Xem phòng'),
                ),
              ],
            ),
            if (data.editBlockingReason != null &&
                data.editBlockingReason!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: const Color(0xFFFFF7ED),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(data.editBlockingReason!),
                ),
              ),
            ],
            const SizedBox(height: 14),
            GridView.extent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 72,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricTile(
                  label: 'Tổng tiền',
                  value: formatInvoiceMoney(data.totalAmount),
                  icon: Icons.payments_outlined,
                  color: const Color(0xFFD46211),
                ),
                MetricTile(
                  label: 'Hạn thanh toán',
                  value: formatInvoiceDate(data.dueDate),
                  icon: Icons.event_outlined,
                  color: const Color(0xFFF59E0B),
                ),
                MetricTile(
                  label: 'Hợp đồng',
                  value: '#${data.contractId}',
                  icon: Icons.description_outlined,
                ),
                MetricTile(
                  label: 'Số dòng',
                  value: '${data.lines.length}',
                  icon: Icons.list_alt_outlined,
                  color: const Color(0xFF0EA5E9),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Thông tin hóa đơn'),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _row('Phòng', data.roomName),
                    const Divider(height: 18),
                    _row('Tòa nhà', data.propertyName),
                    const Divider(height: 18),
                    _row('Ky', data.periodLabel),
                    const Divider(height: 18),
                    _row('Ngày tạo', formatInvoiceDate(data.createdAt)),
                    const Divider(height: 18),
                    _row('Trạng thái', data.statusLabel),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: 'Chi tiết các khoản',
              subtitle: '${data.lines.length} dòng',
            ),
            const SizedBox(height: 10),
            if (data.lines.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Chưa có dòng hóa đơn.'),
                ),
              )
            else
              for (final line in data.lines) ...[
                Card(
                  child: ListTile(
                    title: Text(line.feeTypeName),
                    subtitle: Text(
                      [
                        if (line.description != null &&
                            line.description!.isNotEmpty)
                          line.description,
                        'SL: ${line.quantity.toStringAsFixed(line.quantity == line.quantity.roundToDouble() ? 0 : 2)}',
                        'Đơn giá: ${formatInvoiceMoney(line.unitPrice)}',
                      ].join(' · '),
                    ),
                    trailing: Text(
                      formatInvoiceMoney(line.lineTotal),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFFFCFAF8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tổng cộng',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      formatInvoiceMoney(data.totalAmount),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: const TextStyle(color: Color(0xFF6B594E))),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Future<void> _markCashPaid(
    BuildContext context,
    WidgetRef ref,
    InvoiceDetail detail,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận thu tiền mặt'),
        content: Text(
          'Xác nhận đã thu ${formatInvoiceMoney(detail.totalAmount)} cho hóa đơn #${detail.invoiceId}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _runAction(
      context,
      ref,
      () => ref.read(invoiceRepositoryProvider).markCashPaid(invoiceId),
    );
  }

  Future<void> _sendEmail(BuildContext context, WidgetRef ref) async {
    await _runAction(
      context,
      ref,
      () => ref.read(invoiceRepositoryProvider).sendEmail(invoiceId),
    );
  }

  Future<void> _cancelInvoice(
    BuildContext context,
    WidgetRef ref,
    InvoiceDetail detail,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy hóa đơn'),
        content: Text(
          'Hủy hóa đơn #${detail.invoiceId} của phòng ${detail.roomName}? '
          'Bạn có thể tạo lại sau khi sửa chỉ số điện nước.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy hóa đơn'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await _runAction(
      context,
      ref,
      () => ref.read(invoiceRepositoryProvider).cancelInvoice(invoiceId),
    );
    if (!ok || !context.mounted) return;
    context.go(
      '/app/properties/${detail.propertyId}/rooms/${detail.roomId}',
    );
  }

  Future<bool> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<InvoiceMutationResult> Function() action,
  ) async {
    try {
      final result = await action();
      ref.invalidate(invoiceDetailProvider(invoiceId));
      ref.invalidate(invoicesProvider);
      if (!context.mounted) return true;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
      return true;
    } on AppException catch (error) {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
      return false;
    } catch (error) {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
      return false;
    }
  }
}
