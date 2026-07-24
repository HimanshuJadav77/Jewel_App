import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';

abstract class StockRepository extends BaseRepository {
  Future<ApiResponse<List<dynamic>>> getStockCounters();
  Future<ApiResponse<dynamic>> bulkCounterChange(Map<String, dynamic> body);
  Future<ApiResponse<dynamic>> counterChangeEntry(Map<String, dynamic> body);
  Future<ApiResponse<List<dynamic>>> getCounterChangeReport(Map<String, dynamic> queryParams);
  Future<ApiResponse<List<dynamic>>> getCounterChangeSummary(Map<String, dynamic> queryParams);
  Future<ApiResponse<List<dynamic>>> getLiveStockStatus();
}
