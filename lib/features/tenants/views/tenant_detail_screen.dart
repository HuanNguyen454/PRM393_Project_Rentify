import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/tenant_models.dart';
import '../view_models/tenants_view_model.dart';

class TenantDetailScreen extends ConsumerWidget {
  const TenantDetailScreen({super.key, required this.tenantId});

  final int tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantDetailProvider(tenantId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết người thuê'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(tenantDetailProvider(tenantId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView<TenantDetail>(
        value: tenant,
        data: (detail) => RefreshIndicator(
          onRefresh: () => ref.refresh(tenantDetailProvider(tenantId).future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _TenantHeader(detail: detail),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await context.push('/app/tenants/${detail.tenantId}/edit');
                  ref.invalidate(tenantDetailProvider(detail.tenantId));
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Chỉnh sửa'),
              ),
              const SizedBox(height: 16),
              _InfoSection(detail: detail),
              const SizedBox(height: 16),
              _RoomContextSection(contexts: detail.roomContexts),
            ],
          ),
        ),
      ),
    );
  }
}

class _TenantHeader extends StatelessWidget {
  const _TenantHeader({required this.detail});

  final TenantDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryContext = detail.roomContexts.isEmpty
        ? null
        : detail.roomContexts.first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              child: Text(
                detail.fullName.isEmpty ? '?' : detail.fullName.substring(0, 1),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.fullName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    primaryContext == null
                        ? 'Chưa có phòng đang ở'
                        : '${primaryContext.propertyName} - Phòng ${primaryContext.roomName}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.detail});

  final TenantDetail detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Thông tin cá nhân'),
            const SizedBox(height: 10),
            _InfoRow(label: 'Họ tên', value: detail.fullName),
            _InfoRow(label: 'Số điện thoại', value: _display(detail.phone)),
            _InfoRow(label: 'Email', value: _display(detail.email)),
            _InfoRow(label: 'CCCD/CMND', value: _display(detail.identityNo)),
            _InfoRow(
              label: 'Ngày sinh',
              value: detail.dateOfBirth == null
                  ? 'Chưa cập nhật'
                  : _dateLabel(detail.dateOfBirth!),
            ),
            _InfoRow(
              label: 'Địa chỉ thường trú',
              value: _display(detail.permanentAddress),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomContextSection extends StatelessWidget {
  const _RoomContextSection({required this.contexts});

  final List<TenantRoomContext> contexts;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Phòng và hợp đồng'),
            const SizedBox(height: 10),
            if (contexts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text('Người thuê này chưa có phòng đang ở.'),
                ),
              )
            else
              for (final item in contexts) ...[
                _RoomContextCard(item: item),
                if (item != contexts.last) const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _RoomContextCard extends StatelessWidget {
  const _RoomContextCard({required this.item});

  final TenantRoomContext item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.propertyName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(
                label: item.isPrimary ? 'Đại diện' : 'Thành viên',
                icon: item.isPrimary
                    ? Icons.star_outline
                    : Icons.person_outline,
                color: item.isPrimary
                    ? const Color(0xFF0EA5E9)
                    : const Color(0xFF6B594E),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Phòng ${item.roomName}'),
          if (item.contractStartDate != null || item.contractEndDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${_dateLabelOrEmpty(item.contractStartDate)} - ${_dateLabelOrEmpty(item.contractEndDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.go(
                  '/app/properties/${item.propertyId}/rooms/${item.roomId}',
                ),
                icon: const Icon(Icons.meeting_room_outlined),
                label: const Text('Xem phòng'),
              ),
              if (item.contractId != null)
                OutlinedButton.icon(
                  onPressed: () =>
                      context.go('/app/contracts/${item.contractId}'),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Hợp đồng'),
                ),
            ],
          ),
        ],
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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

String _display(String? value) {
  return value == null || value.trim().isEmpty ? 'Chưa cập nhật' : value;
}

String _dateLabel(DateTime value) {
  return '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/'
      '${value.year}';
}

String _dateLabelOrEmpty(DateTime? value) {
  return value == null ? 'Chưa cập nhật' : _dateLabel(value);
}
