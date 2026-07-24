import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/features/lot_management/data/repositories/lot_repository_impl.dart';
import 'package:bhagwatiadmin/features/master_data/data/repositories/master_data_repository_impl.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

/// Legacy LotTagController proxying LotRepositoryImpl for backward compatibility.
class LotTagController {
  final LotRepositoryImpl _lotRepo = LotRepositoryImpl();
  final MasterDataRepositoryImpl _masterRepo = MasterDataRepositoryImpl();

  Future<Map<String, dynamic>?> saveLotTag({
    required String productId,
    required String designNumber,
    required String karigar,
    required String productType,
    required String itemName,
    required String netWeight,
    String? rate,
    required Map<String, dynamic> lotFormData,
    required BuildContext context,
    XFile? pickedFile,
  }) async {
    try {
      final res = await _lotRepo.saveTag(lotFormData, pickedFile);
      if (res.success && res.data != null) {
        if (context.mounted) const CustomFields().showSnackbar(context, res.message);
        return res.data;
      } else {
        if (context.mounted) const CustomFields().showSnackbar(context, "❌ Error: ${res.message}");
        return null;
      }
    } catch (e) {
      if (context.mounted) const CustomFields().showSnackbar(context, "$e");
      return null;
    }
  }

  Future<void> sendTagToPrint({required Map<String, dynamic> tagData}) async {
    await _lotRepo.sendTagToPrint(tagData);
  }

  Future<List<Map<String, dynamic>>?> getSubProducts(BuildContext context, int productId) async {
    final res = await _masterRepo.getSubProducts();
    return res.success && res.data != null ? List<Map<String, dynamic>>.from(res.data!) : null;
  }

  Future<List<Map<String, dynamic>>?> getDesignMaster(
    BuildContext context,
    int productId,
    int subProductId,
  ) async {
    return [];
  }
}


