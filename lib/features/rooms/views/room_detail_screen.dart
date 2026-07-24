import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_selector/file_selector.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../properties/view_models/properties_view_model.dart';
import '../models/room_models.dart';
import '../repositories/room_repository.dart';
import '../view_models/deleted_rooms_view_model.dart';
import '../view_models/rooms_view_model.dart';

class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({
    super.key,
    required this.propertyId,
    required this.roomId,
  });

  final int propertyId;
  final int roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerKey = (propertyId: propertyId, roomId: roomId);
    final room = ref.watch(roomDetailProvider(providerKey));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết phòng'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(roomDetailProvider(providerKey)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView<RoomDetail>(
        value: room,
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _RoomHeader(detail: data),
            const SizedBox(height: 14),
            _ActionPanel(
              detail: data,
              onEdit: () => _editRoom(context, ref, data),
              onMaintenance: () => data.isMaintenance
                  ? _endMaintenance(context, ref)
                  : _setMaintenance(context, ref),
              onRent: data.hasTenants ? null : () => _rentRoom(context, ref),
              onCancelRental: data.hasTenants
                  ? () => _cancelRental(context, ref, data)
                  : null,
              onDelete: () => _deleteRoom(context, ref, data),
              onRestore: () => _restoreRoom(context, ref),
            ),
            const SizedBox(height: 14),
            _Metrics(detail: data),
            const SizedBox(height: 18),
            _RentalSection(
              detail: data,
              onOpenInvoice: data.currentInvoiceId == null
                  ? null
                  : () =>
                        context.push('/app/invoices/${data.currentInvoiceId}'),
              onCreateInvoice: !data.canCreateInvoice
                  ? null
                  : () => context.push(
                      '/app/invoices/create?roomId=$roomId&periodMonth=${data.billingPeriodMonth}',
                    ),
            ),
            const SizedBox(height: 18),
            _MeterSection(
              detail: data,
              onUpdate: () => _updateMeterReading(context, ref, data),
            ),
            const SizedBox(height: 18),
            _TenantSection(tenants: data.tenants),
            const SizedBox(height: 18),
            _FeeSection(
              detail: data,
              onAdd: () => _upsertRoomFee(context, ref, data),
              onEdit: (fee) => _upsertRoomFee(context, ref, data, fee: fee),
              onDelete: (fee) => _deleteRoomFee(context, ref, fee),
            ),
            const SizedBox(height: 18),
            _FurnitureSection(
              furnitures: data.furnitures,
              onAdd: () => _openFurniture(context, ref),
              onEdit: (furniture) =>
                  _openFurniture(context, ref, furniture: furniture),
              onDelete: (furniture) =>
                  _deleteFurniture(context, ref, furniture),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editRoom(
    BuildContext context,
    WidgetRef ref,
    RoomDetail detail,
  ) async {
    final request = await showDialog<RoomRequest>(
      context: context,
      builder: (_) => _RoomEditDialog(detail: detail),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .updateRoom(propertyId, roomId, request),
    );
    _refresh(ref);
  }

  Future<void> _updateMeterReading(
    BuildContext context,
    WidgetRef ref,
    RoomDetail detail,
  ) async {
    final request = await showDialog<RoomMeterReadingRequest>(
      context: context,
      builder: (_) => _MeterReadingDialog(detail: detail),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .updateMeterReading(propertyId, roomId, request),
    );
    _refresh(ref);
  }

  Future<void> _upsertRoomFee(
    BuildContext context,
    WidgetRef ref,
    RoomDetail detail, {
    RoomFee? fee,
  }) async {
    final request = await showDialog<RoomFeeSettingRequest>(
      context: context,
      builder: (_) => _RoomFeeDialog(detail: detail, fee: fee),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .upsertRoomFeeSetting(propertyId, roomId, request),
    );
    _refresh(ref);
  }

  Future<void> _deleteRoomFee(
    BuildContext context,
    WidgetRef ref,
    RoomFee fee,
  ) async {
    final confirmed = await _confirm(context, 'Xóa phi ${fee.feeTypeName}?');
    if (!confirmed || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .deleteRoomFeeSetting(propertyId, roomId, fee.feeSettingId),
    );
    _refresh(ref);
  }

  Future<void> _openFurniture(
    BuildContext context,
    WidgetRef ref, {
    RoomFurniture? furniture,
  }) async {
    final request = await showDialog<RoomFurnitureRequest>(
      context: context,
      builder: (_) => _FurnitureDialog(furniture: furniture),
    );
    if (request == null || !context.mounted) return;
    await _runAction(context, () {
      final repository = ref.read(roomRepositoryProvider);
      if (furniture == null) {
        return repository.createRoomFurniture(propertyId, roomId, request);
      }
      return repository.updateRoomFurniture(
        propertyId,
        roomId,
        furniture.roomFurnitureId,
        request,
      );
    });
    _refresh(ref);
  }

  Future<void> _deleteFurniture(
    BuildContext context,
    WidgetRef ref,
    RoomFurniture furniture,
  ) async {
    final confirmed = await _confirm(context, 'Xóa ${furniture.name}?');
    if (!confirmed || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .deleteRoomFurniture(propertyId, roomId, furniture.roomFurnitureId),
    );
    _refresh(ref);
  }

  Future<void> _rentRoom(BuildContext context, WidgetRef ref) async {
    final request = await showDialog<RentRoomRequest>(
      context: context,
      builder: (_) => const _RentRoomDialog(),
    );
    if (request == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .rentRoom(propertyId, roomId, request),
    );
    _refresh(ref);
  }

  Future<void> _cancelRental(
    BuildContext context,
    WidgetRef ref,
    RoomDetail detail,
  ) async {
    final primary = _primaryTenant(detail);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _CancelRentalDialog(defaultName: primary?.fullName ?? ''),
    );
    if (name == null || !context.mounted) return;
    await _runAction(
      context,
      () => ref
          .read(roomRepositoryProvider)
          .cancelRental(
            propertyId,
            roomId,
            CancelRoomRentalRequest(confirmationTenantName: name),
          ),
    );
    _refresh(ref);
  }

  Future<void> _setMaintenance(BuildContext context, WidgetRef ref) async {
    await _runAction(
      context,
      () => ref.read(roomRepositoryProvider).setMaintenance(propertyId, roomId),
    );
    _refresh(ref);
  }

  Future<void> _endMaintenance(BuildContext context, WidgetRef ref) async {
    await _runAction(
      context,
      () => ref.read(roomRepositoryProvider).endMaintenance(propertyId, roomId),
    );
    _refresh(ref);
  }

  Future<void> _deleteRoom(
    BuildContext context,
    WidgetRef ref,
    RoomDetail detail,
  ) async {
    final confirmed = await _confirm(context, 'Xóa phòng?');
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(roomRepositoryProvider).deleteRoom(propertyId, roomId);
      rememberDeletedRoom(ref, propertyId, detail.toDeletedRoomCard());
      ref.invalidate(
        roomDetailProvider((propertyId: propertyId, roomId: roomId)),
      );
      ref.invalidate(roomsProvider(propertyId));
      ref.invalidate(propertyRoomsProvider(propertyId));
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã xóa phòng.')));
      context.go('/app/properties/$propertyId');
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _restoreRoom(BuildContext context, WidgetRef ref) async {
    await _runAction(
      context,
      () => ref.read(roomRepositoryProvider).restoreRoom(propertyId, roomId),
    );
    forgetDeletedRoom(ref, propertyId, roomId);
    _refresh(ref);
  }

  RoomTenant? _primaryTenant(RoomDetail detail) {
    for (final tenant in detail.tenants) {
      if (tenant.isPrimary) return tenant;
    }
    return detail.tenants.isEmpty ? null : detail.tenants.first;
  }

  void _refresh(WidgetRef ref) {
    ref.invalidate(
      roomDetailProvider((propertyId: propertyId, roomId: roomId)),
    );
    ref.invalidate(roomsProvider(propertyId));
    ref.invalidate(propertyRoomsProvider(propertyId));
  }

  Future<bool> _confirm(BuildContext context, String title) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Đồng ý'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _runAction(
    BuildContext context,
    Future<Object?> Function() action,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Thao tác thành công')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.detail});

  final RoomDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.meeting_room_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.roomName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(detail.propertyName),
                ],
              ),
            ),
            StatusBadge(label: detail.status),
          ],
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.detail,
    required this.onEdit,
    required this.onMaintenance,
    required this.onDelete,
    required this.onRestore,
    this.onRent,
    this.onCancelRental,
  });

  final RoomDetail detail;
  final VoidCallback onEdit;
  final VoidCallback onMaintenance;
  final VoidCallback? onRent;
  final VoidCallback? onCancelRental;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    if (detail.isDeleted) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: onRestore,
            icon: const Icon(Icons.restore_outlined),
            label: const Text('Khôi phục'),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Sửa'),
        ),
        OutlinedButton.icon(
          onPressed: onMaintenance,
          icon: const Icon(Icons.build_outlined),
          label: Text(detail.isMaintenance ? 'Hết bảo trì' : 'Bảo trì'),
        ),
        OutlinedButton.icon(
          onPressed: onRent,
          icon: const Icon(Icons.person_add_alt_outlined),
          label: const Text('Cho thuê'),
        ),
        OutlinedButton.icon(
          onPressed: onCancelRental,
          icon: const Icon(Icons.logout_outlined),
          label: const Text('Hủy thuê'),
        ),
        OutlinedButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Xóa'),
        ),
        if (detail.isDeleted)
          OutlinedButton.icon(
            onPressed: onRestore,
            icon: const Icon(Icons.restore_outlined),
            label: const Text('Khôi phục'),
          ),
      ],
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.detail});

  final RoomDetail detail;

  @override
  Widget build(BuildContext context) {
    return GridView.extent(
      maxCrossAxisExtent: 260,
      mainAxisExtent: 72,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        MetricTile(
          label: 'Giá thuê',
          value: detail.rentPrice.toStringAsFixed(0),
          icon: Icons.payments_outlined,
        ),
        MetricTile(
          label: 'Số người',
          value: '${detail.tenants.length}/${detail.maxOccupants}',
          icon: Icons.people_outline,
          color: const Color(0xFF10B981),
        ),
        MetricTile(
          label: 'Điện dùng',
          value: '${detail.electricUsage}',
          icon: Icons.bolt_outlined,
          color: const Color(0xFFF59E0B),
        ),
        MetricTile(
          label: 'Nước dùng',
          value: '${detail.waterUsage}',
          icon: Icons.water_drop_outlined,
          color: const Color(0xFF0EA5E9),
        ),
      ],
    );
  }
}

