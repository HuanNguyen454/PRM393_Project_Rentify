import '../models/maintenance_models.dart';

abstract class MaintenanceRepository {
  Future<List<MaintenanceRequest>> getRequests();

  Future<MaintenanceRequest?> getRequestById(int id);

  Future<MaintenanceRequest> createRequest(
      CreateMaintenanceRequest request,
      );

  Future<MaintenanceRequest> updateStatus(
      int id,
      MaintenanceStatus status,
      );
}

class MockMaintenanceRepository implements MaintenanceRepository {
  final List<MaintenanceRequest> _requests = [
    MaintenanceRequest(
      id: 1,
      code: 'MT-0001',
      title: 'Máy lạnh không hoạt động',
      description:
      'Máy lạnh trong phòng không làm lạnh và phát ra tiếng ồn lớn.',
      propertyName: 'Rentify Apartment',
      roomName: 'Phòng 302',
      furnitureName: 'Máy lạnh Panasonic',
      tenantName: 'Nguyễn Văn An',
      priority: MaintenancePriority.high,
      status: MaintenanceStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
      ],
    ),
    MaintenanceRequest(
      id: 2,
      code: 'MT-0002',
      title: 'Vòi nước bị rò rỉ',
      description: 'Vòi nước trong nhà vệ sinh bị rò rỉ liên tục.',
      propertyName: 'Sunrise House',
      roomName: 'Phòng 201',
      tenantName: 'Trần Thị Minh',
      priority: MaintenancePriority.normal,
      status: MaintenanceStatus.scheduled,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
        MaintenanceHistory(
          status: MaintenanceStatus.scheduled,
          createdAt: DateTime.now().subtract(const Duration(hours: 10)),
          description: 'Yêu cầu đã được lên lịch xử lý.',
        ),
      ],
    ),
    MaintenanceRequest(
      id: 3,
      code: 'MT-0003',
      title: 'Đèn trần bị hỏng',
      description: 'Đèn trần không sáng dù đã thay bóng mới.',
      propertyName: 'Rentify Apartment',
      roomName: 'Phòng 105',
      furnitureName: 'Đèn trần',
      priority: MaintenancePriority.low,
      status: MaintenanceStatus.inProgress,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
        MaintenanceHistory(
          status: MaintenanceStatus.scheduled,
          createdAt:
          DateTime.now().subtract(const Duration(days: 1, hours: 8)),
          description: 'Yêu cầu đã được lên lịch.',
        ),
        MaintenanceHistory(
          status: MaintenanceStatus.inProgress,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          description: 'Đã bắt đầu xử lý yêu cầu.',
        ),
      ],
    ),
    MaintenanceRequest(
      id: 4,
      code: 'MT-0004',
      title: 'Khóa cửa bị kẹt',
      description: 'Khóa cửa khó mở và có nguy cơ bị kẹt hoàn toàn.',
      propertyName: 'Green Motel',
      roomName: 'Phòng A12',
      furnitureName: 'Khóa cửa',
      priority: MaintenancePriority.emergency,
      status: MaintenanceStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      actualCost: 350000,
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
        MaintenanceHistory(
          status: MaintenanceStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          description: 'Đã thay mới khóa cửa.',
        ),
      ],
    ),
    MaintenanceRequest(
      id: 5,
      code: 'MT-0005',
      title: 'Kiểm tra ổ điện',
      description: 'Ổ điện có dấu hiệu lỏng, cần kiểm tra để bảo đảm an toàn.',
      propertyName: 'Sunrise House',
      roomName: 'Phòng 305',
      priority: MaintenancePriority.high,
      status: MaintenanceStatus.cancelled,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
        MaintenanceHistory(
          status: MaintenanceStatus.cancelled,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          description: 'Yêu cầu đã được hủy.',
        ),
      ],
    ),
  ];

  @override
  Future<List<MaintenanceRequest>> getRequests() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final result = [..._requests];

    result.sort(
          (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return result;
  }

  @override
  Future<MaintenanceRequest?> getRequestById(int id) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    for (final request in _requests) {
      if (request.id == id) {
        return request;
      }
    }

    return null;
  }

  @override
  Future<MaintenanceRequest> createRequest(
      CreateMaintenanceRequest request,
      ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final nextId = _requests.isEmpty
        ? 1
        : _requests
        .map((item) => item.id)
        .reduce((current, next) => current > next ? current : next) +
        1;

    final createdAt = DateTime.now();

    final newRequest = MaintenanceRequest(
      id: nextId,
      code: 'MT-${nextId.toString().padLeft(4, '0')}',
      title: request.title,
      description: request.description,
      propertyName: request.propertyName,
      roomName: request.roomName,
      furnitureName: request.furnitureName,
      priority: request.priority,
      status: MaintenanceStatus.pending,
      createdAt: createdAt,
      history: [
        MaintenanceHistory(
          status: MaintenanceStatus.pending,
          createdAt: createdAt,
          description: 'Yêu cầu sửa chữa đã được tạo.',
        ),
      ],
    );

    _requests.insert(0, newRequest);

    return newRequest;
  }

  @override
  Future<MaintenanceRequest> updateStatus(
      int id,
      MaintenanceStatus status,
      ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final index = _requests.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw StateError('Không tìm thấy yêu cầu sửa chữa.');
    }

    final current = _requests[index];

    final updatedHistory = [
      ...current.history,
      MaintenanceHistory(
        status: status,
        createdAt: DateTime.now(),
        description: _getStatusDescription(status),
      ),
    ];

    final updated = current.copyWith(
      status: status,
      history: updatedHistory,
    );

    _requests[index] = updated;

    return updated;
  }

  String _getStatusDescription(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return 'Yêu cầu được chuyển về trạng thái chờ xử lý.';
      case MaintenanceStatus.scheduled:
        return 'Yêu cầu đã được lên lịch xử lý.';
      case MaintenanceStatus.inProgress:
        return 'Đã bắt đầu xử lý yêu cầu.';
      case MaintenanceStatus.completed:
        return 'Yêu cầu đã được hoàn thành.';
      case MaintenanceStatus.cancelled:
        return 'Yêu cầu đã bị hủy.';
    }
  }
}