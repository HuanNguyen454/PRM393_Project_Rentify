import 'package:flutter/material.dart';

import '../view_models/dashboard_models.dart';
import 'dashboard_summary_card.dart';

class PaymentStatusCard extends StatelessWidget {
  const PaymentStatusCard({super.key, required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    return DashboardSectionCard(
      title: 'Hóa đơn gần đây',
      subtitle: 'Cần theo dõi',
      tint: const Color(0xFF0EA5E9),
      child: Column(
        children: [
          _PaymentRow(
            label: 'Đã thanh toán',
            value: status.paid,
            icon: Icons.check_circle_outline,
            color: const Color(0xFF10B981),
          ),
          const SizedBox(height: 10),
          _PaymentRow(
            label: 'Đang chờ',
            value: status.pending,
            icon: Icons.schedule,
            color: const Color(0xFFF59E0B),
          ),
          const SizedBox(height: 10),
          _PaymentRow(
            label: 'Quá hạn',
            value: status.overdue,
            icon: Icons.warning_amber_rounded,
            color: const Color(0xFFE11D48),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withAlpha(22),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withAlpha(22),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              value.toString(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
