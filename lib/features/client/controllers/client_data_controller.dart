// ignore_for_file: use_build_context_synchronously, avoid_print

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';

/// Controller for managing client data
class ClientDataController {
  /// Fetch all customers from the API
  Future<List<dynamic>> fetchCustomers(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    try {
      final response = await http.get(
        Uri.parse("$AppConfig.apiBaseUrl/get-all-accounts"),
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
      const CustomFields().showSnackbar(context, '❌ Error fetching customers.');
      return [];
    }
  }

  final String deleteUrl = "$AppConfig.apiBaseUrl/delete-account";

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
      const CustomFields().showSnackbar(context, "❌ Something went wrong");
    }
  }
}
