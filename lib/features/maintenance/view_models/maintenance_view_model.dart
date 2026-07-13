import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/maintenance_models.dart';
import '../repositories/maintenance_repository.dart';

class MaintenanceListQuery {
  const MaintenanceListQuery({
    this.keyword = '',
    this.status,
    this.priority,
  });

  final String keyword;
  final MaintenanceStatus? status;
  final MaintenancePriority? priority;

  MaintenanceListQuery copyWith({
    String? keyword,
    MaintenanceStatus? status,
    MaintenancePriority? priority,
    bool clearStatus = false,
    bool clearPriority = false,
  }) {
    return MaintenanceListQuery(
      keyword: keyword ?? this.keyword,
      status: clearStatus ? null : status ?? this.status,
      priority: clearPriority ? null : priority ?? this.priority,
    );
  }
}

class MaintenanceListQueryNotifier extends Notifier<MaintenanceListQuery> {
  @override
  MaintenanceListQuery build() {
    return const MaintenanceListQuery();
  }

  void setKeyword(String value) {
    state = state.copyWith(keyword: value);
  }

  void setStatus(MaintenanceStatus? value) {
    state = value == null
        ? state.copyWith(clearStatus: true)
        : state.copyWith(status: value);
  }

  void setPriority(MaintenancePriority? value) {
    state = value == null
        ? state.copyWith(clearPriority: true)
        : state.copyWith(priority: value);
  }

  void clearFilters() {
    state = const MaintenanceListQuery();
  }
}

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MockMaintenanceRepository();
});

final maintenanceListQueryProvider = NotifierProvider<
    MaintenanceListQueryNotifier, MaintenanceListQuery>(
  MaintenanceListQueryNotifier.new,
);

final maintenanceRequestsProvider =
FutureProvider.autoDispose<List<MaintenanceRequest>>((ref) async {
  final repository = ref.watch(maintenanceRepositoryProvider);
  final query = ref.watch(maintenanceListQueryProvider);

  final requests = await repository.getRequests();

  final normalizedKeyword = query.keyword.trim().toLowerCase();

  return requests.where((request) {
    final matchesKeyword = normalizedKeyword.isEmpty ||
        request.code.toLowerCase().contains(normalizedKeyword) ||
        request.title.toLowerCase().contains(normalizedKeyword) ||
        request.propertyName.toLowerCase().contains(normalizedKeyword) ||
        request.roomName.toLowerCase().contains(normalizedKeyword) ||
        (request.furnitureName
            ?.toLowerCase()
            .contains(normalizedKeyword) ??
            false);

    final matchesStatus =
        query.status == null || request.status == query.status;

    final matchesPriority =
        query.priority == null || request.priority == query.priority;

    return matchesKeyword && matchesStatus && matchesPriority;
  }).toList();
});

final maintenanceDetailProvider =
FutureProvider.autoDispose.family<MaintenanceRequest?, int>(
      (ref, requestId) {
    final repository = ref.watch(maintenanceRepositoryProvider);
    return repository.getRequestById(requestId);
  },
);