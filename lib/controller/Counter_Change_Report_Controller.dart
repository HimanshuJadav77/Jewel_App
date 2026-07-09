import 'dart:convert';

import 'package:http/http.dart' as http;

import '../service/shared_preference_service.dart';
import 'global_controller.dart';

/// Controller class for handling counter change report operations.
///
/// This class provides methods to interact with the API for generating
/// and retrieving counter change reports based on a date range and/or counter change number.
class CounterChangeReportController {
  /// Fetches counter change report data for a specified date range and/or counter change number.
  ///
  /// This method makes an authenticated GET request to retrieve a report
  /// of all counter changes that occurred between the specified dates and/or match the counter change number.
  ///
  /// Parameters:
  ///   - [fromDate]: The start date for the report in 'YYYY-MM-DD' format.
  ///   - [toDate]: The end date for the report in 'YYYY-MM-DD' format.
  ///   - [counterChangeNumber]: The counter change number to filter the report (optional).
  ///
  /// Returns:
  ///   A [Future] that completes with a [List] of [Map] objects, where each map
  ///   contains counter change report data. Each map typically includes details
  ///   like change timestamp, counter details, and related product information.
  ///
  /// Throws:
  ///   - [Exception] if the API request fails or returns an error status.
  ///   - [http.ClientException] if there's an issue with the HTTP request.
  ///   - [FormatException] if the response body is not valid JSON.
  Future<List<Map<String, dynamic>>> getCounterChangeReport({
    required String fromDate,
    required String toDate,
    String? counterChangeNumber,
  }) async {
    final String? token = await SharedPreferenceService().getString("token");
    final Uri uri = Uri.parse(
      "$api_url/counter-change-report?from_date=$fromDate&to_date=$toDate${counterChangeNumber != null ? '&counter_change_number=$counterChangeNumber' : ''}",
    );

    final response = await http.get(
      uri,
      headers: {
        "Accept": "application/json",
        "authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);
    if (data["status"] == 200 && data["data"] is List) {
      return List<Map<String, dynamic>>.from(data["data"]);
    } else {
      throw Exception("Failed to load report data");
    }
  }
}
