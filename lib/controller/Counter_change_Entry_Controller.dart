import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';
import 'global_controller.dart';

class CounterChangeEntryController {
  /// Sends selected tag IDs and new stock counter ID to the API
  /// This method is for *fetching* details based on tag numbers.

  /// NEW METHOD: Sends selected tag IDs and the new stock counter ID to an API
  /// specifically for moving products to a new counter.

  Future<Map<String, dynamic>> moveProductsToNewCounter(
    Map<String, dynamic> newCounterData,
    BuildContext context,
  ) async {
    final String? token = await SharedPreferenceService().getString("token");

    try {
      final response = await http.post(
        Uri.parse("$api_url/move-products-to-counter"), // Example new endpoint
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token",
        },
        body: {
          "ids": jsonEncode(newCounterData["ids"].toList()),
          "stock_counter_id": newCounterData["stock_counter_id"],
        },
      );
      final data = jsonDecode(response.body);
      if (data["status"] == 200) {
        return data;
      } else {
        const CustomFields().showSnackbar(context, "${data["message"]}");
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, e.toString());
    }
    return {};
  }
}
