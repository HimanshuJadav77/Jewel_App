import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';

abstract class DashboardRepository extends BaseRepository {
  Future<ApiResponse<Map<String, dynamic>>> getDashboardMetrics();
  Future<ApiResponse<Map<String, dynamic>>> getGoldRates();
}
