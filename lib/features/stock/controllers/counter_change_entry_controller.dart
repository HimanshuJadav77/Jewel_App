import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/stock/data/repositories/stock_repository_impl.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class CounterChangeEntryController {
  final StockRepositoryImpl _stockRepo = StockRepositoryImpl();

  Future<bool> submitEntry(BuildContext context, Map<String, dynamic> data) async {
    try {
      final res = await _stockRepo.counterChangeEntry(data);
      if (res.success) {
        if (context.mounted) const CustomFields().showSnackbar(context, "✅ Entry Saved");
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

  Future<Map<String, dynamic>> moveProductsToNewCounter(Map<String, dynamic> data, BuildContext context) async {
    try {
      final res = await _stockRepo.counterChangeEntry(data);
      if (res.success) {
        return {"status": 200, "data": res.data};
      }
      return {"status": res.statusCode, "message": res.message};
    } catch (e) {
      return {"status": 500, "message": e.toString()};
    }
  }
}


