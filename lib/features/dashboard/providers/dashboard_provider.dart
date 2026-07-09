import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../repositories/dashboard_repository.dart';
import '../view_models/dashboard_models.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DashboardRepository(apiClient);
});

final dashboardProvider = FutureProvider.autoDispose<DashboardModel>((
  ref,
) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getDashboard();

  /*
  return const DashboardModel(
    roomStats: RoomStats(
      totalRooms: 24,
      occupiedRooms: 18,
      availableRooms: 5,
      maintenanceRooms: 1,
      occupancyRate: 75,
    ),
    financialStats: FinancialStats(
      monthlyRevenue: 68000000,
      unpaidAmount: 12000000,
      unpaidInvoiceCount: 4,
      collectedAmount: 56000000,
      collectionRate: 82,
    ),
    recentInvoices: [
      RecentInvoice(
        invoiceId: 1,
        roomName: 'A101',
        propertyName: 'Rentify Nguyen Trai',
        periodMonth: 7,
        totalAmount: 3500000,
        status: 'Paid',
        dueDate: null,
      ),
      RecentInvoice(
        invoiceId: 2,
        roomName: 'B203',
        propertyName: 'Rentify Le Loi',
        periodMonth: 7,
        totalAmount: 4200000,
        status: 'Pending',
        dueDate: null,
      ),
      RecentInvoice(
        invoiceId: 3,
        roomName: 'C305',
        propertyName: 'Rentify Tran Phu',
        periodMonth: 7,
        totalAmount: 3900000,
        status: 'Overdue',
        dueDate: null,
      ),
    ],
    expiringContracts: [],
    upcomingBillingDue: [],
    missingMeterReadings: [],
    revenueChart: RevenueChart(
      months: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7'],
      revenues: [42000000, 46000000, 51000000, 58000000, 62000000, 68000000],
    ),
    properties: [
      PropertyOption(
        propertyId: 1,
        name: 'Rentify Nguyen Trai',
        address: 'Quan 1',
      ),
      PropertyOption(
        propertyId: 2,
        name: 'Rentify Le Loi',
        address: 'Quan 3',
      ),
      PropertyOption(
        propertyId: 3,
        name: 'Rentify Tran Phu',
        address: 'Quan 5',
      ),
    ],
  );
  */
});
