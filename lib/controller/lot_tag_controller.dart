import 'dart:convert';
import 'package:bhagwatiadmin/controller/global_controller.dart';
import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:bhagwatiadmin/utils/custom_fields.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class LotTagController {
  SharedPreferenceService sharedPreferenceService = SharedPreferenceService();

  Future<Map<String, dynamic>?> saveLotTag({
    required String productId,
    required String designNumber,
    required String karigar,
    required String productType,
    required String itemName,
    required String netWeight,
    String? rate,
    required Map<String, dynamic> lotFormData,
    required BuildContext context,
    XFile? pickedFile,
  }) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");

      if (token == null) {
        const CustomFields().showSnackbar(
            context, "❌ Authentication token missing. Please log in again.");
        return null;
      }

      final uri = Uri.parse("$api_url/add-edit-tag"); // Ensure $url is defined
      final request = http.MultipartRequest('POST', uri);

      // Add headers
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      // Add text fields from lotFormData
      lotFormData.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add image file if available
      if (pickedFile != null) {
        String fileName = pickedFile.name;
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              bytes,
              filename: fileName,
            ),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath(
              'image',
              pickedFile.path,
              filename: fileName,
            ),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // if (kIsWeb) {
        //   await sendTagToPrint(tagData:
        //           {
        //         'product_id': productId,
        //         'tag_no': data["data"]["tag_number"],
        //         'net_weight': netWeight,
        //         'product_name': itemName,
        //         'karigar_id': karigar,
        //         'product_type_id': productType,
        //         'design_no': designNumber,
        //       }
        //     );
        // }
        const CustomFields().showSnackbar(context, "${data["message"]}");
        return data; // Return full response
      } else {
        String errorMessage = data["message"] ?? "Something went wrong.";
        const CustomFields().showSnackbar(context, "❌ Error: $errorMessage");
        return null;
      }
    } catch (e) {
      print("Exception during API call: $e");
      const CustomFields().showSnackbar(context, "$e");
      return null;
    }
  }

  // 192.168.1.14
  Future<void> sendTagToPrint({required Map<String, dynamic> tagData}) async {
    final response = await http.post(
      Uri.parse("http://192.168.149.76:8000/print-tag"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(tagData),
    );
    final res = jsonDecode(response.body);
    if (response.statusCode == 200) {
      print("✅ Tag sent to printer $res");
    } else {
      print("❌ Error: $res");
    }
  }

  // Other methods (getSubProducts, getDesignMaster) remain unchanged
  Future<List<Map<String, dynamic>>?> getSubProducts(
      BuildContext context, int productId) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");

      final response = await http.get(
        Uri.parse("$api_url/get-sub-product?product_id=$productId"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(response.body);

      if (data["status"] == 200 && data["data"] is List) {
        List<dynamic> dataList = data["data"];
        List<Map<String, dynamic>> subProductList =
            dataList.map((item) => item as Map<String, dynamic>).toList();
        return subProductList;
      } else {
        print(
            "❌ Error during Fetching Sub Products: ${data["message"] ?? 'Unknown error'}");
        return null;
      }
    } catch (e) {
      print("❌ Exception in getSubProducts: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getDesignMaster(
    BuildContext context,
    int productId,
    int subProductId,
  ) async {
    const CustomFields customFields = CustomFields();

    try {
      final String? token = await SharedPreferenceService().getString("token");

      final URL = Uri.parse('$api_url/get-design-number');
      print('Sending POST request to: $URL');
      print('Request Body: ${json.encode({
            'product_id': productId,
            'sub_product_id': subProductId,
          })}');

      final response = await http.post(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
        body: json.encode({
          'product_id': productId,
          'sub_product_id': subProductId,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        List<Map<String, dynamic>> designList = [];
        if (responseData['status'] == 200 && responseData.containsKey('data')) {
          final dynamic dataContent = responseData['data'];
          if (dataContent is List) {
            designList = dataContent
                .map((item) => item as Map<String, dynamic>)
                .toList();
          } else if (dataContent is Map) {
            designList.add(dataContent as Map<String, dynamic>);
          }
          return designList;
        } else {
          customFields.showSnackbar(
              context,
              responseData['message'] ??
                  'Failed to fetch designs or no data found.');
          return null;
        }
      } else {
        customFields.showSnackbar(context,
            "Based On Product ID and Sub Product ID Design Number Not Found.");
        return null;
      }
    } catch (e) {
      print("An error occurred during API call: $e");
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }
}
