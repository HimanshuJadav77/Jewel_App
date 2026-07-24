// ignore_for_file: avoid_print, unused_local_variable, use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';

/// A controller class to handle API calls for adding and editing sizes.
/// This class manages the communication with the backend for the "Size Master" feature.
class SizeMasterApiController {
  // Base URL for API endpoints, inferred from the provided reference code.
  static const String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  // Endpoint for adding or editing a size. The image shows a single endpoint
  // handles both operations based on the presence of an 'id'.
  static const String _addEditSizeEndpoint = '/add-edit-size-master';

  /// Adds a new size or updates an existing one.
  ///
  /// The `id` parameter is optional. If an `id` is provided, the function
  /// will update the existing size with that ID. If `id` is null, a new
  /// size will be added.
  ///
  /// @param context The build context to show snackbars and dialogs.
  /// @param id The ID of the size to update. Null for new sizes.
  /// @param productId The ID of the parent product.
  /// @param subProductId The ID of the parent sub-product.
  /// @param size The size value (e.g., "S", "M", "L" or "32", "34").
  /// @param rate The rate associated with the size.
  Future<bool> addEditSize({
    required BuildContext context,
    int? id,
    required int productId,
     int? subProductId,
    required String size,
    required String rate,
  }) async {
    try {
      // Retrieve the authentication token from shared preferences.
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        const CustomFields().showSnackbar(context, 'Authentication token not found. Please log in again.');
        return false;
      }

      // Construct the request body as a Map.
      final Map<String, dynamic> body = {
        'product_id': productId.toString(),
        'sub_product_id': subProductId.toString(),
        'size': size,
        'rate': rate,
      };

      // If an ID is provided, add it to the body for the update operation.
      if (id != null) {
        body['id'] = id.toString();
      }

      // Make the HTTP POST request to the API endpoint.
      final response = await http.post(
        Uri.parse('$_baseUrl$_addEditSizeEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      // Log the API response for debugging purposes.
      debugPrint('Add/Edit size response: ${response.statusCode} - ${response.body}');

      // Check the response status code for success.
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        // Parse the JSON response to check for a success message.
        final responseData = json.decode(response.body);
        
          const CustomFields().showSnackbar(
            context,
            'Success: ${data['message']}',
          );
          return true;
        
      } else {
        // Handle non-200 status codes.
       const CustomFields().showSnackbar(context, 'Failed to save size: ${data['message']}');
        return false;
      }
    } catch (e) {
      // Catch any exceptions during the API call.
     const CustomFields().showSnackbar(context, 'Error saving size: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> getkarigar(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$AppConfig.apiBaseUrl/get-all-size-masters"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);
    print(data);
    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> karigarList =
      dataList.map((item) => item as Map<String, dynamic>).toList();
      return karigarList;
    } else {
      print("❌ Error during Fetching Karigar List: ${data["message"]}");
      return null;
    }
  }

}


