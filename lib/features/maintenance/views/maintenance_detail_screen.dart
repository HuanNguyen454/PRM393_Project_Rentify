import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/maintenance_models.dart';
import '../view_models/maintenance_view_model.dart';

class MaintenanceDetailScreen extends ConsumerWidget {
  const MaintenanceDetailScreen({
    super.key,
    required this.requestId,
  });

  final int requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(
      maintenanceDetailProvider(requestId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sửa chữa'),
      ),
      body: requestAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Không thể tải chi tiết: $error'),
        ),
        data: (request) {
          if (request == null) {
            return const Center(
              child: Text('Không tìm thấy yêu cầu sửa chữa.'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await ref.refresh(
                maintenanceDetailProvider(requestId).future,
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeaderCard(request: request),
                const SizedBox(height: 16),
                _InformationCard(request: request),
                const SizedBox(height: 16),
                _DescriptionCard(request: request),
                const SizedBox(height: 16),
                _HistoryCard(history: request.history),
                const SizedBox(height: 24),
                _ActionSection(request: request),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.request,
  });

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.code,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              request.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(request.status.label),
                ),
                Chip(
                  avatar: const Icon(Icons.priority_high, size: 18),
                  label: Text(request.priority.label),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.request,
  });

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _DetailRow(
              icon: Icons.apartment_outlined,
              label: 'Tòa nhà',
              value: request.propertyName,
            ),
            const Divider(),
            _DetailRow(
              icon: Icons.meeting_room_outlined,
              label: 'Phòng',
              value: request.roomName,
            ),
            if (request.furnitureName != null) ...[
              const Divider(),
              _DetailRow(
                icon: Icons.chair_outlined,
                label: 'Nội thất',
                value: request.furnitureName!,
              ),
            ],
            if (request.tenantName != null) ...[
              const Divider(),
              _DetailRow(
                icon: Icons.person_outline,
                label: 'Người thuê',
                value: request.tenantName!,
              ),
            ],
            const Divider(),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Ngày tạo',
              value: _formatDateTime(request.createdAt),
            ),
            if (request.actualCost != null) ...[
              const Divider(),
              _DetailRow(
                icon: Icons.payments_outlined,
                label: 'Chi phí',
                value: '${request.actualCost!.toStringAsFixed(0)} VNĐ',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({
    required this.request,
  });

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mô tả sự cố',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(request.description),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.history,
  });

  final List<MaintenanceHistory> history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lịch sử xử lý',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            for (var index = 0; index < history.length; index++)
              _HistoryItem(
                history: history[index],
                isLast: index == history.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({
    required this.history,
    required this.isLast,
  });

  final MaintenanceHistory history;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.check,
                size: 14,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 54,
                color: theme.colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  history.status.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(history.description),
                const SizedBox(height: 4),
                Text(
                  _formatDateTime(history.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionSection extends ConsumerWidget {
  const _ActionSection({
    required this.request,
  });

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextStatus = _getNextStatus(request.status);

    if (nextStatus == null &&
        request.status != MaintenanceStatus.pending &&
        request.status != MaintenanceStatus.scheduled) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (nextStatus != null)
          FilledButton.icon(
            onPressed: () {
              _confirmStatusUpdate(
                context,
                ref,
                nextStatus,
              );
            },
            icon: Icon(_getNextStatusIcon(nextStatus)),
            label: Text(_getNextStatusAction(nextStatus)),
          ),
        if (request.status == MaintenanceStatus.pending ||
            request.status == MaintenanceStatus.scheduled) ...[
          if (nextStatus != null) const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              _confirmStatusUpdate(
                context,
                ref,
                MaintenanceStatus.cancelled,
              );
            },
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Hủy yêu cầu'),
          ),
        ],
      ],
    );
  }

  MaintenanceStatus? _getNextStatus(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return MaintenanceStatus.scheduled;
      case MaintenanceStatus.scheduled:
        return MaintenanceStatus.inProgress;
      case MaintenanceStatus.inProgress:
        return MaintenanceStatus.completed;
      case MaintenanceStatus.completed:
      case MaintenanceStatus.cancelled:
        return null;
    }
  }

  String _getNextStatusAction(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.scheduled:
        return 'Lên lịch xử lý';
      case MaintenanceStatus.inProgress:
        return 'Bắt đầu xử lý';
      case MaintenanceStatus.completed:
        return 'Đánh dấu hoàn thành';
      case MaintenanceStatus.pending:
        return 'Chuyển về chờ xử lý';
      case MaintenanceStatus.cancelled:
        return 'Hủy yêu cầu';
    }
  }

  IconData _getNextStatusIcon(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.scheduled:
        return Icons.event_available_outlined;
      case MaintenanceStatus.inProgress:
        return Icons.build_outlined;
      case MaintenanceStatus.completed:
        return Icons.check_circle_outline;
      case MaintenanceStatus.pending:
        return Icons.schedule;
      case MaintenanceStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  Future<void> _confirmStatusUpdate(
      BuildContext context,
      WidgetRef ref,
      MaintenanceStatus newStatus,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: Text(
            'Bạn có chắc muốn chuyển yêu cầu sang '
                '"${newStatus.label}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Không'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      final repository = ref.read(maintenanceRepositoryProvider);

      await repository.updateStatus(
        request.id,
        newStatus,
      );

      ref.invalidate(
        maintenanceDetailProvider(request.id),
      );
      ref.invalidate(maintenanceRequestsProvider);

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật trạng thái thành công.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật: $error'),
        ),
      );
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

String _formatDateTime(DateTime dateTime) {
  final day = dateTime.day.toString().padLeft(2, '0');
  final month = dateTime.month.toString().padLeft(2, '0');
  final year = dateTime.year;
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');

  return '$day/$month/$year $hour:$minute';
}