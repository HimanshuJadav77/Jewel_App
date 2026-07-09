import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../service/shared_preference_service.dart';

class StockCounterMasterController {
  // Base URL for API endpoints
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';
  
  // Endpoints
  static const String _getStockCountersEndpoint = '/get-stock-counters';
  static const String _addEditStockCounterEndpoint = '/add-edit-stock-counter';
  /// Adds a new stock counter with the given title
  Future<bool> addStockCounter(BuildContext context, String title) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditStockCounterEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'title': title},
      );

      debugPrint('Add counter response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to add stock counter: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error adding counter: $e');
      return false;
    }
  }

  // Fetch all stock counters
  Future<List<Map<String, dynamic>>?> getStockCounters(BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return null;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl$_getStockCountersEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      debugPrint('Get stock counters response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success' && responseData['data'] is List) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        }
      }
    } catch (e) {
      _showError(context, 'Error: $e');
      return null;
    }
    return null;
  }



  // Update an existing stock counter
  Future<bool> updateStockCounter(BuildContext context, String id, String title) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        _showError(context, 'Authentication required');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditStockCounterEndpoint'),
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

      debugPrint('Update counter response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _showError(context, 'Failed to update stock counter: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _showError(context, 'Error updating counter: $e');
      return false;
    }
  }

  /// Shows an error message to the user
  void _showError(BuildContext context, String message) {
    debugPrint('StockCounterMasterController Error: $message');
    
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