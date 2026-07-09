import '../../../core/network/api_client.dart';
import '../view_models/dashboard_models.dart';

class DashboardRepository {
  const DashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardModel> getDashboard({
    int? propertyId,
    int? year,
    int? month,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'api/Dashboard',
      queryParameters: {
        if (propertyId != null) 'propertyId': propertyId,
        if (year != null) 'year': year,
        if (month != null) 'month': month,
      },
    );

    return DashboardModel.fromJson(response);
  }
}
