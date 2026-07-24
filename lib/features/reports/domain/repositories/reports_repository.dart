import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';

abstract class ReportsRepository extends BaseRepository {
  Future<ApiResponse<List<dynamic>>> getCounterChangeReport(Map<String, dynamic> filterData);
  Future<ApiResponse<List<dynamic>>> getCounterChangeSummary(Map<String, dynamic> filterData);
}
