enum MaintenanceStatus {
  pending,
  scheduled,
  inProgress,
  completed,
  cancelled,
}

extension MaintenanceStatusExtension on MaintenanceStatus {
  String get label {
    switch (this) {
      case MaintenanceStatus.pending:
        return 'Chờ xử lý';
      case MaintenanceStatus.scheduled:
        return 'Đã lên lịch';
      case MaintenanceStatus.inProgress:
        return 'Đang xử lý';
      case MaintenanceStatus.completed:
        return 'Hoàn thành';
      case MaintenanceStatus.cancelled:
        return 'Đã hủy';
    }
  }
}

enum MaintenancePriority {
  low,
  normal,
  high,
  emergency,
}

extension MaintenancePriorityExtension on MaintenancePriority {
  String get label {
    switch (this) {
      case MaintenancePriority.low:
        return 'Thấp';
      case MaintenancePriority.normal:
        return 'Bình thường';
      case MaintenancePriority.high:
        return 'Cao';
      case MaintenancePriority.emergency:
        return 'Khẩn cấp';
    }
  }
}

class MaintenanceHistory {
  const MaintenanceHistory({
    required this.status,
    required this.createdAt,
    required this.description,
  });

  final MaintenanceStatus status;
  final DateTime createdAt;
  final String description;
}

class MaintenanceRequest {
  const MaintenanceRequest({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.propertyName,
    required this.roomName,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.furnitureName,
    this.tenantName,
    this.landlordNote,
    this.estimatedCost,
    this.actualCost,
    this.history = const [],
  });

  final int id;
  final String code;
  final String title;
  final String description;

  final String propertyName;
  final String roomName;
  final String? furnitureName;
  final String? tenantName;

  final MaintenancePriority priority;
  final MaintenanceStatus status;

  final DateTime createdAt;

  final String? landlordNote;
  final double? estimatedCost;
  final double? actualCost;

  final List<MaintenanceHistory> history;

  MaintenanceRequest copyWith({
    int? id,
    String? code,
    String? title,
    String? description,
    String? propertyName,
    String? roomName,
    String? furnitureName,
    String? tenantName,
    MaintenancePriority? priority,
    MaintenanceStatus? status,
    DateTime? createdAt,
    String? landlordNote,
    double? estimatedCost,
    double? actualCost,
    List<MaintenanceHistory>? history,
  }) {
    return MaintenanceRequest(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      propertyName: propertyName ?? this.propertyName,
      roomName: roomName ?? this.roomName,
      furnitureName: furnitureName ?? this.furnitureName,
      tenantName: tenantName ?? this.tenantName,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      landlordNote: landlordNote ?? this.landlordNote,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      history: history ?? this.history,
    );
  }
}

class CreateMaintenanceRequest {
  const CreateMaintenanceRequest({
    required this.title,
    required this.description,
    required this.propertyName,
    required this.roomName,
    required this.priority,
    this.furnitureName,
  });

  final String title;
  final String description;
  final String propertyName;
  final String roomName;
  final String? furnitureName;
  final MaintenancePriority priority;
}