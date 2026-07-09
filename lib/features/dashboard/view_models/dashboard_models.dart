class DashboardModel {
  const DashboardModel({
    required this.roomStats,
    required this.financialStats,
    required this.recentInvoices,
    required this.expiringContracts,
    required this.upcomingBillingDue,
    required this.missingMeterReadings,
    required this.revenueChart,
    required this.properties,
  });

  final RoomStats roomStats;
  final FinancialStats financialStats;
  final List<RecentInvoice> recentInvoices;
  final List<ExpiringContract> expiringContracts;
  final List<UpcomingBillingDue> upcomingBillingDue;
  final List<MissingMeterReading> missingMeterReadings;
  final RevenueChart revenueChart;
  final List<PropertyOption> properties;

  int get totalProperties => properties.length;
  int get totalRooms => roomStats.totalRooms;
  int get occupiedRooms => roomStats.occupiedRooms;
  int get availableRooms => roomStats.availableRooms;
  double get occupancyRate => roomStats.occupancyRate;
  double get monthlyRevenue => financialStats.monthlyRevenue;

  int get totalTenants => occupiedRooms;

  PaymentStatus get paymentStatus => PaymentStatus(
    paid: recentInvoices
        .where((x) => x.status.toLowerCase().contains('paid'))
        .length,
    pending: financialStats.unpaidInvoiceCount,
    overdue: recentInvoices
        .where((x) => x.status.toLowerCase().contains('overdue'))
        .length,
  );

  List<RevenuePoint> get revenuePoints {
    final result = <RevenuePoint>[];

    for (var i = 0; i < revenueChart.months.length; i++) {
      result.add(
        RevenuePoint(
          label: revenueChart.months[i],
          amount: i < revenueChart.revenues.length
              ? revenueChart.revenues[i]
              : 0,
        ),
      );
    }

    return result;
  }

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      roomStats: RoomStats.fromJson(
        _map(json['roomStats']),
      ),
      financialStats: FinancialStats.fromJson(
        _map(json['financialStats']),
      ),
      recentInvoices: _list(json['recentInvoices'])
          .map((e) => RecentInvoice.fromJson(e))
          .toList(),
      expiringContracts: _list(json['expiringContracts'])
          .map((e) => ExpiringContract.fromJson(e))
          .toList(),
      upcomingBillingDue: _list(json['upcomingBillingDue'])
          .map((e) => UpcomingBillingDue.fromJson(e))
          .toList(),
      missingMeterReadings: _list(json['missingMeterReadings'])
          .map((e) => MissingMeterReading.fromJson(e))
          .toList(),
      revenueChart: RevenueChart.fromJson(
        _map(json['revenueChart']),
      ),
      properties: _list(json['properties'])
          .map((e) => PropertyOption.fromJson(e))
          .toList(),
    );
  }
}

class RoomStats {
  const RoomStats({
    required this.totalRooms,
    required this.occupiedRooms,
    required this.availableRooms,
    required this.maintenanceRooms,
    required this.occupancyRate,
  });

  final int totalRooms;
  final int occupiedRooms;
  final int availableRooms;
  final int maintenanceRooms;
  final double occupancyRate;

  factory RoomStats.fromJson(Map<String, dynamic> json) {
    return RoomStats(
      totalRooms: _toInt(json['totalRooms']),
      occupiedRooms: _toInt(json['occupiedRooms']),
      availableRooms: _toInt(json['availableRooms']),
      maintenanceRooms: _toInt(json['maintenanceRooms']),
      occupancyRate: _toDouble(json['occupancyRate']),
    );
  }
}

class FinancialStats {
  const FinancialStats({
    required this.monthlyRevenue,
    required this.unpaidAmount,
    required this.unpaidInvoiceCount,
    required this.collectedAmount,
    required this.collectionRate,
  });

  final double monthlyRevenue;
  final double unpaidAmount;
  final int unpaidInvoiceCount;
  final double collectedAmount;
  final double collectionRate;

  factory FinancialStats.fromJson(Map<String, dynamic> json) {
    return FinancialStats(
      monthlyRevenue: _toDouble(json['monthlyRevenue']),
      unpaidAmount: _toDouble(json['unpaidAmount']),
      unpaidInvoiceCount: _toInt(json['unpaidInvoiceCount']),
      collectedAmount: _toDouble(json['collectedAmount']),
      collectionRate: _toDouble(json['collectionRate']),
    );
  }
}

class RecentInvoice {
  const RecentInvoice({
    required this.invoiceId,
    required this.roomName,
    required this.propertyName,
    required this.periodMonth,
    required this.totalAmount,
    required this.status,
    required this.dueDate,
  });

