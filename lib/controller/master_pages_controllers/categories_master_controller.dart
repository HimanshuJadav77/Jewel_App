import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart'; // Import ImagePicker for XFile
import '../../../service/shared_preference_service.dart';
import '../../models/categorise_model.dart';

class CategoryMasterController {
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  Future<List<Category>?> getCategories(BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return null;
      }
      final response = await http.get(
        Uri.parse('$_baseUrl/get-product-categories'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Get categories response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 200 && responseData['data'] is List) {
          return (responseData['data'] as List)
              .map((item) => Category.fromJson(item))
              .toList();
        } else {
          _showError(context, responseData['message'] ?? 'Failed to load categories.');
          return null;
        }
      } else {
        _showError(context, 'Failed to load categories: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _showError(context, 'Error loading categories: $e');
      return null;
    }
  }

  // Changed parameter type to XFile?
  Future<bool> addCategory(BuildContext context, String title, String description, XFile? imageFile) async {
    if (title.isEmpty) {
      _showError(context, 'Category title cannot be empty.');
      return false;
    }

    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/add-edit-product-category'),
      );

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['title'] = title;
      request.fields['description'] = description;

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name,
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint('Add category response: ${response.statusCode} - $responseBody');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(responseBody);
        if (responseData['status'] == 200) {
          return true;
        } else {
          _showError(context, responseData['message'] ?? 'Failed to add category.');
          return false;
        }
      } else {
        _showError(context, 'Failed to add category: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error adding category: $e');
      return false;
    }
  }

  // Changed parameter type to XFile?
  Future<bool> updateCategory(BuildContext context, String id, String title, String description, XFile? imageFile) async {
    if (id.isEmpty) {
      _showError(context, 'Category ID is required for updating.');
      return false;
    }

    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/add-edit-product-category'),
      );

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['id'] = id;
      request.fields['title'] = title;
      request.fields['description'] = description;

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name,
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint('Update category response: ${response.statusCode} - $responseBody');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(responseBody);
        if (responseData['status'] == 200) {
          return true;
        } else {
          _showError(context, responseData['message'] ?? 'Failed to update category.');
          return false;
        }
      } else {
        _showError(context, 'Failed to update category: ${response.statusCode}');
        return false;
      }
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