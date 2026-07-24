// ignore_for_file: non_constant_identifier_names, use_build_context_synchronously
// karat_master_controller.dart
import 'dart:convert';
import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class KaratMasterController {
  final String baseUrl = AppConfig.apiBaseUrl;

  /// Fetches product karats from the API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @return A list of karat data or null if the request fails.
  Future<List<Map<String, dynamic>>?> getKarats(BuildContext context) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/get-product-karats');

      final response = await http.get(
        URL,
        headers: {
          'Accept': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
      );

      final responseData = jsonDecode(response.body);
      if (responseData['data'] != null) {
        return List<Map<String, dynamic>>.from(responseData['data']);
      } else {
        customFields.showSnackbar(
            context, responseData['message'] ?? 'No karats found.');
        return null;
      }

    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Adds or edits a product karat via API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param title The title of the karat.
  /// @param id The ID of the karat to update (optional, null for new karats).
  /// @return true if successful, otherwise false.
  Future<bool> addEditKarat(BuildContext context, String title,
      {int? id}) async {
    const CustomFields customFields = CustomFields();

    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/add-edit-product-karats');

      final response = await http.post(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
        body: jsonEncode({
          if (id != null) 'id': id,
          'title': title,
        }),
      );

      final responseData = jsonDecode(response.body);
      if (responseData['status'] == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return false;
    }
  }
}


