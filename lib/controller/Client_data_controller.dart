import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';
import 'global_controller.dart';

/// Controller for managing client data
class ClientDataController {
  /// API URL to fetch all customers
  /// This URL is used to retrieve a list of all customer accounts.
  /// It requires a valid bearer token for authorization.
  /// Returns a list of customer data or an empty list on failure.
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<dynamic>> A list of customer data
  /// Throws an error if the request fails or if the token is invalid.
  /// Fetch all customers from the API
  Future<List<dynamic>> fetchCustomers(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    try {
      final response = await http.get(
        Uri.parse("$api_url/get-all-accounts"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final body = json.decode(response.body);
      if (response.statusCode == 200) {
        return body['data'];
      } else {
        const CustomFields()
            .showSnackbar(context, '❌ Failed: ${body['message']}');
        return [];
      }
    } catch (e) {
      print("❌ Error fetching customers: $e");
      const CustomFields().showSnackbar(context, '❌ Error fetching customers.');
      return [];
    }
  }

  final String deleteUrl = "$api_url/delete-account";

  /// Delete customer using API
  Future<void> deleteCustomer({
    required BuildContext context,
    required int customerId,
    required VoidCallback onSuccess,
  }) async {
    final token = await SharedPreferenceService().getString("token");

    try {
      final response = await http.post(
        Uri.parse(deleteUrl),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {
          "id": customerId.toString(),
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200 && body['status'] == 200) {
        const CustomFields().showSnackbar(
            context, "✅ ${body['message'] ?? 'Deleted Successfully'}");
        onSuccess();
      } else {
        const CustomFields()
            .showSnackbar(context, "❌ ${body['message'] ?? 'Delete Failed'}");
      }
    } catch (e) {
      print("❌ Delete API error: $e");
      const CustomFields().showSnackbar(context, "❌ Something went wrong");
    }
  }
}
