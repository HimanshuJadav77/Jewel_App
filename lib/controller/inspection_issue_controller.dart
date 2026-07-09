import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'global_controller.dart';
import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';

class inspectionIssueController {
  /// Fetches a list of all customers.
  ///
  /// This method makes an authenticated GET request to the server to retrieve
  /// all customers.
  ///
  /// Returns:
  ///   A [Future] that completes with a [List] of [Map] objects, where each map
  ///   contains customer information. Returns null if the request fails or if no data is available.
  ///
  /// Throws:
  ///   - [http.ClientException] if the connection to the server fails
  ///   - [FormatException] if the response body is not valid JSON
  Future<List<Map<String, dynamic>>?> getCustome(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    try {
      final response = await http.get(
        Uri.parse("$api_url/get-customer-list"),
        headers: {"Accept": "application/json", "authorization": "Bearer $token"},
      );

      final data = jsonDecode(response.body);
      if (data["status"] == 200 && data["data"] is List) {
        List<dynamic> dataList = data["data"];
        List<Map<String, dynamic>> customerList =
            dataList.map((item) => item as Map<String, dynamic>).toList();
        return customerList;
      } else {
        print("❌ Error during Fetching Customer List: ${data["message"]}");
        const CustomFields().showSnackbar(context, "Error fetching customer list.");
        return null;
      }
    } catch (e) {
      print("❌ Exception during Fetching Customer List: $e");
      const CustomFields().showSnackbar(context, "Error fetching customer list: $e");
      return null;
    }
  }

  /// Fetches a list of all products with their current counter information.
  ///
  /// This method makes an authenticated POST request to the server to retrieve
  /// product details based on the provided tag number.
  ///
  /// Parameters:
  /// - `tagNoController`: The tag number to fetch details for.
  ///
  /// Returns:
  ///   A [Future] that completes with a [Map] containing the tag details.
  ///   Returns an empty map if the request fails or if no data is available.
  ///
  /// Throws:
  ///   - [http.ClientException] if the connection to the server fails
  ///   - [FormatException] if the response body is not valid JSON
  Future<Map<String, dynamic>> getTagList(String tagNoController) async {
    final String? token = await SharedPreferenceService().getString("token");

    final response = await http.post(
      Uri.parse("$api_url/get-product-tag-detail"),
      body: {
        'tag_number': tagNoController.toString(),
      },
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);
    if (data["status"] == 200) {
      Map<String, dynamic> dataMap = data;
      return dataMap;
    } else {
      print("❌ Error during Fetching Tags List: ${data["message"]}");
      return {};
    }
  }

  /// Saves an inspection issue to the server.
  ///
  /// This method makes an authenticated POST request to the server to save an inspection issue.
  ///
  /// Parameters:
  /// - `customerId`: The ID of the customer to which the inspection issue belongs.
  /// - `tagIds`: A list of tag IDs associated with the inspection issue.
  /// - `context`: The BuildContext for showing snackbar messages.
  ///
  /// Returns:
  ///   A [Future] that completes with a [Map] containing the response data.
  ///   Returns null if the request fails.
  ///
  /// Throws:
  ///   - [http.ClientException] if the connection to the server fails
  ///   - [FormatException] if the response body is not valid JSON
  Future<Map<String, dynamic>?> saveInspectionIssue(
      String customerId, List<String> tagIds, BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");

    try {
      final response = await http.post(
        Uri.parse("$api_url/add-inspection-issue"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token",
        },
        body: {
          "customer_id": customerId,
          "tag_numbers": jsonEncode(tagIds.toList())
        },
      );

      final data = jsonDecode(response.body);
      print("Save Inspection Issue API Response: $data");

      if (response.statusCode == 200) {
        const CustomFields().showSnackbar(context, "${data["message"]}");
        return data;
      } else {
        const CustomFields().showSnackbar(context, "❌ ${data["message"]}");
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "❌ Exception: $e");
      return null;
    }
  }

  /// Fetches filtered inspection issues based on provided parameters.
  ///
  /// This method makes an authenticated GET request to the server to retrieve
  /// inspection issues filtered by customer ID, tag number, list number,
  /// inspection receipt number, inspection issue number, and stock counter ID.
  ///
  /// Parameters:
  /// - `context`: The BuildContext for showing snackbar messages.
  /// - `customerId`: The ID of the customer (optional).
  /// - `tagNumber`: The tag number to filter by (optional).
  /// - `listNumber`: The list number to filter by (optional).
  /// - `inspectionReceiptNumber`: The inspection receipt number to filter by (optional).
  /// - `inspectionIssueNumber`: The inspection issue number to filter by (optional).
  /// - `stockCounterId`: The stock counter ID to filter by (optional).
  ///
  /// Returns:
  ///   A [Future] that completes with a [Map] containing the response data.
  ///   Returns null if the request fails or if no data is available.
  ///
  /// Throws:
  ///   - [http.ClientException] if the connection to the server fails
  ///   - [FormatException] if the response body is not valid JSON
  Future<Map<String, dynamic>?> fetchFilteredInspections(
      BuildContext context, {
        String? customerId,
        String? tagNumber,
        String? listNumber,
        String? inspectionReceiptNumber,
        String? inspectionIssueNumber,
        String? stockCounterId,
      }) async {
    final String? token = await SharedPreferenceService().getString("token");
    String baseUrl = '$api_url/get-inspection-issues';

    Map<String, String> params = {};
    if (customerId != null && customerId.isNotEmpty) {
      params['customer_id'] = customerId;
    }
    if (tagNumber != null && tagNumber.isNotEmpty) {
      params['tag_number'] = tagNumber;
    }
    if (listNumber != null && listNumber.isNotEmpty) {
      params['list_number'] = listNumber;
    }
    if (inspectionReceiptNumber != null && inspectionReceiptNumber.isNotEmpty) {
      params['inspection_receipt_number'] = inspectionReceiptNumber;
    }
    if (inspectionIssueNumber != null && inspectionIssueNumber.isNotEmpty) {
      params['inspection_issue_number'] = inspectionIssueNumber;
    }
    if (stockCounterId != null && stockCounterId.isNotEmpty) {
      params['stock_counter_id'] = stockCounterId;
    }

    String queryString = Uri(queryParameters: params).query;
    String url = queryString.isEmpty ? baseUrl : '$baseUrl?$queryString';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token"
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['status'] == 200) {
          return data;
        } else {
          const CustomFields().showSnackbar(context, "No records found.");
          return null;
        }
      } else {
        const CustomFields().showSnackbar(context, "Failed to fetch data: ${data["message"]}");
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "Error fetching data: $e");
      return null;
    }
  }
}