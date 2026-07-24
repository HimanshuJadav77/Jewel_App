import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/features/reports/domain/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ApiClient _apiClient;

  ReportsRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ApiResponse<List<dynamic>>> getCounterChangeReport(Map<String, dynamic> filterData) async {
    return await _apiClient.post<List<dynamic>>(
      '/counter-change-report',
      body: filterData,
      transform: (data) => data is List ? data : [],
    );
  }

  @override
  Future<ApiResponse<List<dynamic>>> getCounterChangeSummary(Map<String, dynamic> filterData) async {
    return await _apiClient.post<List<dynamic>>(
      '/counter-change-summary',
      body: filterData,
      transform: (data) => data is List ? data : [],
    );
  }
}
