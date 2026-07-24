import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/core/utils/logger.dart';
import 'package:bhagwatiadmin/features/dashboard/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ApiResponse<Map<String, dynamic>>> getDashboardMetrics() async {
    try {
      return await _apiClient.get<Map<String, dynamic>>(
        '/dashboard-metrics',
        transform: (data) => data is Map<String, dynamic> ? data : {},
      );
    } catch (e, stack) {
      AppLogger.e('Failed to fetch dashboard metrics', e, stack, 'DashboardRepository');
      return ApiResponse(success: false, statusCode: 500, message: e.toString());
    }
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getGoldRates() async {
    try {
      return await _apiClient.get<Map<String, dynamic>>(
        '/gold-rates',
        transform: (data) => data is Map<String, dynamic> ? data : {},
      );
    } catch (e, stack) {
      AppLogger.e('Failed to fetch gold rates', e, stack, 'DashboardRepository');
      return ApiResponse(success: false, statusCode: 500, message: e.toString());
    }
  }
}
