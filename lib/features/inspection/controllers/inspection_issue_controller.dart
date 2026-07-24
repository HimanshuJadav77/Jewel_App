// ignore_for_file: use_build_context_synchronously, avoid_print, camel_case_types

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class inspectionIssueController {
  Future<List<Map<String, dynamic>>?> getCustome(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    try {
      final response = await http.get(
        Uri.parse("$AppConfig.apiBaseUrl/get-customer-list"),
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

  Future<Map<String, dynamic>> getTagList(String tagNoController) async {
    final String? token = await SharedPreferenceService().getString("token");

    final response = await http.post(
      Uri.parse("$AppConfig.apiBaseUrl/get-product-tag-detail"),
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

  Future<Map<String, dynamic>?> saveInspectionIssue(
      String customerId, List<String> tagIds, BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");

    try {
      final response = await http.post(
        Uri.parse("$AppConfig.apiBaseUrl/add-inspection-issue"),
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
    String baseUrl = '$AppConfig.apiBaseUrl/get-inspection-issues';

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
