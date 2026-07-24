// ignore_for_file: non_constant_identifier_names, use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';


class DesignMasterListController {
  final String baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  /// Fetches a list of design master entries from the API with optional filters.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param productId The ID of the product to filter by.
  /// @param subProductId The ID of the sub-product to filter by.
  /// @param karigarId The ID of the karigar to filter by.
  /// @param polishColorId The ID of the polish color to filter by.
  /// @param stoneColorId The ID of the stone color to filter by.
  /// @param designNumber The design number to filter by.
  /// @return A list of design master data or null if the request fails.
  Future<List<Map<String, dynamic>>?> getDesignMasters({
    required BuildContext context,
    int? productId,
    int? subProductId,
    int? karigarId,
    int? polishColorId,
    int? stoneColorId,
    String? designNumber,
  }) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");

      // Build the URL with query parameters
      Map<String, dynamic> queryParams = {};
      if (productId != null) {
        queryParams['product_id'] = productId.toString();
      }
      if (subProductId != null) {
        queryParams['sub_product_id'] = subProductId.toString();
      }
      if (karigarId != null) {
        queryParams['karigar_id'] = karigarId.toString();
      }
      if (polishColorId != null) {
        queryParams['polish_color_id'] = polishColorId.toString();
      }
      if (stoneColorId != null) {
        queryParams['stone_color_id'] = stoneColorId.toString();
      }
      if (designNumber != null && designNumber.isNotEmpty) {
        queryParams['design_number'] = designNumber;
      }

      final Uri uri = Uri.parse('$baseUrl/get-all-design-master').replace(queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));

      final response = await http.get(
        uri,
        headers: {
          if (token != null) 'authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 200 && responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          customFields.showSnackbar(
              context, responseData['message'] ?? 'No designs found.');
          return []; // Return empty list on no designs found
        }
      } else {
        customFields.showSnackbar(
            context, 'Failed to fetch design masters: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Updates a design master entry via API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param designData A map containing the design data to be updated.
  /// @return A boolean indicating success or failure.
  Future<bool> updateDesignMaster({
    required BuildContext context,
    required Map<String, dynamic> designData,
  }) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/update-design-master');

      final response = await http.put(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'authorization': 'Bearer $token',
        },
        body: jsonEncode(designData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 200) {
        customFields.showSnackbar(
            context, responseData['message'] ?? 'Design updated successfully.');
        return true;
      } else {
        customFields.showSnackbar(
            context, responseData['message'] ?? 'Failed to update design.');
        return false;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return false;
    }
  }

  /// Deletes a design master entry via API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param id The ID of the design to be deleted.
  /// @return A boolean indicating success or failure.
  Future<bool> deleteDesignMaster({
    required BuildContext context,
    required int id,
  }) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final Uri uri = Uri.parse('$baseUrl/delete-design-master');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'id': id,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 200) {
        customFields.showSnackbar(
            context, responseData['message'] ?? 'Design deleted successfully.');
        return true;
      } else {
        customFields.showSnackbar(
            context, responseData['message'] ?? 'Failed to delete design.');
        return false;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return false;
    }
  }
}

