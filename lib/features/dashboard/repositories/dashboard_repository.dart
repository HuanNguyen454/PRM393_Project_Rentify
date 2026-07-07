import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return ApiDashboardRepository(ref.watch(apiClientProvider));
});

abstract class DashboardRepository {
  Future<Map<String, dynamic>> getDashboard({
    int? propertyId,
    int? year,
    int? month,
  });
}

class ApiDashboardRepository implements DashboardRepository {
  const ApiDashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Map<String, dynamic>> getDashboard({
    int? propertyId,
    int? year,
    int? month,
  }) {
    return _apiClient.get<Map<String, dynamic>>(
      'api/Dashboard',
      queryParameters: {
        'propertyId': ?propertyId,
        'year': ?year,
        'month': ?month,
      },
    );
  }
}
