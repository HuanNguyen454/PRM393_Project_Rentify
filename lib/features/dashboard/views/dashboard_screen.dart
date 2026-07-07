import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../view_models/dashboard_view_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(dashboardProvider.future),
        child: AsyncValueView<Map<String, dynamic>>(
          value: dashboard,
          data: (data) {
            final roomStats = _asMap(data['roomStats']);
            final financialStats = _asMap(data['financialStats']);
            final recentInvoices = _asList(data['recentInvoices']);
            final expiringContracts = _asList(data['expiringContracts']);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _MetricCard(
                      label: 'Tong phong',
                      value: '${roomStats['totalRooms'] ?? 0}',
                    ),
                    _MetricCard(
                      label: 'Dang thue',
                      value: '${roomStats['occupiedRooms'] ?? 0}',
                    ),
                    _MetricCard(
                      label: 'Doanh thu thang',
                      value: '${financialStats['monthlyRevenue'] ?? 0}',
                    ),
                    _MetricCard(
                      label: 'Chua thu',
                      value: '${financialStats['unpaidAmount'] ?? 0}',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Hoa don gan day',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final invoice in recentInvoices.take(5))
                  ListTile(
                    title: Text('${invoice['roomName'] ?? 'Phong'}'),
                    subtitle: Text('${invoice['propertyName'] ?? ''}'),
                    trailing: Text('${invoice['status'] ?? ''}'),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Hop dong sap het han',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final contract in expiringContracts.take(5))
                  ListTile(
                    title: Text('${contract['tenantName'] ?? 'Khach thue'}'),
                    subtitle: Text('${contract['roomName'] ?? ''}'),
                    trailing: Text('${contract['daysRemaining'] ?? ''} ngay'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<String, dynamic> _asMap(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : {};

  List<Map<String, dynamic>> _asList(Object? value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
