import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../providers/dashboard_provider.dart';
import '../view_models/dashboard_models.dart';
import '../widgets/dashboard_error_view.dart';
import '../widgets/dashboard_summary_card.dart';
import '../widgets/occupancy_card.dart';
import '../widgets/payment_status_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/revenue_overview_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return SafeArea(
      child: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          return DashboardErrorView(
            message: _dashboardErrorMessage(error),
            onRetry: () => ref.invalidate(dashboardProvider),
          );
        },
        data: (dashboard) {
          return _DashboardContent(
            dashboard: dashboard,
            onRefresh: () => ref.invalidate(dashboardProvider),
          );
        },
      ),
    );
  }

  String _dashboardErrorMessage(Object error) {
    if (error is AppException && error.statusCode == 401) {
      return 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (error is AppException) return error.message;
    return 'Không thể tải dữ liệu Dashboard. Vui lòng thử lại.';
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.dashboard, required this.onRefresh});

  final DashboardModel dashboard;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final monthlyRevenue = _formatCompactCurrency(dashboard.monthlyRevenue);
    final unpaidAmount = _formatCompactCurrency(
      dashboard.financialStats.unpaidAmount,
    );

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: _getSummaryColumnCount(context),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: _getSummaryCardHeight(context),
            children: [
              DashboardSummaryCard(
                title: 'Tổng số phòng',
                value: dashboard.totalRooms.toString(),
                icon: Icons.home_work_outlined,
                color: const Color(0xFFF97316),
                subtitle: '${dashboard.availableRooms} phòng trống',
                badge: '${dashboard.occupancyRate.toStringAsFixed(0)}%',
              ),
              DashboardSummaryCard(
                title: 'Đã cho thuê',
                value: dashboard.occupiedRooms.toString(),
                icon: Icons.check_circle_outline,
                color: const Color(0xFF10B981),
                subtitle:
                    '${dashboard.occupiedRooms}/${dashboard.totalRooms} phòng',
                badge: '+5%',
              ),
              DashboardSummaryCard(
                title: 'Doanh thu tháng',
                value: monthlyRevenue,
                icon: Icons.payments_outlined,
                color: const Color(0xFFA855F7),
                subtitle:
                    '${dashboard.financialStats.collectionRate.toStringAsFixed(0)}% thu được',
                badge: '+12%',
              ),
              DashboardSummaryCard(
                title: 'Chưa thu',
                value: unpaidAmount,
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFE11D48),
                subtitle:
                    '${dashboard.financialStats.unpaidInvoiceCount} hóa đơn',
                badge: 'Xem',
              ),
            ],
          ),

          const SizedBox(height: 16),

          _ResponsiveSection(
            left: OccupancyCard(
              occupiedRooms: dashboard.occupiedRooms,
              availableRooms: dashboard.availableRooms,
              occupancyRate: dashboard.occupancyRate,
            ),
            right: PaymentStatusCard(status: dashboard.paymentStatus),
          ),

          const SizedBox(height: 16),

          RevenueOverviewCard(points: dashboard.revenuePoints),

          const SizedBox(height: 16),

          const QuickActionCard(),
        ],
      ),
    );
  }

  int _getSummaryColumnCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1000) return 4;
    if (width >= 650) return 2;
    return 1;
  }

  double _getSummaryCardHeight(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1000) return 124;
    if (width >= 650) return 128;
    return 124;
  }

  String _formatCompactCurrency(double value) {
    final absValue = value.abs();
    final sign = value < 0 ? '-' : '';

    if (absValue >= 1000000000) {
      return '$sign${_formatCompactNumber(absValue / 1000000000)}B';
    }
    if (absValue >= 1000000) {
      return '$sign${_formatCompactNumber(absValue / 1000000)}M';
    }
    if (absValue >= 1000) {
      return '$sign${_formatCompactNumber(absValue / 1000)}K';
    }
    return '$sign${absValue.toStringAsFixed(0)}đ';
  }

  String _formatCompactNumber(double value) {
    if (value >= 10 || value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }
}

class _ResponsiveSection extends StatelessWidget {
  const _ResponsiveSection({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    if (!isWide) {
      return Column(children: [left, const SizedBox(height: 16), right]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }
}
