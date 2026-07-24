import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class CounterChangeSummaryController {
  final ReportsRepositoryImpl _reportsRepo = ReportsRepositoryImpl();

  Future<List<dynamic>?> getSummary(BuildContext context, Map<String, dynamic> filters) async {
    try {
      final res = await _reportsRepo.getCounterChangeSummary(filters);
      return res.success ? res.data : [];
    } catch (e) {
      debugPrint("Error fetching summary: $e");
      return [];
    }
  }

  Future<bool> deleteBunchEntry(BuildContext context, String groupData) async {
    try {
      // Direct API call to maintain backward compatibility for undoing a counter change
      final apiClient = ApiClient();
      final res = await apiClient.post<dynamic>('/delete-bunch-entry', body: {
        'group_data': groupData,
      });
      if (res.success) {
        if (context.mounted) const CustomFields().showSnackbar(context, "✅ Successfully Undone");
        return true;
      } else {
        if (context.mounted) const CustomFields().showSnackbar(context, "❌ ${res.message}");
        return false;
      }
    } catch (e) {
      if (context.mounted) const CustomFields().showSnackbar(context, "❌ Error: $e");
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getCounterChangeReport({
    String? fromDate,
    String? toDate,
    String? counterChangeNumber,
  }) async {
    final res = await _reportsRepo.getCounterChangeSummary({
      if (fromDate != null) 'from_date': fromDate,
      if (toDate != null) 'to_date': toDate,
      if (counterChangeNumber != null) 'counter_change_number': counterChangeNumber,
    });
    if (res.success && res.data != null) {
      return List<Map<String, dynamic>>.from(res.data!);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getCounterChangeDetails({
    BuildContext? context,
    String? fromDate,
    String? toDate,
    String? tagNumber,
    String? listNumber,
    String? customerName,
    String? counterChangeNumber,
  }) async {
    final res = await _reportsRepo.getCounterChangeSummary({
      if (fromDate != null) 'from_date': fromDate,
      if (toDate != null) 'to_date': toDate,
      if (tagNumber != null) 'tag_number': tagNumber,
      if (listNumber != null) 'list_number': listNumber,
      if (customerName != null) 'customer_name': customerName,
      if (counterChangeNumber != null) 'counter_change_number': counterChangeNumber,
    });
    if (res.success && res.data != null) {
      return List<Map<String, dynamic>>.from(res.data!);
    }
    return [];
  }
}


