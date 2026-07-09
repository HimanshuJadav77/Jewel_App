import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';
import 'global_controller.dart';

class LotFormController {
  // Corrected endpoint

  /// Fetches the list of karigars
  /// @returns A list of karigar data
  /// @throws An error if the request fails
  /// @throws An error if the token is invalid
  /// @throws An error if the request fails
  Future<List<Map<String, dynamic>>?> getkarigar(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-karigar-list"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);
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
  Future<List<Map<String, dynamic>>?> getkarigarSuppier(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-karigar-supplier-list"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);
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

  /// Fetches the list of stock counters
  /// @returns A list of stock counter data
  /// @throws An error if the request fails
  /// @throws An error if the token is invalid
  /// @throws An error if the request fails
  Future<List<Map<String, dynamic>>?> getstockcounter(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-stock-counters"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);
    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> karigarList =
          dataList.map((item) => item as Map<String, dynamic>).toList();
      return karigarList;
    } else {
      print("❌ Error during Fetching stock counter List: ${data["message"]}");
      return null;
    }
  }

  /// Fetches the list of product types
  /// @returns A list of product type data
  /// @throws An error if the request fails
  /// @throws An error if the token is invalid
  /// @throws An error if the request fails
  Future<List<Map<String, dynamic>>?> getproducttype(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-product-types"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);
    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> karigarList =
          dataList.map((item) => item as Map<String, dynamic>).toList();
      return karigarList;
    } else {
      print("❌ Error during Fetching product type List: ${data["message"]}");
      return null;
    }
  }

  /// Fetches the list of product types
  /// @returns A list of product type data
  /// @throws An error if the request fails
  /// @throws An error if the token is invalid
  /// @throws An error if the request fails
  Future<List<Map<String, dynamic>>?> getproduct(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-all-products"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);
    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> karigarList =
          dataList.map((item) => item as Map<String, dynamic>).toList();
      return karigarList;
    } else {
      print("❌ Error during Fetching product type List: ${data["message"]}");
      return null;
    }
  }

  /// Fetches the list of product types
  /// @returns A list of product type data
  /// @throws An error if the request fails
  /// @throws An error if the token is invalid
  /// @throws An error if the request fails
  Future<Map<String, dynamic>?> saveLotForm(
      Map<String, dynamic> lotFormData, BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");

      if (token == null) {
        const CustomFields().showSnackbar(
          context,
          "❌ Authentication token missing. Please log in again.",
        );
        return null;
      }

      final response = await http.post(
        Uri.parse("$api_url/add-edit-lot-form"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "authorization": "Bearer $token",
        },
        body: jsonEncode(lotFormData),
      );

      final data = jsonDecode(response.body);
      print("📦 Lot Form API Response: $data");

      if (response.statusCode == 200 && data["status"] == 200) {
        if (data["data"] != null && data["data"]["lot_no"] != null) {
          print("✅ Lot Number Created: ${data["data"]["lot_no"]}");
        }

        const CustomFields().showSnackbar(context, "✅ ${data["message"]}");
        return data["data"]; // Return the full data map (includes lot_no)
      } else {
        String errorMessage = data["message"] ?? "Something went wrong.";
        const CustomFields().showSnackbar(context, "❌ $errorMessage");
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "❌ Exception: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getQCById(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-qc-list"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);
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
