import 'package:flutter/material.dart';

import 'dashboard_summary_card.dart';

class OccupancyCard extends StatelessWidget {
  const OccupancyCard({
    super.key,
    required this.occupiedRooms,
    required this.availableRooms,
    required this.occupancyRate,
  });

  final int occupiedRooms;
  final int availableRooms;
  final double occupancyRate;

  @override
  Widget build(BuildContext context) {
    final percent = (occupancyRate / 100).clamp(0.0, 1.0).toDouble();

    return DashboardSectionCard(
      title: 'Trạng thái phòng',
      subtitle: 'Phân bố tình trạng',
      tint: const Color(0xFF10B981),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${occupancyRate.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF10B981),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withAlpha(22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$occupiedRooms phòng đã thuê',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF10B981),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: const Color(0xFFA855F7).withAlpha(24),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _LegendDot(
                color: const Color(0xFF10B981),
                label: 'Đã thuê',
                value: occupiedRooms,
              ),
              const SizedBox(width: 14),
              _LegendDot(
                color: const Color(0xFFA855F7),
                label: 'Còn trống',
                value: availableRooms,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontSize: 12, height: 1.15),
            ),
          ),
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}
