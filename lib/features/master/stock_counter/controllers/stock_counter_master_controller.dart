// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/features/master_data/data/repositories/master_data_repository_impl.dart';

/// StockCounterMasterController refactored to use MasterDataRepositoryImpl
class StockCounterMasterController {
  final MasterDataRepositoryImpl _repository = MasterDataRepositoryImpl();

  Future<bool> addStockCounter(BuildContext context, String title) async {
    try {
      final response = await _repository.addOrEditStockCounter(null, title);
      return response.success;
    } catch (e) {
      _showError(context, 'Error adding counter: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> getStockCounters(BuildContext context) async {
    try {
      final response = await _repository.getStockCounters();
      if (response.success && response.data != null) {
        return List<Map<String, dynamic>>.from(response.data!);
      }
    } catch (e) {
      _showError(context, 'Error: $e');
      return null;
    }
    return null;
  }

  Future<bool> updateStockCounter(BuildContext context, String id, String title) async {
    try {
      final response = await _repository.addOrEditStockCounter(id, title);
      return response.success;
    } catch (e) {
      _showError(context, 'Error updating counter: $e');
      return false;
    }
  }

  void _showError(BuildContext context, String message) {
    debugPrint('StockCounterMasterController Error: $message');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