class _RentalSection extends StatelessWidget {
  const _RentalSection({
    required this.detail,
    this.onOpenInvoice,
    this.onCreateInvoice,
  });

  final RoomDetail detail;
  final VoidCallback? onOpenInvoice;
  final VoidCallback? onCreateInvoice;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Thông tin thuê',
              subtitle: 'Hợp đồng, tiền cọc và hóa đơn hiện tại',
            ),
            const SizedBox(height: 10),
            _InfoRow(
              label: 'Hợp đồng',
              value: detail.contractId?.toString() ?? 'Chưa có',
            ),
            _InfoRow(
              label: 'Thời hạn',
              value: detail.contractStartDate == null
                  ? 'Chưa có'
                  : '${detail.contractStartDate} - ${detail.contractEndDate ?? ''}',
            ),
            _InfoRow(
              label: 'Tiền cọc',
              value: detail.depositAmount?.toStringAsFixed(0) ?? '0',
            ),
            _InfoRow(
              label: 'Kỳ tính tiền',
              value: '${detail.billingPeriodMonth}',
            ),
            _InfoRow(
              label: 'Hóa đơn hiện tại',
              value: detail.currentInvoiceId == null
                  ? 'Chưa có'
                  : '#${detail.currentInvoiceId} - ${detail.currentInvoiceStatus ?? ''}',
            ),
            if (onOpenInvoice != null || onCreateInvoice != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onOpenInvoice != null)
                    OutlinedButton.icon(
                      onPressed: onOpenInvoice,
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Xem hóa đơn'),
                    ),
                  if (onCreateInvoice != null)
                    FilledButton.icon(
                      onPressed: onCreateInvoice,
                      icon: const Icon(Icons.add),
                      label: const Text('Tạo hóa đơn'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MeterSection extends StatelessWidget {
  const _MeterSection({required this.detail, required this.onUpdate});

  final RoomDetail detail;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Chỉ số điện nước',
              subtitle: detail.billingPeriodMonth == 0
                  ? 'Chưa có kỳ tính tiền'
                  : 'Ky ${detail.billingPeriodMonth}',
              action: OutlinedButton.icon(
                onPressed: onUpdate,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Cập nhật'),
              ),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              label: 'Dien hien tai',
              value:
                  '${detail.currentElectricOld} -> ${detail.currentElectricNew} (${detail.electricUsage})',
            ),
            _InfoRow(
              label: 'Nuoc hien tai',
              value:
                  '${detail.currentWaterOld} -> ${detail.currentWaterNew} (${detail.waterUsage})',
            ),
            _InfoRow(
              label: 'Điện tính tiền',
              value:
                  '${detail.billingElectricOld} -> ${detail.billingElectricNew} (${detail.billingElectricUsage})',
            ),
            _InfoRow(
              label: 'Nước tính tiền',
              value:
                  '${detail.billingWaterOld} -> ${detail.billingWaterNew} (${detail.billingWaterUsage})',
            ),
            _InfoRow(
              label: 'Hạn thanh toán',
              value: detail.billingDueDate ?? 'Chưa có',
            ),
          ],
        ),
      ),
    );
  }
}

