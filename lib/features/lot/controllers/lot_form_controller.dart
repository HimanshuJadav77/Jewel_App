import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/lot_management/data/repositories/lot_repository_impl.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

/// Legacy LotFormController proxying LotRepositoryImpl for backward compatibility.
class LotFormController {
  final LotRepositoryImpl _lotRepo = LotRepositoryImpl();

  Future<List<Map<String, dynamic>>?> getkarigar(BuildContext context) async {
    final res = await _lotRepo.getKarigars();
    return res.success ? res.data : null;
  }

  Future<List<Map<String, dynamic>>?> getkarigarSuppier(BuildContext context) async {
    final res = await _lotRepo.getKarigarSuppliers();
    return res.success ? res.data : null;
  }

  Future<List<Map<String, dynamic>>?> getstockcounter(BuildContext context) async {
    final res = await _lotRepo.getStockCounters();
    return res.success ? res.data : null;
  }

  Future<List<Map<String, dynamic>>?> getproducttype(BuildContext context) async {
    final res = await _lotRepo.getProductTypes();
    return res.success ? res.data : null;
  }

  Future<List<Map<String, dynamic>>?> getproduct(BuildContext context) async {
    final res = await _lotRepo.getAllProducts();
    return res.success ? res.data : null;
  }

  Future<Map<String, dynamic>?> saveLotForm(Map<String, dynamic> lotFormData, BuildContext context) async {
    try {
      final res = await _lotRepo.saveLotForm(lotFormData);
      if (res.success && res.data != null) {
        if (context.mounted) const CustomFields().showSnackbar(context, "✅ ${res.message}");
        return res.data;
      } else {
        if (context.mounted) const CustomFields().showSnackbar(context, "❌ ${res.message}");
        return null;
      }
    } catch (e) {
      if (context.mounted) const CustomFields().showSnackbar(context, "❌ Exception: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getQCById(BuildContext context) async {
    final res = await _lotRepo.getQCList();
    return res.success ? res.data : null;
  }
}


