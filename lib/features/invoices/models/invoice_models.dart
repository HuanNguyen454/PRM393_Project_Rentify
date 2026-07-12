import 'payment_status.dart';

class InvoiceListItem {
  const InvoiceListItem({
    required this.invoiceId,
    required this.roomName,
    required this.propertyName,
    required this.tenantName,
    required this.tenantEmail,
    required this.periodMonth,
    required this.totalAmount,
    required this.status,
    required this.dueDate,
    required this.createdAt,
  });

  final int invoiceId;
  final String roomName;
  final String propertyName;
  final String? tenantName;
  final String? tenantEmail;
  final int periodMonth;
  final double totalAmount;
  final String status;
  final String dueDate;
  final String createdAt;

  String get periodLabel => formatPeriodMonth(periodMonth);

  String get statusLabel => InvoicePaymentStatus.label(status);

  bool get isPaid => InvoicePaymentStatus.isPaid(status);

  bool get isUnpaid => InvoicePaymentStatus.isUnpaid(status);

  bool get isCancelled {
    final value = status.toLowerCase();
    return value == 'cancelled' || value == 'canceled';
  }

  factory InvoiceListItem.fromJson(Map<String, dynamic> json) {
    return InvoiceListItem(
      invoiceId: _asInt(json['invoiceId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString(),
      tenantEmail: json['tenantEmail']?.toString(),
      periodMonth: _asInt(json['periodMonth']),
      totalAmount: _asDouble(json['totalAmount']),
      status: json['status']?.toString() ?? '',
      dueDate: json['dueDate']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

class InvoiceLine {
  const InvoiceLine({
    required this.invoiceLineId,
    required this.feeTypeId,
    required this.feeTypeName,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final int invoiceLineId;
  final int feeTypeId;
  final String feeTypeName;
  final String? description;
  final double quantity;
  final double unitPrice;
  final double lineTotal;

  factory InvoiceLine.fromJson(Map<String, dynamic> json) {
    return InvoiceLine(
      invoiceLineId: _asInt(json['invoiceLineId']),
      feeTypeId: _asInt(json['feeTypeId']),
      feeTypeName: json['feeTypeName']?.toString() ?? '',
      description: json['description']?.toString(),
      quantity: _asDouble(json['quantity']),
      unitPrice: _asDouble(json['unitPrice']),
      lineTotal: _asDouble(json['lineTotal'] ?? json['unitPrice']),
    );
  }
}

class InvoiceDetail {
  const InvoiceDetail({
    required this.invoiceId,
    required this.contractId,
    required this.roomId,
    required this.propertyId,
    required this.roomName,
    required this.propertyName,
    required this.periodMonth,
    required this.totalAmount,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.canCancel,
    required this.canEdit,
    required this.hasBlockingPaymentIntent,
    required this.editBlockingReason,
    required this.lines,
  });

  final int invoiceId;
  final int contractId;
  final int roomId;
  final int propertyId;
  final String roomName;
  final String propertyName;
  final int periodMonth;
  final double totalAmount;
  final String status;
  final String dueDate;
  final String createdAt;
  final bool canCancel;
  final bool canEdit;
  final bool hasBlockingPaymentIntent;
  final String? editBlockingReason;
  final List<InvoiceLine> lines;

  String get periodLabel => formatPeriodMonth(periodMonth);

  String get statusLabel => InvoicePaymentStatus.label(status);

  bool get isPaid => InvoicePaymentStatus.isPaid(status);

  bool get isUnpaid => InvoicePaymentStatus.isUnpaid(status);

  bool get isCancelled {
    final value = status.toLowerCase();
    return value == 'cancelled' || value == 'canceled';
  }

  bool get canMarkCashPaid => isUnpaid;

  bool get canResendEmail => !isCancelled && !isPaid;

  factory InvoiceDetail.fromJson(Map<String, dynamic> json) {
    return InvoiceDetail(
      invoiceId: _asInt(json['invoiceId']),
      contractId: _asInt(json['contractId']),
      roomId: _asInt(json['roomId']),
      propertyId: _asInt(json['propertyId']),
      roomName: json['roomName']?.toString() ?? '',
      propertyName: json['propertyName']?.toString() ?? '',
      periodMonth: _asInt(json['periodMonth']),
      totalAmount: _asDouble(json['totalAmount']),
      status: json['status']?.toString() ?? '',
      dueDate: json['dueDate']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      canCancel: json['canCancel'] == true,
      canEdit: json['canEdit'] == true,
      hasBlockingPaymentIntent: json['hasBlockingPaymentIntent'] == true,
      editBlockingReason: json['editBlockingReason']?.toString(),
      lines: json['lines'] is List
          ? (json['lines'] as List)
                .whereType<Map>()
                .map((item) => InvoiceLine.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class InvoiceHistoryItem {
  const InvoiceHistoryItem({
    required this.invoiceId,
    required this.periodMonth,
    required this.periodLabel,
    required this.totalAmount,
    required this.invoiceStatus,
    required this.dueDate,
    required this.invoiceCreatedAt,
    required this.roomId,
    required this.propertyId,
    required this.roomName,
    required this.rentPrice,
    required this.propertyName,
    required this.tenantName,
    required this.tenantPhone,
    required this.contractId,
    required this.paidAmount,
    required this.paidAt,
  });

  final int invoiceId;
  final int periodMonth;
  final String periodLabel;
  final double totalAmount;
  final String invoiceStatus;
  final String dueDate;
  final String invoiceCreatedAt;
  final int roomId;
  final int propertyId;
  final String roomName;
  final double rentPrice;
  final String propertyName;
  final String tenantName;
  final String? tenantPhone;
  final int contractId;
  final double? paidAmount;
  final String? paidAt;

  String get statusLabel => InvoicePaymentStatus.label(invoiceStatus);

  factory InvoiceHistoryItem.fromJson(Map<String, dynamic> json) {
    return InvoiceHistoryItem(
      invoiceId: _asInt(json['invoiceId']),
      periodMonth: _asInt(json['periodMonth']),
      periodLabel: json['periodLabel']?.toString() ??
          formatPeriodMonth(_asInt(json['periodMonth'])),
      totalAmount: _asDouble(json['totalAmount']),
      invoiceStatus: json['invoiceStatus']?.toString() ?? '',
      dueDate: json['dueDate']?.toString() ?? '',
      invoiceCreatedAt: json['invoiceCreatedAt']?.toString() ?? '',
      roomId: _asInt(json['roomId']),
      propertyId: _asInt(json['propertyId']),
      roomName: json['roomName']?.toString() ?? '',
      rentPrice: _asDouble(json['rentPrice']),
      propertyName: json['propertyName']?.toString() ?? '',
      tenantName: json['tenantName']?.toString() ?? '',
      tenantPhone: json['tenantPhone']?.toString(),
      contractId: _asInt(json['contractId']),
      paidAmount: _asNullableDouble(json['paidAmount']),
      paidAt: json['paidAt']?.toString(),
    );
  }
}

class InvoiceFeeItem {
  const InvoiceFeeItem({
    required this.feeTypeId,
    required this.feeTypeName,
    required this.calculationMethod,
    required this.unitPrice,
    required this.baseAmount,
    this.previousReading,
    this.currentReading,
    this.quantity,
    this.isReadingLocked = false,
  });

  final int feeTypeId;
  final String feeTypeName;
  final String calculationMethod;
  final double unitPrice;
  final double baseAmount;
  final int? previousReading;
  final int? currentReading;
  final int? quantity;
  final bool isReadingLocked;

  double get estimatedAmount {
    final method = calculationMethod.toLowerCase();
    if (method == 'meter') {
      final prev = previousReading ?? 0;
      final curr = currentReading ?? prev;
      final qty = (curr - prev).clamp(0, 1 << 30);
      return qty * unitPrice;
    }
    if (method == 'per_person') {
      return (quantity ?? 1) * baseAmount;
    }
    return baseAmount;
  }

  InvoiceFeeItem copyWith({
    int? previousReading,
    int? currentReading,
    int? quantity,
  }) {
    return InvoiceFeeItem(
      feeTypeId: feeTypeId,
      feeTypeName: feeTypeName,
      calculationMethod: calculationMethod,
      unitPrice: unitPrice,
      baseAmount: baseAmount,
      previousReading: previousReading ?? this.previousReading,
      currentReading: currentReading ?? this.currentReading,
      quantity: quantity ?? this.quantity,
      isReadingLocked: isReadingLocked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'feeTypeId': feeTypeId,
      'feeTypeName': feeTypeName,
      'calculationMethod': calculationMethod,
      'unitPrice': unitPrice,
      'baseAmount': baseAmount,
      'previousReading': ?previousReading,
      'currentReading': ?currentReading,
      'quantity': ?quantity,
      'isReadingLocked': isReadingLocked,
    };
  }

  factory InvoiceFeeItem.fromJson(Map<String, dynamic> json) {
    return InvoiceFeeItem(
      feeTypeId: _asInt(json['feeTypeId']),
      feeTypeName: json['feeTypeName']?.toString() ?? '',
      calculationMethod: json['calculationMethod']?.toString() ?? 'fixed',
      unitPrice: _asDouble(json['unitPrice']),
      baseAmount: _asDouble(json['baseAmount']),
      previousReading: _asNullableInt(json['previousReading']),
      currentReading: _asNullableInt(json['currentReading']),
      quantity: _asNullableInt(json['quantity']),
      isReadingLocked: json['isReadingLocked'] == true,
    );
  }
}

class ExtraCharge {
  const ExtraCharge({
    required this.itemType,
    required this.description,
    required this.amount,
  });

  final String itemType;
  final String description;
  final double amount;

  Map<String, dynamic> toJson() {
    return {
      'itemType': itemType,
      'description': description,
      'amount': amount,
    };
  }
}

class CreateInvoiceOptions {
  const CreateInvoiceOptions({
    required this.contractId,
    required this.roomId,
    required this.propertyId,
    required this.roomName,
    required this.rentPrice,
    required this.periodMonth,
    required this.billingDay,
    required this.suggestedDueDate,
    required this.canCreate,
    required this.existingInvoiceId,
    required this.existingInvoiceStatus,
    required this.blockingReason,
    required this.meterReadingsLocked,
    required this.feeItems,
  });

  final int contractId;
  final int roomId;
  final int propertyId;
  final String roomName;
  final double rentPrice;
  final int periodMonth;
  final int billingDay;
  final String suggestedDueDate;
  final bool canCreate;
  final int? existingInvoiceId;
  final String? existingInvoiceStatus;
  final String? blockingReason;
  final bool meterReadingsLocked;
  final List<InvoiceFeeItem> feeItems;

  String get periodLabel => formatPeriodMonth(periodMonth);

  factory CreateInvoiceOptions.fromJson(Map<String, dynamic> json) {
    return CreateInvoiceOptions(
      contractId: _asInt(json['contractId']),
      roomId: _asInt(json['roomId']),
      propertyId: _asInt(json['propertyId']),
      roomName: json['roomName']?.toString() ?? '',
      rentPrice: _asDouble(json['rentPrice']),
      periodMonth: _asInt(json['periodMonth']),
      billingDay: _asInt(json['billingDay']),
      suggestedDueDate: json['suggestedDueDate']?.toString() ?? '',
      canCreate: json['canCreate'] != false,
      existingInvoiceId: _asNullableInt(json['existingInvoiceId']),
      existingInvoiceStatus: json['existingInvoiceStatus']?.toString(),
      blockingReason: json['blockingReason']?.toString(),
      meterReadingsLocked: json['meterReadingsLocked'] == true,
      feeItems: json['feeItems'] is List
          ? (json['feeItems'] as List)
                .whereType<Map>()
                .map((item) => InvoiceFeeItem.fromJson(item.cast()))
                .toList()
          : const [],
    );
  }
}

class CreateInvoiceRequest {
  const CreateInvoiceRequest({
    required this.contractId,
    required this.roomId,
    required this.periodMonth,
    required this.dueDate,
    required this.feeItems,
    this.extraCharges = const [],
  });

  final int contractId;
  final int roomId;
  final int periodMonth;
  final String dueDate;
  final List<InvoiceFeeItem> feeItems;
  final List<ExtraCharge> extraCharges;

  Map<String, dynamic> toJson() {
    return {
      'contractId': contractId,
      'roomId': roomId,
      'periodMonth': periodMonth,
      'dueDate': dueDate,
      'feeItems': feeItems.map((item) => item.toJson()).toList(),
      'extraCharges': extraCharges.map((item) => item.toJson()).toList(),
    };
  }
}

class InvoiceMutationResult {
  const InvoiceMutationResult({required this.message, this.invoiceId});

  final String message;
  final int? invoiceId;

  factory InvoiceMutationResult.fromJson(Map<String, dynamic> json) {
    return InvoiceMutationResult(
      message: json['message']?.toString() ?? 'Thành công',
      invoiceId: _asNullableInt(json['invoiceId']),
    );
  }
}

String formatPeriodMonth(int periodMonth) {
  if (periodMonth < 100001) return periodMonth.toString();
  final year = periodMonth ~/ 100;
  final month = periodMonth % 100;
  return 'Tháng ${month.toString().padLeft(2, '0')}/$year';
}

String formatInvoiceDate(String? raw) {
  if (raw == null || raw.isEmpty) return '-';
  final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
  final parts = datePart.split('-');
  if (parts.length != 3) return raw;
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

String formatInvoiceMoney(num amount) => '${amount.toStringAsFixed(0)} VND';

DateTime? parseInvoiceDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
  return DateTime.tryParse(datePart);
}

String toInvoiceApiDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double _asDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _asNullableDouble(Object? value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