class _TenantSection extends StatelessWidget {
  const _TenantSection({required this.tenants});

  final List<RoomTenant> tenants;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Khách thuê',
              subtitle: tenants.isEmpty
                  ? 'Phòng chưa có khách thuê'
                  : '${tenants.length} người dang o',
            ),
            const SizedBox(height: 10),
            if (tenants.isEmpty)
              const Text('Dùng nút Cho thuê để tạo khách thuê cho phòng.')
            else
              for (final tenant in tenants) ...[
                _TenantCard(
                  tenant: tenant,
                  onTap: tenant.tenantId <= 0
                      ? null
                      : () => context.push(
                          '/app/tenants/${tenant.tenantId}/edit',
                        ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _TenantCard extends StatelessWidget {
  const _TenantCard({required this.tenant, required this.onTap});

  final RoomTenant tenant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              child: Text(
                tenant.fullName.isEmpty ? '?' : tenant.fullName.substring(0, 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tenant.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (tenant.phone != null) tenant.phone,
                      if (tenant.email != null) tenant.email,
                    ].join(' - '),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: tenant.isPrimary ? 'Đại diện' : 'Thành viên',
              icon: tenant.isPrimary
                  ? Icons.star_outline
                  : Icons.person_outline,
              color: tenant.isPrimary
                  ? const Color(0xFF0EA5E9)
                  : const Color(0xFF6B594E),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.edit_outlined, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeeSection extends StatelessWidget {
  const _FeeSection({
    required this.detail,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomDetail detail;
  final VoidCallback onAdd;
  final void Function(RoomFee fee) onEdit;
  final void Function(RoomFee fee) onDelete;

  @override
  Widget build(BuildContext context) {
    final roomFees = detail.effectiveFees
        .where((fee) => detail.roomFeeTypeIds.contains(fee.feeTypeId))
        .toList();
    final inheritedFees = detail.effectiveFees
        .where((fee) => !detail.roomFeeTypeIds.contains(fee.feeTypeId))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Phí riêng phòng',
              subtitle: roomFees.isEmpty
                  ? 'Đang kế thừa phí từ khu trọ'
                  : '${roomFees.length} phi ghi de',
              action: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Phí'),
              ),
            ),
            const SizedBox(height: 10),
            if (roomFees.isEmpty)
              const Text('Chưa có phí riêng. Phòng đang lấy cấu hình khu trọ.')
            else
              for (final fee in roomFees)
                _FeeTile(
                  fee: fee,
                  trailingLabel: _feeAmountLabel(fee),
                  onEdit: () => onEdit(fee),
                  onDelete: () => onDelete(fee),
                ),
            if (inheritedFees.isNotEmpty) ...[
              const SizedBox(height: 14),
              const SectionHeader(
                title: 'Phí kế thừa từ khu trọ',
                subtitle: 'Có thể ghi đè riêng cho phòng này',
              ),
              const SizedBox(height: 8),
              for (final fee in inheritedFees)
                _FeeTile(
                  fee: fee,
                  trailingLabel: _feeAmountLabel(fee),
                  onEdit: () => onEdit(fee),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _feeAmountLabel(RoomFee fee) {
    final amount = fee.calculationMethod == 'meter'
        ? fee.unitPrice
        : fee.baseAmount;
    return '${amount.toStringAsFixed(0)} VND';
  }
}

class _FeeTile extends StatelessWidget {
  const _FeeTile({
    required this.fee,
    required this.trailingLabel,
    required this.onEdit,
    this.onDelete,
  });

  final RoomFee fee;
  final String trailingLabel;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(fee.feeTypeName),
      subtitle: Text(_calculationLabel(fee.calculationMethod)),
      trailing: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(trailingLabel),
          IconButton(
            tooltip: onDelete == null ? 'Ghi đè' : 'Sửa',
            onPressed: onEdit,
            icon: Icon(
              onDelete == null ? Icons.edit_note_outlined : Icons.edit_outlined,
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Xóa',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
    );
  }

  String _calculationLabel(String value) {
    return switch (value) {
      'meter' => 'Theo chỉ số đồng hồ',
      'per_person' => 'Theo đầu người',
      'per_room' => 'Theo phòng',
      'fixed' => 'Cố định',
      _ => value,
    };
  }
}

class _FurnitureSection extends StatelessWidget {
  const _FurnitureSection({
    required this.furnitures,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<RoomFurniture> furnitures;
  final VoidCallback onAdd;
  final void Function(RoomFurniture furniture) onEdit;
  final void Function(RoomFurniture furniture) onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Nội thất',
              subtitle: furnitures.isEmpty
                  ? 'Chưa có nội thất'
                  : '${furnitures.length} mục',
              action: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Nội thất'),
              ),
            ),
            const SizedBox(height: 10),
            if (furnitures.isEmpty)
              const Text('Chưa có nội thất trong phòng.')
            else
              for (final furniture in furnitures)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: furniture.images.isEmpty
                      ? const Icon(Icons.chair_outlined)
                      : const Icon(Icons.image_outlined),
                  title: Text(furniture.name),
                  subtitle: Text(
                    'Số lượng: ${furniture.quantity} - ${furniture.status}',
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Sửa',
                        onPressed: () => onEdit(furniture),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Xóa',
                        onPressed: () => onDelete(furniture),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomEditDialog extends StatefulWidget {
  const _RoomEditDialog({required this.detail});

  final RoomDetail detail;

  @override
  State<_RoomEditDialog> createState() => _RoomEditDialogState();
}

class _RoomEditDialogState extends State<_RoomEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _rentController;
  late final TextEditingController _maxController;
  final _imagePaths = <String>[];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.detail.roomName);
    _rentController = TextEditingController(
      text: widget.detail.rentPrice.toStringAsFixed(0),
    );
    _maxController = TextEditingController(
      text: widget.detail.maxOccupants.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rentController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sửa phòng'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tên phòng'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rentController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Giá thuê'),
              validator: _positiveNumber,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _maxController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Số người tối đa'),
              validator: _positiveInt,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.image_outlined),
              label: Text(
                _imagePaths.isEmpty
                    ? 'Thêm ảnh phòng'
                    : '${_imagePaths.length} ảnh đã chọn',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              RoomRequest(
                roomName: _nameController.text.trim(),
                rentPrice: double.parse(_rentController.text.trim()),
                maxOccupants: int.parse(_maxController.text.trim()),
                imagePaths: _imagePaths,
              ),
            );
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }

  Future<void> _pickImages() async {
    final files = await _pickImageFiles();
    if (files.isEmpty) return;
    setState(() {
      _imagePaths
        ..clear()
        ..addAll(files);
    });
  }
}

class _RentRoomDialog extends StatefulWidget {
  const _RentRoomDialog();

  @override
  State<_RentRoomDialog> createState() => _RentRoomDialogState();
}

class _RentRoomDialogState extends State<_RentRoomDialog> {
  final _formKey = GlobalKey<FormState>();
  final _depositController = TextEditingController(text: '0');
  final _electricController = TextEditingController();
  final _waterController = TextEditingController();
  final _occupants = <_OccupantControllers>[];
  int _primaryIndex = 0;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year + 1, now.month, now.day);
    _occupants.add(_OccupantControllers());
  }

  @override
  void dispose() {
    _depositController.dispose();
    _electricController.dispose();
    _waterController.dispose();
    for (final occupant in _occupants) {
      occupant.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final availableWidth = size.width - 32;
    final dialogWidth = (size.width * 0.72).clamp(360.0, 760.0);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: dialogWidth > availableWidth ? availableWidth : dialogWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.86),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cho thuê phòng',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _depositController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Tiền cọc',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: _nonNegativeNumber,
                          ),
                          const SizedBox(height: 12),
                          _ResponsiveFields(
                            children: [
                              TextFormField(
                                controller: _electricController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Chỉ số điện đầu',
                                  prefixIcon: Icon(Icons.bolt_outlined),
                                ),
                                validator: _nonNegativeIntOptional,
                              ),
                              TextFormField(
                                controller: _waterController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Chỉ số nước đầu',
                                  prefixIcon: Icon(Icons.water_drop_outlined),
                                ),
                                validator: _nonNegativeIntOptional,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _ResponsiveFields(
                            children: [
                              _DateTile(
                                title: 'Ngày bắt đầu',
                                value: _dateLabel(_startDate),
                                onTap: () => _pickDate(isStart: true),
                              ),
                              _DateTile(
                                title: 'Ngày kết thúc',
                                value: _dateLabel(_endDate),
                                onTap: () => _pickDate(isStart: false),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Divider(),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Người thuê',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _addOccupant,
                                icon: const Icon(Icons.add),
                                label: const Text('Thêm'),
                              ),
                            ],
                          ),
                          for (
                            var index = 0;
                            index < _occupants.length;
                            index++
                          )
                            _OccupantForm(
                              index: index,
                              controllers: _occupants[index],
                              isPrimary: _primaryIndex == index,
                              canRemove: _occupants.length > 1,
                              onPrimaryChanged: () =>
                                  setState(() => _primaryIndex = index),
                              onRemove: () => _removeOccupant(index),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Hủy'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _submit,
                        child: const Text('Lưu'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      RentRoomRequest(
        depositAmount: double.parse(_depositController.text.trim()),
        startDate: _startDate,
        endDate: _endDate,
        primaryIndex: _primaryIndex,
        initialElectricReading: int.tryParse(_electricController.text.trim()),
        initialWaterReading: int.tryParse(_waterController.text.trim()),
        occupants: _occupants
            .map(
              (item) => RentRoomTenantRequest(
                fullName: item.name.text.trim(),
                phone: item.phone.text.trim(),
                email: item.email.text.trim(),
                identityNo: item.identity.text.trim(),
                permanentAddress: item.address.text.trim(),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: isStart ? _startDate : _endDate,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  void _addOccupant() {
    setState(() => _occupants.add(_OccupantControllers()));
  }

  void _removeOccupant(int index) {
    setState(() {
      _occupants.removeAt(index).dispose();
      if (_primaryIndex >= _occupants.length) {
        _primaryIndex = _occupants.length - 1;
      }
    });
  }
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              for (final child in children) ...[
                child,
                if (child != children.last) const SizedBox(height: 10),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final child in children) ...[
              Expanded(child: child),
              if (child != children.last) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccupantControllers {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final identity = TextEditingController();
  final address = TextEditingController();

  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    identity.dispose();
    address.dispose();
  }
}

class _OccupantForm extends StatelessWidget {
  const _OccupantForm({
    required this.index,
    required this.controllers,
    required this.isPrimary,
    required this.canRemove,
    required this.onPrimaryChanged,
    required this.onRemove,
  });

  final int index;
  final _OccupantControllers controllers;
  final bool isPrimary;
  final bool canRemove;
  final VoidCallback onPrimaryChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text('Người ${index + 1}')),
                ChoiceChip(
                  label: const Text('Đại diện'),
                  selected: isPrimary,
                  onSelected: (_) => onPrimaryChanged(),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: 'Xóa người thuê',
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            TextFormField(
              controller: controllers.name,
              decoration: const InputDecoration(labelText: 'Họ tên'),
              validator: _required,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controllers.phone,
              keyboardType: TextInputType.phone,
              validator: _required,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controllers.email,
              keyboardType: TextInputType.emailAddress,
              validator: _required,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controllers.identity,
              validator: _required,
              decoration: const InputDecoration(labelText: 'CCCD/CMND'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controllers.address,
              validator: _required,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ thường trú',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeterReadingDialog extends StatefulWidget {
  const _MeterReadingDialog({required this.detail});

  final RoomDetail detail;

  @override
  State<_MeterReadingDialog> createState() => _MeterReadingDialogState();
}

class _MeterReadingDialogState extends State<_MeterReadingDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _periodController;
  late final TextEditingController _electricOldController;
  late final TextEditingController _electricNewController;
  late final TextEditingController _waterOldController;
  late final TextEditingController _waterNewController;

  @override
  void initState() {
    super.initState();
    _periodController = TextEditingController(
      text: widget.detail.billingPeriodMonth == 0
          ? _currentPeriod()
          : '${widget.detail.billingPeriodMonth}',
    );
    _electricOldController = TextEditingController(
      text: '${widget.detail.billingElectricOld}',
    );
    _electricNewController = TextEditingController(
      text: '${widget.detail.billingElectricNew}',
    );
    _waterOldController = TextEditingController(
      text: '${widget.detail.billingWaterOld}',
    );
    _waterNewController = TextEditingController(
      text: '${widget.detail.billingWaterNew}',
    );
  }

  @override
  void dispose() {
    _periodController.dispose();
    _electricOldController.dispose();
    _electricNewController.dispose();
    _waterOldController.dispose();
    _waterNewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AdaptiveDialog(
      title: const Text('Cập nhật chỉ số'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _periodController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kỳ YYYYMM',
                prefixIcon: Icon(Icons.calendar_month_outlined),
              ),
              validator: _periodValidator,
            ),
            const SizedBox(height: 12),
            _ResponsiveFields(
              children: [
                TextFormField(
                  controller: _electricOldController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Điện cũ',
                    prefixIcon: Icon(Icons.bolt_outlined),
                  ),
                  validator: _nonNegativeInt,
                ),
                TextFormField(
                  controller: _electricNewController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Điện mới',
                    prefixIcon: Icon(Icons.bolt),
                  ),
                  validator: _nonNegativeInt,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ResponsiveFields(
              children: [
                TextFormField(
                  controller: _waterOldController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nước cũ',
                    prefixIcon: Icon(Icons.water_drop_outlined),
                  ),
                  validator: _nonNegativeInt,
                ),
                TextFormField(
                  controller: _waterNewController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nước mới',
                    prefixIcon: Icon(Icons.water_drop),
                  ),
                  validator: _nonNegativeInt,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              RoomMeterReadingRequest(
                periodMonth: int.parse(_periodController.text.trim()),
                electricOld: int.parse(_electricOldController.text.trim()),
                electricNew: int.parse(_electricNewController.text.trim()),
                waterOld: int.parse(_waterOldController.text.trim()),
                waterNew: int.parse(_waterNewController.text.trim()),
              ),
            );
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}

class _AdaptiveDialog extends StatelessWidget {
  const _AdaptiveDialog({
    required this.title,
    required this.content,
    required this.actions,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final availableWidth = size.width - 32;
    final dialogWidth = (size.width * 0.72).clamp(360.0, 720.0);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: dialogWidth > availableWidth ? availableWidth : dialogWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.86),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  child: title,
                ),
                const SizedBox(height: 20),
                Flexible(child: SingleChildScrollView(child: content)),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (final action in actions) ...[
                      action,
                      if (action != actions.last) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoomFeeDialog extends StatefulWidget {
  const _RoomFeeDialog({required this.detail, this.fee});

  final RoomDetail detail;
  final RoomFee? fee;

  @override
  State<_RoomFeeDialog> createState() => _RoomFeeDialogState();
}

class _RoomFeeDialogState extends State<_RoomFeeDialog> {
  static const _newFeeTypeId = 0;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _baseController;
  late final List<_RoomFeeOption> _options;
  late int _selectedFeeTypeId;
  String _method = 'per_room';

  @override
  void initState() {
    super.initState();
    _options = _buildOptions();
    final fee = widget.fee;
    _selectedFeeTypeId =
        fee?.feeTypeId ??
        (_options.isNotEmpty ? _options.first.fee.feeTypeId : _newFeeTypeId);
    _nameController = TextEditingController(
      text: _selectedFeeTypeId == _newFeeTypeId ? fee?.feeTypeName : '',
    );
    _unitController = TextEditingController(
      text: widget.fee?.unitPrice.toStringAsFixed(0) ?? '0',
    );
    _baseController = TextEditingController(
      text: widget.fee?.baseAmount.toStringAsFixed(0) ?? '0',
    );
    _method = widget.fee?.calculationMethod ?? 'per_room';
    if (fee == null && _selectedFeeTypeId != _newFeeTypeId) {
      _applyOption(_selectedFeeTypeId, notify: false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _baseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNewFee = _selectedFeeTypeId == _newFeeTypeId;

    return _AdaptiveDialog(
      title: Text(
        widget.fee == null ? 'Thêm phí rieng phòng' : 'Sửa phí phòng',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedFeeTypeId,
              decoration: const InputDecoration(
                labelText: 'Loại phí',
                prefixIcon: Icon(Icons.receipt_long_outlined),
              ),
              items: [
                for (final option in _options)
                  DropdownMenuItem<int>(
                    value: option.fee.feeTypeId,
                    child: Text(option.label),
                  ),
                const DropdownMenuItem<int>(
                  value: _newFeeTypeId,
                  child: Text('Tạo phí mới'),
                ),
              ],
              onChanged: widget.fee != null
                  ? null
                  : (value) {
                      if (value == null) return;
                      _applyOption(value);
                    },
            ),
            const SizedBox(height: 12),
            if (isNewFee) ...[
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên phí mới',
                  prefixIcon: Icon(Icons.edit_note_outlined),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: const InputDecoration(
                labelText: 'Cách tính',
                prefixIcon: Icon(Icons.functions_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'per_room', child: Text('Theo phòng')),
                DropdownMenuItem(
                  value: 'per_person',
                  child: Text('Theo đầu người'),
                ),
                DropdownMenuItem(
                  value: 'meter',
                  child: Text('Theo chỉ số đồng hồ'),
                ),
                DropdownMenuItem(value: 'fixed', child: Text('Cố định')),
              ],
              onChanged: (value) {
                setState(() {
                  _method = value ?? 'per_room';
                  _normalizeAmountsForMethod();
                });
              },
            ),
            const SizedBox(height: 12),
            _ResponsiveFields(
              children: [
                TextFormField(
                  controller: _unitController,
                  keyboardType: TextInputType.number,
                  enabled: _method == 'meter',
                  decoration: const InputDecoration(
                    labelText: 'Đơn giá',
                    prefixIcon: Icon(Icons.speed_outlined),
                  ),
                  validator: _nonNegativeNumber,
                ),
                TextFormField(
                  controller: _baseController,
                  keyboardType: TextInputType.number,
                  enabled: _method != 'meter',
                  decoration: const InputDecoration(
                    labelText: 'Mức phí',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: _nonNegativeNumber,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _method == 'meter'
                    ? 'Phí theo chỉ số dùng đơn giá, mức phí sẽ gửi 0.'
                    : 'Phí theo phòng/người/cố định dùng mức phí, đơn giá sẽ gửi 0.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Lưu')),
      ],
    );
  }

  List<_RoomFeeOption> _buildOptions() {
    final seen = <int>{};
    return widget.detail.effectiveFees
        .where((fee) => seen.add(fee.feeTypeId))
        .map((fee) {
          final isRoomFee = widget.detail.roomFeeTypeIds.contains(
            fee.feeTypeId,
          );
          return _RoomFeeOption(
            fee: fee,
            label: isRoomFee
                ? '${fee.feeTypeName} (rieng phòng)'
                : '${fee.feeTypeName} (ke thua)',
          );
        })
        .toList();
  }

  void _applyOption(int feeTypeId, {bool notify = true}) {
    void update() {
      _selectedFeeTypeId = feeTypeId;
      if (feeTypeId == _newFeeTypeId) {
        _method = 'per_room';
        _unitController.text = '0';
        _baseController.text = '0';
        return;
      }

      final option = _options.firstWhere(
        (item) => item.fee.feeTypeId == feeTypeId,
      );
      _method = option.fee.calculationMethod;
      _unitController.text = option.fee.unitPrice.toStringAsFixed(0);
      _baseController.text = option.fee.baseAmount.toStringAsFixed(0);
      _normalizeAmountsForMethod();
    }

    if (notify) {
      setState(update);
    } else {
      update();
    }
  }

  void _normalizeAmountsForMethod() {
    if (_method == 'meter') {
      _baseController.text = '0';
    } else {
      _unitController.text = '0';
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final isNewFee = _selectedFeeTypeId == _newFeeTypeId;
    final isExistingRoomFee =
        widget.fee != null &&
        widget.detail.roomFeeTypeIds.contains(widget.fee!.feeTypeId);

    Navigator.pop(
      context,
      RoomFeeSettingRequest(
        feeSettingId: isExistingRoomFee ? widget.fee?.feeSettingId : null,
        feeTypeId: _selectedFeeTypeId,
        newFeeTypeName: isNewFee ? _nameController.text.trim() : null,
        calculationMethod: _method,
        unitPrice: double.parse(_unitController.text.trim()),
        baseAmount: double.parse(_baseController.text.trim()),
      ),
    );
  }
}

class _RoomFeeOption {
  const _RoomFeeOption({required this.fee, required this.label});

  final RoomFee fee;
  final String label;
}

class _FurnitureDialog extends ConsumerStatefulWidget {
  const _FurnitureDialog({this.furniture});

  final RoomFurniture? furniture;

  @override
  ConsumerState<_FurnitureDialog> createState() => _FurnitureDialogState();
}

class _FurnitureDialogState extends ConsumerState<_FurnitureDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _descriptionController = TextEditingController();
  final _imagePaths = <String>[];
  int? _catalogId;
  int? _statusId;

  @override
  void initState() {
    super.initState();
    final furniture = widget.furniture;
    if (furniture != null) {
      _nameController.text = furniture.name;
      _quantityController.text = '${furniture.quantity}';
      _descriptionController.text = furniture.description ?? '';
      _catalogId = furniture.furnitureCatalogId;
      _statusId = furniture.furnitureStatusId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statuses = ref.watch(furnitureStatusesProvider);
    final catalogs = ref.watch(furnitureCatalogsProvider);

    return _AdaptiveDialog(
      title: Text(widget.furniture == null ? 'Thêm noi that' : 'Sửa noi that'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AsyncValueView<List<FurnitureCatalogOption>>(
              value: catalogs,
              data: (items) => DropdownButtonFormField<int>(
                initialValue: _catalogId != 0 ? _catalogId : null,
                decoration: const InputDecoration(
                  labelText: 'Nội thất co san',
                  prefixIcon: Icon(Icons.chair_outlined),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: 0,
                    child: Text('Nhập tên mới'),
                  ),
                  for (final item in items)
                    DropdownMenuItem<int>(
                      value: item.furnitureCatalogId,
                      child: Text(item.name),
                    ),
                ],
                onChanged: (value) {
                  setState(() => _catalogId = value == 0 ? null : value);
                },
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              enabled: (_catalogId ?? 0) <= 0,
              decoration: const InputDecoration(
                labelText: 'Ten noi that moi',
                prefixIcon: Icon(Icons.edit_note_outlined),
              ),
              validator: (value) {
                if ((_catalogId ?? 0) > 0) return null;
                return _required(value);
              },
            ),
            const SizedBox(height: 12),
            _ResponsiveFields(
              children: [
                AsyncValueView<List<FurnitureStatusOption>>(
                  value: statuses,
                  data: (items) => DropdownButtonFormField<int>(
                    initialValue: _statusId,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái',
                      prefixIcon: Icon(Icons.verified_outlined),
                    ),
                    items: [
                      for (final item in items)
                        DropdownMenuItem<int>(
                          value: item.furnitureStatusId,
                          child: Text(item.name),
                        ),
                    ],
                    validator: (value) => value == null ? 'Bắt buộc' : null,
                    onChanged: (value) => _statusId = value,
                  ),
                ),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Số lượng',
                    prefixIcon: Icon(Icons.numbers_outlined),
                  ),
                  validator: _positiveInt,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Mô tả',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.image_outlined),
                label: Text(
                  _imagePaths.isEmpty
                      ? 'Chọn ảnh'
                      : '${_imagePaths.length} ảnh đã chọn',
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Lưu')),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      RoomFurnitureRequest(
        name: _nameController.text.trim(),
        furnitureCatalogId: _catalogId,
        quantity: int.parse(_quantityController.text.trim()),
        furnitureStatusId: _statusId ?? 0,
        description: _descriptionController.text.trim(),
        imagePaths: _imagePaths,
      ),
    );
  }

  Future<void> _pickImages() async {
    const typeGroup = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final files = await openFiles(acceptedTypeGroups: [typeGroup]);
    if (files.isEmpty) return;
    setState(() {
      _imagePaths
        ..clear()
        ..addAll(files.map((file) => file.path));
    });
  }
}

class _CancelRentalDialog extends StatefulWidget {
  const _CancelRentalDialog({required this.defaultName});

  final String defaultName;

  @override
  State<_CancelRentalDialog> createState() => _CancelRentalDialogState();
}

class _CancelRentalDialogState extends State<_CancelRentalDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.defaultName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hủy thuê phòng'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Nhập tên khách thuê để xác nhận',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Xác nhận'),
        ),
      ],
    );
  }
}

String? _required(String? value) {
  return value == null || value.trim().isEmpty ? 'Bắt buộc' : null;
}

String? _positiveNumber(String? value) {
  final parsed = double.tryParse(value?.trim() ?? '');
  return parsed == null || parsed <= 0 ? 'Nhập số lớn hơn 0' : null;
}

String? _nonNegativeNumber(String? value) {
  final parsed = double.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 0 ? 'Nhập số không âm' : null;
}

String? _nonNegativeInt(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 0 ? 'Nhập số nguyên không âm' : null;
}

String? _nonNegativeIntOptional(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = int.tryParse(value.trim());
  return parsed == null || parsed < 0 ? 'Nhập số nguyên không âm' : null;
}

String? _periodValidator(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed < 200001 || parsed > 999912
      ? 'Nhập kỳ YYYYMM hợp lệ'
      : null;
}

String? _positiveInt(String? value) {
  final parsed = int.tryParse(value?.trim() ?? '');
  return parsed == null || parsed <= 0 ? 'Nháp so nguyen lon hon 0' : null;
}

String _currentPeriod() {
  final now = DateTime.now();
  return '${now.year}${now.month.toString().padLeft(2, '0')}';
}

String _dateLabel(DateTime value) {
  return '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/'
      '${value.year}';
}

Future<List<String>> _pickImageFiles() async {
  const typeGroup = XTypeGroup(
    label: 'images',
    extensions: ['jpg', 'jpeg', 'png', 'webp'],
  );
  final files = await openFiles(acceptedTypeGroups: [typeGroup]);
  return files.map((file) => file.path).toList();
}
