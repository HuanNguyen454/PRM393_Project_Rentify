import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/contract_models.dart';
import '../repositories/contract_repository.dart';
import '../view_models/contracts_view_model.dart';
import '../widgets/contract_document_preview.dart';

class ContractDetailScreen extends ConsumerWidget {
  const ContractDetailScreen({super.key, required this.contractId});

  final int contractId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(contractDetailProvider(contractId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết hợp đồng'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(contractDetailProvider(contractId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView<ContractDetail>(
        value: detail,
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Header(detail: data),
            const SizedBox(height: 14),
            _ActionPanel(
              onHistoryRoom: () => context.push(
                '/app/contracts/history?roomId=${data.roomId}',
              ),
              onHistoryTenant: () => context.push(
                '/app/contracts/history?tenantId=${data.tenantId}',
              ),
              onRenew: data.isActive
                  ? () => context.push('/app/contracts/$contractId/renew')
                  : null,
              onEnd: data.isActive
                  ? () => _endContract(context, ref, data)
                  : null,
            ),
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
                  label: 'Tiền thuê',
                  value: formatMoney(data.rentPrice),
                  icon: Icons.payments_outlined,
                ),
                MetricTile(
                  label: 'Tiền cọc',
                  value: formatMoney(data.depositAmount),
                  icon: Icons.account_balance_wallet_outlined,
                  color: const Color(0xFFD46211),
                ),
                MetricTile(
                  label: 'Ngày thu',
                  value: 'Ngày ${data.billingDay}',
                  icon: Icons.event_outlined,
                  color: const Color(0xFF0EA5E9),
                ),
                MetricTile(
                  label: 'Người ở',
                  value: '${data.occupants.length}',
                  icon: Icons.people_outline,
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'Hợp đồng giấy',
              subtitle: 'Bản xem hợp đồng thuê phòng trọ',
            ),
            const SizedBox(height: 10),
            ContractDocumentPreview(detail: data),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Thông tin hợp đồng'),
            const SizedBox(height: 10),
            _InfoCard(
              rows: [
                _InfoRow('Phòng', data.roomName),
                _InfoRow('Tòa nhà', data.propertyName),
                _InfoRow('Địa chỉ', data.propertyAddress),
                _InfoRow(
                  'Thời hạn',
                  '${formatContractDate(data.startDate)} - ${formatContractDate(data.endDate)}',
                ),
                _InfoRow('Trạng thái', data.statusLabel),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Bên A - Chủ trọ'),
            const SizedBox(height: 10),
            _InfoCard(
              rows: [
                _InfoRow('Họ tên', data.landlordName),
                _InfoRow('SDT', data.landlordPhone ?? '-'),
                _InfoRow('CCCD', data.landlordIdentityNo ?? '-'),
                _InfoRow('Địa chỉ', data.landlordAddress ?? '-'),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Bên B - Người thuê'),
            const SizedBox(height: 10),
            _InfoCard(
              rows: [
                _InfoRow('Họ tên', data.tenantName),
                _InfoRow('SDT', data.tenantPhone ?? '-'),
                _InfoRow('CCCD', data.tenantIdentityNo ?? '-'),
                _InfoRow(
                  'Ngày sinh',
                  formatContractDate(data.tenantDateOfBirth),
                ),
                _InfoRow('Địa chỉ', data.tenantAddress ?? '-'),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: 'Người ở trong phòng',
              subtitle: '${data.occupants.length} người',
            ),
            const SizedBox(height: 10),
            if (data.occupants.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Chưa có danh sách người ở.'),
                ),
              )
            else
              for (final occupant in data.occupants) ...[
                Card(
                  child: ListTile(
                    title: Text(occupant.tenantName),
                    subtitle: Text(
                      [
                        if (occupant.tenantPhone != null) occupant.tenantPhone,
                        'Vào: ${formatContractDate(occupant.moveInDate)}',
                      ].join(' · '),
                    ),
                    trailing: StatusBadge(
                      label: occupant.isPrimary ? 'Đại diện' : 'Thành viên',
                      color: occupant.isPrimary
                          ? const Color(0xFF0EA5E9)
                          : const Color(0xFF6B594E),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 10),
            SectionHeader(
              title: 'Phí áp dụng',
              subtitle: '${data.feeSettings.length} mục',
            ),
            const SizedBox(height: 10),
            if (data.feeSettings.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Chưa có cấu hình phí.'),
                ),
              )
            else
              for (final fee in data.feeSettings) ...[
                Card(
                  child: ListTile(
                    title: Text(fee.feeTypeName),
                    subtitle: Text(fee.calculationMethod),
                    trailing: Text(
                      fee.unitPrice > 0
                          ? formatMoney(fee.unitPrice)
                          : formatMoney(fee.baseAmount),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 10),
            SectionHeader(
              title: 'Nội thất',
              subtitle: '${data.furnitures.length} món',
            ),
            const SizedBox(height: 10),
            if (data.furnitures.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Không có nội thất.'),
                ),
              )
            else
              for (final furniture in data.furnitures) ...[
                Card(
                  child: ListTile(
                    title: Text(furniture.name),
                    subtitle: Text(furniture.status),
                    trailing: Text('x${furniture.quantity}'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _endContract(
    BuildContext context,
    WidgetRef ref,
    ContractDetail detail,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kết thúc hợp đồng'),
        content: Text(
          'Kết thúc hợp đồng phòng ${detail.roomName} của ${detail.tenantName}? '
          'Phòng sẽ chuyển về trạng thái trống.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kết thúc'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final result = await ref
          .read(contractRepositoryProvider)
          .endContract(contractId);
      ref.invalidate(contractDetailProvider(contractId));
      ref.invalidate(contractsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
    } on AppException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final ContractDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = ContractStatusLabels.tone(detail.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'HD #${detail.contractId}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge(
                  label: detail.statusLabel,
                  color: Color(tone.colorValue),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${detail.roomName} · ${detail.propertyName}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              detail.tenantName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.onHistoryRoom,
    required this.onHistoryTenant,
    this.onRenew,
    this.onEnd,
  });

  final VoidCallback onHistoryRoom;
  final VoidCallback onHistoryTenant;
  final VoidCallback? onRenew;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: onHistoryRoom,
          icon: const Icon(Icons.meeting_room_outlined),
          label: const Text('Lịch sử phòng'),
        ),
        OutlinedButton.icon(
          onPressed: onHistoryTenant,
          icon: const Icon(Icons.person_outline),
          label: const Text('Lịch sử khách'),
        ),
        if (onRenew != null)
          FilledButton.tonalIcon(
            onPressed: onRenew,
            icon: const Icon(Icons.autorenew),
            label: const Text('Gia hạn'),
            style: FilledButton.styleFrom(
              foregroundColor: const Color(0xFFB45309),
              backgroundColor: const Color(0xFFFFF7ED),
            ),
          ),
        if (onEnd != null)
          FilledButton.icon(
            onPressed: onEnd,
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Kết thúc'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
          ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              _InfoRowView(row: rows[i]),
              if (i < rows.length - 1) const Divider(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;
}

class _InfoRowView extends StatelessWidget {
  const _InfoRowView({required this.row});

  final _InfoRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            row.label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            row.value.isEmpty ? '-' : row.value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
