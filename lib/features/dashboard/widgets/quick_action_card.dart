import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'dashboard_summary_card.dart';

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return DashboardSectionCard(
      title: 'Thao tác nhanh',
      subtitle: 'Đi đến các mục quản lý chính',
      tint: const Color(0xFFA855F7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ActionTile(
            icon: Icons.home_work_outlined,
            title: 'Quản lý nhà trọ',
            color: const Color(0xFFF97316),
            onTap: () => context.go('/app/properties'),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.meeting_room_outlined,
            title: 'Quản lý phòng',
            color: const Color(0xFF10B981),
            onTap: () => context.go('/app/rooms'),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.receipt_long_outlined,
            title: 'Quản lý hóa đơn',
            color: const Color(0xFF0EA5E9),
            onTap: () => context.go('/app/invoices'),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.people_alt_outlined,
            title: 'Quản lý người thuê',
            color: const Color(0xFFA855F7),
            onTap: () => context.go('/app/tenants'),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withAlpha(22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }
}
