// ignore_for_file: unused_field, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart'; // Ensure this path is correct

class StoneColorMasterController {
  // Base URL for API endpoints (consistent with other masters)
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  // Endpoints
  static const String _getStoneColorsEndpoint = '/get-stone-colors'; // Assuming this endpoint exists
  static const String _addEditStoneColorEndpoint = '/add-edit-stone-color';


  /// Adds a new stone color with the given name
  Future<bool> addStoneColor(BuildContext context, String name) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditStoneColorEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'name': name}, // 'name' as per your API image
      );

      debugPrint('Add stone color response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to add stone color: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error adding stone color: $e');
      return false;
    }
  }

  /// Updates an existing stone color
  Future<bool> updateStoneColor(BuildContext context, String id, String name) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditStoneColorEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'id': id,
          'name': name, // 'name' as per your API image
        },
      );

      debugPrint('Update stone color response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to update stone color: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error updating stone color: $e');
      return false;
    }
  }

  /// Shows an error message to the user
  void _showError(BuildContext context, String message) {
    debugPrint('StoneColorMasterController Error: $message');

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


