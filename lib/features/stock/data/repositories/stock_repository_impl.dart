import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/features/stock/domain/repositories/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  final ApiClient _apiClient;

  StockRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ApiResponse<List<dynamic>>> getStockCounters() async {
    return await _apiClient.get<List<dynamic>>(
      '/get-stock-counters',
      transform: (data) => data is List ? data : [],
    );
  }

  @override
  Future<ApiResponse<dynamic>> bulkCounterChange(Map<String, dynamic> body) async {
    return await _apiClient.post<dynamic>('/bulk-counter-change', body: body);
  }

  @override
  Future<ApiResponse<dynamic>> counterChangeEntry(Map<String, dynamic> body) async {
    return await _apiClient.post<dynamic>('/counter-change-entry', body: body);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getCounterChangeReport(Map<String, dynamic> queryParams) async {
    return await _apiClient.post<List<dynamic>>(
      '/counter-change-report',
      body: queryParams,
      transform: (data) => data is List ? data : [],
    );
  }

  @override
  Future<ApiResponse<List<dynamic>>> getCounterChangeSummary(Map<String, dynamic> queryParams) async {
    return await _apiClient.post<List<dynamic>>(
      '/counter-change-summary',
      body: queryParams,
      transform: (data) => data is List ? data : [],
    );
  }

  @override
  Future<ApiResponse<List<dynamic>>> getLiveStockStatus() async {
    return await _apiClient.get<List<dynamic>>(
      '/stock-status',
      transform: (data) => data is List ? data : [],
    );
  }
}
