import 'package:flutter/material.dart';

import '../view_models/dashboard_models.dart';
import 'dashboard_summary_card.dart';

class RevenueOverviewCard extends StatelessWidget {
  const RevenueOverviewCard({super.key, required this.points});

  final List<RevenuePoint> points;

  @override
  Widget build(BuildContext context) {
    final maxAmount = points.isEmpty
        ? 1.0
        : points.map((e) => e.amount).reduce((a, b) => a > b ? a : b);

    return DashboardSectionCard(
      title: 'Doanh thu 12 tháng',
      subtitle: 'Theo dõi xu hướng doanh thu',
      tint: const Color(0xFFF97316),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (points.isEmpty)
            const SizedBox(
              height: 160,
              child: Center(child: Text('Chưa có dữ liệu doanh thu')),
            )
          else
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.map((point) {
                  final ratio = maxAmount == 0
                      ? 0.0
                      : (point.amount / maxAmount).clamp(0.0, 1.0).toDouble();

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: ratio,
                                child: Container(
                                  width: 20,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFF97316),
                                        Color(0xFFF97316),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            point.label,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.grey.shade600,
                                  fontSize: 11,
                                  height: 1.15,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
