// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/features/master_data/data/repositories/master_data_repository_impl.dart';
import 'package:bhagwatiadmin/models/categorise_model.dart';

/// CategoryMasterController refactored to use MasterDataRepositoryImpl
class CategoryMasterController {
  final MasterDataRepositoryImpl _repository = MasterDataRepositoryImpl();

  Future<List<Category>?> getCategories(BuildContext context) async {
    try {
      final response = await _repository.getCategories();
      if (response.success && response.data != null) {
        return response.data!
            .map((item) => Category.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _showError(context, response.message.isNotEmpty ? response.message : 'Failed to load categories.');
        return null;
      }
    } catch (e) {
      _showError(context, 'Error loading categories: $e');
      return null;
    }
  }

  Future<bool> addCategory(BuildContext context, String title, String description, XFile? imageFile) async {
    if (title.isEmpty) {
      _showError(context, 'Category title cannot be empty.');
      return false;
    }

    try {
      final response = await _repository.addOrEditCategory(null, title, description, imageFile);
      return response.success;
    } catch (e) {
      _showError(context, 'Error adding category: $e');
      return false;
    }
  }

  Future<bool> updateCategory(BuildContext context, String id, String title, String description, XFile? imageFile) async {
    if (id.isEmpty) {
      _showError(context, 'Category ID is required for updating.');
      return false;
    }

    try {
      final response = await _repository.addOrEditCategory(id, title, description, imageFile);
      return response.success;
    } catch (e) {
      _showError(context, 'Error updating category: $e');
      return false;
    }
  }

  void _showError(BuildContext context, String message) {
    debugPrint('CategoryMasterController Error: $message');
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

