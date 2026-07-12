import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalized = label.toLowerCase();
    final badgeColor = color ?? _statusColor(normalized);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? _statusIcon(normalized), size: 15, color: badgeColor),
          const SizedBox(width: 5),
          Text(
            _statusLabel(label),
            style: theme.textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String normalized) {
    return switch (normalized) {
      'active' || 'occupied' || 'paid' => const Color(0xFF10B981),
      'available' || 'empty' => const Color(0xFF0EA5E9),
      'maintenance' => const Color(0xFFF59E0B),
      'expired' => const Color(0xFF6B594E),
      'deleted' || 'cancelled' || 'canceled' => const Color(0xFFEF4444),
      'pending' || 'overdue' || 'unpaid' => const Color(0xFFF59E0B),
      _ => const Color(0xFF6B594E),
    };
  }

  IconData _statusIcon(String normalized) {
    return switch (normalized) {
      'active' || 'occupied' || 'paid' => Icons.check_circle_outline,
      'available' || 'empty' => Icons.meeting_room_outlined,
      'maintenance' => Icons.build_outlined,
      'expired' => Icons.event_busy_outlined,
      'deleted' || 'cancelled' || 'canceled' => Icons.cancel_outlined,
      'pending' || 'overdue' || 'unpaid' => Icons.schedule_outlined,
      _ => Icons.info_outline,
    };
  }

  String _statusLabel(String value) {
    return switch (value.toLowerCase()) {
      'active' => 'Đang hoạt động',
      'occupied' => 'Đang thuê',
      'available' => 'Còn trống',
      'empty' => 'Còn trống',
      'maintenance' => 'Bảo trì',
      'expired' => 'Hết hạn',
      'cancelled' || 'canceled' => 'Đã hủy',
      'deleted' => 'Đã xóa',
      'pending' => 'Chờ xử lý',
      _ => value,
    };
  }
}