  final int invoiceId;
  final String roomName;
  final String propertyName;
  final int periodMonth;
  final double totalAmount;
  final String status;
  final DateTime? dueDate;

  factory RecentInvoice.fromJson(Map<String, dynamic> json) {
    return RecentInvoice(
      invoiceId: _toInt(json['invoiceId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      periodMonth: _toInt(json['periodMonth']),
      totalAmount: _toDouble(json['totalAmount']),
      status: json['status']?.toString() ?? '',
      dueDate: DateTime.tryParse(json['dueDate']?.toString() ?? ''),
    );
  }
}

class ExpiringContract {
  const ExpiringContract({
    required this.contractId,
    required this.roomName,
    required this.propertyName,
    required this.tenantName,
    required this.endDate,
    required this.daysRemaining,
  });

  final int contractId;
  final String roomName;
  final String propertyName;
  final String tenantName;
  final DateTime? endDate;
  final int daysRemaining;

  factory ExpiringContract.fromJson(Map<String, dynamic> json) {
    return ExpiringContract(
      contractId: _toInt(json['contractId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString() ?? '',
      endDate: DateTime.tryParse(json['endDate']?.toString() ?? ''),
      daysRemaining: _toInt(json['daysRemaining']),
    );
  }
}

class UpcomingBillingDue {
  const UpcomingBillingDue({
    required this.roomId,
    required this.propertyId,
    required this.contractId,
    required this.roomName,
    required this.propertyName,
    required this.tenantName,
    required this.periodMonth,
    required this.dueDate,
    required this.daysUntilDue,
    required this.billingDay,
  });

  final int roomId;
  final int propertyId;
  final int contractId;
  final String roomName;
  final String propertyName;
  final String tenantName;
  final int periodMonth;
  final DateTime? dueDate;
  final int daysUntilDue;
  final int billingDay;

  factory UpcomingBillingDue.fromJson(Map<String, dynamic> json) {
    return UpcomingBillingDue(
      roomId: _toInt(json['roomId']),
      propertyId: _toInt(json['propertyId']),
      contractId: _toInt(json['contractId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString() ?? '',
      periodMonth: _toInt(json['periodMonth']),
      dueDate: DateTime.tryParse(json['dueDate']?.toString() ?? ''),
      daysUntilDue: _toInt(json['daysUntilDue']),
      billingDay: _toInt(json['billingDay']),
    );
  }
}

class MissingMeterReading {
  const MissingMeterReading({
    required this.roomId,
    required this.propertyId,
    required this.contractId,
    required this.roomName,
    required this.propertyName,
    required this.tenantName,
    required this.periodMonth,
    required this.dueDate,
    required this.daysUntilDue,
  });

  final int roomId;
  final int propertyId;
  final int contractId;
  final String roomName;
  final String propertyName;
  final String tenantName;
  final int periodMonth;
  final DateTime? dueDate;
  final int daysUntilDue;

  factory MissingMeterReading.fromJson(Map<String, dynamic> json) {
    return MissingMeterReading(
      roomId: _toInt(json['roomId']),
      propertyId: _toInt(json['propertyId']),
      contractId: _toInt(json['contractId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString() ?? '',
      periodMonth: _toInt(json['periodMonth']),
      dueDate: DateTime.tryParse(json['dueDate']?.toString() ?? ''),
      daysUntilDue: _toInt(json['daysUntilDue']),
    );
  }
}

class RevenueChart {
  const RevenueChart({
    required this.months,
    required this.revenues,
  });

  final List<String> months;
  final List<double> revenues;

  factory RevenueChart.fromJson(Map<String, dynamic> json) {
    return RevenueChart(
      months: (json['months'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      revenues: (json['revenues'] as List? ?? [])
          .map(_toDouble)
          .toList(),
    );
  }
}

class PropertyOption {
  const PropertyOption({
    required this.propertyId,
    required this.name,
    required this.address,
  });

  final int propertyId;
  final String name;
  final String address;

  factory PropertyOption.fromJson(Map<String, dynamic> json) {
    return PropertyOption(
      propertyId: _toInt(json['propertyId']),
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }
}

class RevenuePoint {
  const RevenuePoint({
    required this.label,
    required this.amount,
  });

  final String label;
  final double amount;
}

class PaymentStatus {
  const PaymentStatus({
    required this.paid,
    required this.pending,
    required this.overdue,
  });

  final int paid;
  final int pending;
  final int overdue;

  int get total => paid + pending + overdue;
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  return {};
}

List<Map<String, dynamic>> _list(Object? value) {
  if (value is List) {
    return value.map((e) => _map(e)).toList();
  }
  return [];
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _toDouble(Object? value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}