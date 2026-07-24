// ignore_for_file: unused_field, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';

class ProductTypeMasterController {
  // Base URL for API endpoints
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';
  
  // Endpoints
  static const String _getProductTypesEndpoint = '/get-product-types';
  static const String _addEditProductTypeEndpoint = '/add-edit-product-type';
  

  /// Adds a new product type with the given title
  Future<bool> addProductType(BuildContext context, String title) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditProductTypeEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'title': title},
      );

      debugPrint('Add product type response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to add product type: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error adding product type: $e');
      return false;
    }
  }

  /// Updates an existing product type
  Future<bool> updateProductType(BuildContext context, String id, String title) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditProductTypeEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'id': id,
          'title': title,
        },
      );

      debugPrint('Update product type response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to update product type: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error updating product type: $e');
      return false;
    }
  }

  /// Shows an error message to the user
  void _showError(BuildContext context, String message) {
    debugPrint('ProductTypeMasterController Error: $message');
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('An error occurred. Please try again.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Details',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Error Details'),
                  content: SingleChildScrollView(
                    child: Text(message),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }
  }
}


