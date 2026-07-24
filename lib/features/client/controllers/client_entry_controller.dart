// ignore_for_file: use_build_context_synchronously, avoid_print

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';

/// Controller for managing client entry data
class ClientEntryController {
  Future<List<Map<String, dynamic>>?> getHonorifics(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$AppConfig.apiBaseUrl/get-honorifics"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);

    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> honorificsList =
          dataList.map((item) => item as Map<String, dynamic>).toList();
      return honorificsList;
    } else {
      const CustomFields().showSnackbar(
          context, "❌ Error during Fetching Honorifics: ${data["message"]}");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getAccountGroups(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");

    final response = await http.get(
      Uri.parse("$AppConfig.apiBaseUrl/get-account-group-type"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);

    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];
      List<Map<String, dynamic>> accountGroupsList =
          dataList.map((item) => item as Map<String, dynamic>).toList();
      return accountGroupsList;
    } else {
      const CustomFields().showSnackbar(context,
          "❌ Error during Fetching account Groups List: ${data["message"]}");
      return null;
    }
  }

  Future<List<dynamic>?> getStates(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$AppConfig.apiBaseUrl/get-states"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (data["status"] == 200 && data["data"] != null) {
      List<dynamic> states = data["data"];
      return states;
    } else {
      const CustomFields().showSnackbar(
        context,
        "❌ Error during Fetching States: ${data["message"]}",
      );
      return null;
    }
  }

  Future<bool> saveClient(
      Map<String, dynamic> clientData, BuildContext context, String? id) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      
      if (id != null) {
        clientData['id'] = id;
      }
    
      final response = await http.post(
        Uri.parse("$AppConfig.apiBaseUrl/add-edit-account"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: clientData,
      );

      final data = jsonDecode(response.body);
      if (data["status"] == 200) {
        const CustomFields().showSnackbar(context, data["message"]);
        return false;
      } else {
        const CustomFields().showSnackbar(context, "❌ Error: ${data["message"]}");
        return true;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "❌ Exception: $e");
      return true;
    }
  }

  Future<List<dynamic>?> getCitiesByStateId(
      int stateId, BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");

      final response = await http.post(
        Uri.parse("$AppConfig.apiBaseUrl/get-cities"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {
          "state_id": stateId.toString(),
        },
      );

      final data = jsonDecode(response.body);

      if (data["status"] == 200) {
        return data["data"];
      } else {
        const CustomFields()
            .showSnackbar(context, "❌ Error: ${data["message"]}");
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "❌ Exception: $e");
      return null;
    }
  }
}
