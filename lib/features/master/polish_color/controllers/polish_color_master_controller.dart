// ignore_for_file: use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';

class PolishColorMasterController {
  // Base URL for API endpoints (consistent with other masters)
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  // Endpoints
  static const String _getPolishColorsEndpoint = '/get-polish-colors'; // Assuming this endpoint exists
  static const String _addEditPolishColorEndpoint = '/add-edit-polish-color';


  /// Fetches all polish colors
  Future<List<Map<String, dynamic>>?> getPolishColors(BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return null;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl$_getPolishColorsEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Get polish colors response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == true && responseData['data'] is List) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          _showError(context, 'Failed to fetch polish colors: ${responseData['message'] ?? 'Unknown error'}');
          return null;
        }
      } else {
        _showError(context, 'Failed to fetch polish colors: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _showError(context, 'Error fetching polish colors: $e');
      return null;
    }
  }

  /// Adds a new polish color with the given name
  Future<bool> addPolishColor(BuildContext context, String name) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditPolishColorEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'name': name}, // 'name' as per your API image
      );

      debugPrint('Add polish color response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to add polish color: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error adding polish color: $e');
      return false;
    }
  }

  /// Updates an existing polish color
  Future<bool> updatePolishColor(BuildContext context, String id, String name) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditPolishColorEndpoint'),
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

      debugPrint('Update polish color response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to update polish color: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error updating polish color: $e');
      return false;
    }
  }

  /// Shows an error message to the user
  void _showError(BuildContext context, String message) {
    debugPrint('PolishColorMasterController Error: $message');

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


