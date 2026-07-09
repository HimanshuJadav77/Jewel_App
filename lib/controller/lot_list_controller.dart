import 'dart:convert';

import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import 'global_controller.dart';

/// Controller for managing the lot list
class LotListController {
  /// Fetches the list of all lot forms from the API
  /// @param context The BuildContext for showing Snackbars
  ///  @return Future<List<Map<String, dynamic>>> A list of lot data or an empty list on failure
  ///  Throws an error if the request fails or if the token is invalid.
  ///  Fetch all lot forms from the API
  ///  @param context The BuildContext for showing Snackbars

  /// @return Future<List<Map<String, dynamic>>> A list of lot data or an empty list on failure
  /// Throws an error if the request fails or if the token is invalid.
  Future<List<Map<String, dynamic>>> getLotList() async {
    final String? token = await SharedPreferenceService().getString("token");

    final response = await http.get(
      Uri.parse("$api_url/get-all-lot-forms"),
      headers: {"Accept": "application/json", "authorization": "Bearer $token"},
    );
    final data = jsonDecode(response.body);

    if (data["status"] == 200 && data["data"] is List) {
      List<dynamic> dataList = data["data"];

      List<Map<String, dynamic>> lotList =
      dataList.map((item) => item as Map<String, dynamic>).toList();
      return lotList;
    } else {
      print("❌ Error during Fetching Lot List: ${data["message"]}");
      return [];
    }
  }
}
