import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import '../utils/custom_fields.dart';
import 'global_controller.dart';

/// Controller for managing client entry data
class ClientEntryController {
  /// Fetch the list of karigars from the API
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<Map<String, dynamic>>?> A list of karigar data or null on failure
  /// Throws an error if the request fails or if the token is invalid.
  /// Fetch all karigars from the API
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<Map<String, dynamic>>?> A list of karigar data or null on failure
  /// Throws an error if the request fails or if the token is invalid.
  Future<List<Map<String, dynamic>>?> getHonorifics(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-honorifics"),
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
      print(data["message"]);
      return null;
    }
  }

  /// Fetch account groups from the API
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<Map<String, dynamic>>?> A list of account group data or null on failure
  /// Throws an error if the request fails or if the token is invalid.
  Future<List<Map<String, dynamic>>?> getAccountGroups(
      BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");

    final response = await http.get(
      Uri.parse("$api_url/get-account-group-type"),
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

  /// Fetch states from the API
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<dynamic>?> A list of state data or null on failure
  /// Throws an error if the request fails or if the token is invalid.
  Future<List<dynamic>?> getStates(BuildContext context) async {
    final String? token = await SharedPreferenceService().getString("token");
    final response = await http.get(
      Uri.parse("$api_url/get-states"),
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

  /// Save or update client data using the API
  /// @param clientData The data of the client to be saved or updated
  /// @param context The BuildContext for showing Snackbars
  /// @param id The ID of the client to update (null for new client)
  /// @return Future<bool> Returns true if there was an error, false on success
  Future<bool> saveClient(
      Map<String, dynamic> clientData, BuildContext context, String id) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      
      // Add the id to the request if it's an update
      clientData['id'] = id;
    
      final response = await http.post(
        Uri.parse("$api_url/add-edit-account"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: clientData,
      );

      final data = jsonDecode(response.body);
      if (data["status"] == 200) {
        // final message = id != null
        //     ? "Client updated successfully!"
        //     : "Client created successfully!";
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

  /// Fetch cities by state ID from the API
  /// @param stateId The ID of the state to fetch cities for
  /// @param context The BuildContext for showing Snackbars
  /// @return Future<List<dynamic>?> A list of city data or null on failure
  /// Throws an error if the request fails or if the token is invalid.
  Future<List<dynamic>?> getCitiesByStateId(
      int stateId, BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");

      final response = await http.post(
        Uri.parse("$api_url/get-cities"),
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
