import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/stock/data/repositories/stock_repository_impl.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class BulkCounterChangeController {
  final StockRepositoryImpl _stockRepo = StockRepositoryImpl();

  Future<bool> bulkChange(BuildContext context, Map<String, dynamic> data) async {
    try {
      final res = await _stockRepo.bulkCounterChange(data);
      if (res.success) {
        if (context.mounted) const CustomFields().showSnackbar(context, "✅ Bulk Counter Change Successful");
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

  Future<List<Map<String, dynamic>>> getTagList() async {
    final res = await _stockRepo.getLiveStockStatus();
    if (res.success && res.data != null) {
      return List<Map<String, dynamic>>.from(res.data!);
    }
    return [];
  }
}


