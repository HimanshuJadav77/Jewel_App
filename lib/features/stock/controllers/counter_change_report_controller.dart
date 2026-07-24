import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/reports/data/repositories/reports_repository_impl.dart';

class CounterChangeReportController {
  final ReportsRepositoryImpl _reportsRepo = ReportsRepositoryImpl();

  Future<List<dynamic>?> getReport(BuildContext context, Map<String, dynamic> filters) async {
    try {
      final res = await _reportsRepo.getCounterChangeReport(filters);
      return res.success ? res.data : [];
    } catch (e) {
      debugPrint("Error fetching report: $e");
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCounterChangeReport({
    String? fromDate,
    String? toDate,
    String? counterChangeNumber,
  }) async {
    final res = await _reportsRepo.getCounterChangeReport({
      if (fromDate != null) 'from_date': fromDate,
      if (toDate != null) 'to_date': toDate,
      if (counterChangeNumber != null) 'counter_change_number': counterChangeNumber,
    });
    if (res.success && res.data != null) {
      return List<Map<String, dynamic>>.from(res.data!);
    }
    return [];
  }
}


