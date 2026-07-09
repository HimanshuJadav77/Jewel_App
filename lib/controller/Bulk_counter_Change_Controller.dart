import 'dart:convert';
import 'package:http/http.dart' as http;
import '../service/shared_preference_service.dart';
import 'global_controller.dart';

/// Controller class for handling bulk counter change operations.
/// This class provides methods to interact with the API for managing
/// stock counter changes in bulk.
class BulkCounterChangeController {
  /// Fetches a list of all products with their current counter information.
  /// 
  /// This method makes an authenticated GET request to the server to retrieve
  /// all products along with their associated counter details.
  /// 
  /// Returns:
  ///   A [Future] that completes with a [List] of [Map] objects, where each map
  ///   contains product and counter information. Returns an empty list if the
  ///   request fails or if no data is available.
  /// 
  /// Throws:
  ///   - [http.ClientException] if the connection to the server fails
  ///   - [FormatException] if the response body is not valid JSON
  Future<List<Map<String, dynamic>>> getTagList() async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse("$api_url/get-all-products-of-counter"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token"
        },
      );

      final data = jsonDecode(response.body);

      if (data["status"] == 200 && data["data"] is List) {
        return List<Map<String, dynamic>>.from(data["data"]);
      } else {
        throw Exception(data["message"] ?? 'Failed to fetch product list');
      }
    } catch (e) {
      // In a production app, you might want to log this error to a crash reporting service
      rethrow;
    }
  }
}
