import 'package:bhagwatiadmin/core/base/base_controller.dart';
import 'package:bhagwatiadmin/features/dashboard/repositories/dashboard_repository_impl.dart';
import 'package:bhagwatiadmin/features/dashboard/repositories/dashboard_repository.dart';

class DashboardController extends BaseController {
  final DashboardRepository _repository;
  Map<String, dynamic> _metrics = {};
  Map<String, dynamic> _goldRates = {};

  DashboardController({DashboardRepository? repository})
      : _repository = repository ?? DashboardRepositoryImpl();

  Map<String, dynamic> get metrics => _metrics;
  Map<String, dynamic> get goldRates => _goldRates;

  Future<void> loadDashboardData() async {
    setLoading();
    try {
      final metricsRes = await _repository.getDashboardMetrics();
      final ratesRes = await _repository.getGoldRates();

      if (metricsRes.success && metricsRes.data != null) {
        _metrics = metricsRes.data!;
      }
      if (ratesRes.success && ratesRes.data != null) {
        _goldRates = ratesRes.data!;
      }

      setSuccess();
    } catch (e) {
      setError(e.toString());
    }
  }
}
