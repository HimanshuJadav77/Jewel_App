import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';
import 'global_controller.dart';

class CounterChangeSummaryController {
  /// Undo Counter Change
  /// @params context The BuildContext for showing Snackbars
  /// @return Future<void>
  Future<void> deleteBunchEntry(BuildContext context, String groupId) async {
    final String? token = await SharedPreferenceService().getString("token");

    try {
      final response = await http.post(
        Uri.parse("$api_url/undo-counter-data"), // Example new endpoint
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token",
        },
        body: {"bluck_number": groupId.toString()},
      );
      final data = jsonDecode(response.body);
      if (data["status"] == 200) {
        const CustomFields().showSnackbar(
          context,
          "Counter Undo SuccessFully",
        );
      } else {
        const CustomFields().showSnackbar(context, "${data["message"]}");
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, e.toString());
    }
  }

  /// Get Counter Change Report
  /// @params fromDate The start date for the report in 'YYYY-MM-DD' format
  /// @params toDate The end date for the report in 'YYYY-MM-DD' format
  /// @return Future<List<Map<String, dynamic>>>
  /// @throws Exception if the API request fails or returns an error status
  /// @throws http.ClientException if there's an issue with the HTTP request
  Future<List<Map<String, dynamic>>> getCounterChangeReport({
    required String fromDate,
    required String toDate,
  }) async {
    final String? token = await SharedPreferenceService().getString("token");
    print("///////////////////$fromDate , $toDate");
    final Uri uri = Uri.parse(
      "$api_url/counter-change-summary?from_date=$fromDate&to_date=$toDate",
    );

    final response = await http.get(
      uri,
      headers: {
        "Accept": "application/json",
        "authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);
    print(response.statusCode);
    print(data);

    if (data["status"] == 200 && data["data"] is List) {
      return List<Map<String, dynamic>>.from(data["data"]);
    } else {
      throw Exception("Failed to load report data");
    }
  }

  Future<List<Map<String, dynamic>>> getCounterChangeDetails({
    required BuildContext context,
    required String counterChangeNumber,
  }) async {
    final String? token = await SharedPreferenceService().getString("token");
    try {
      final response = await http.post(
        Uri.parse("$api_url/get-tags-counter-change-number"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token",
        },
        body: {"counter_change_number": counterChangeNumber},
      );

      final data = jsonDecode(response.body);
      if (data["status"] == 200 && data["data"] is List) {
        return List<Map<String, dynamic>>.from(data["data"]);
      } else {
        const CustomFields().showSnackbar(context, "${data["message"]}");
        throw Exception("Failed to load counter change details");
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, e.toString());
      throw Exception("Error fetching counter change details: $e");
    }
  }
}
