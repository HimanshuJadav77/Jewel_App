// ignore_for_file: avoid_print, deprecated_member_use, non_constant_identifier_names, use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';

class DesignMasterController {
  final String baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  /// Saves or updates a design master entry via API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param productId The ID of the selected product.
  /// @param subProductId The ID of the selected sub-product.
  /// @param description The description of the design.
  /// @param karigarId The ID of the selected karigar.
  /// @param polishColorId The ID of the selected polish color (optional).
  /// @param stoneColorId The ID of the selected stone color (optional).
  /// @param karigarImages List of karigar images (optional).
  /// @param bhagwatiImages List of bhagwati images (optional).
  /// @param defaultImages List of default images (optional, expected to have at most one).
  /// @param id The ID of the design to update (optional, null for new designs).
  /// @return The response data if successful, otherwise null.
  Future<Map<String, dynamic>?> saveDesignMaster(
      BuildContext context,
      int productId,
      int subProductId,
      String description, {
        required String designCode,
        int? id,
        required String karigarId,
        int? polishColorId,
        int? stoneColorId,
        List<PlatformFile>? karigarImages,
        List<PlatformFile>? bhagwatiImages,
        PlatformFile? defaultImage,
      }) async {
    const CustomFields customFields = CustomFields();

    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/add-edit-design-master');

      var request = http.MultipartRequest('POST', URL);
      request.headers['Content-Type'] = 'multipart/form-data';
      if (token != null) {
        request.headers['authorization'] = 'Bearer $token';
      }

      // Add fields to the request
      request.fields['product_id'] = productId.toString();
      request.fields['sub_product_id'] = subProductId.toString();
      request.fields['description'] = description;
      request.fields['karigar_id'] = karigarId.toString();
      request.fields['design_number'] = designCode.toString();
      if (id != null) {
        request.fields['id'] = id.toString();
      }
      if (polishColorId != null) {
        request.fields['polish_color_id'] = polishColorId.toString();
      }
      if (stoneColorId != null) {
        request.fields['stone_color_id'] = stoneColorId.toString();
      }

      // Add karigar images
      if (karigarImages != null && karigarImages.isNotEmpty) {
        for (var image in karigarImages) {
          if (image.bytes != null) {
            request.files.add(http.MultipartFile.fromBytes(
              'karigar_images[]',
              image.bytes!,
              filename: image.name,
            ));
          }
        }
      }

      // Add bhagwati images
      if (bhagwatiImages != null && bhagwatiImages.isNotEmpty) {
        for (var image in bhagwatiImages) {
          if (image.bytes != null) {
            request.files.add(http.MultipartFile.fromBytes(
              'bhagwati_images[]',
              image.bytes!,
              filename: image.name,
            ));
          }
        }
      }

      // Add default image (single)
      if (defaultImage != null && defaultImage.bytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'default_image',
          defaultImage.bytes!,
          filename: defaultImage.name,
        ));
      }

      print('Sending POST request to: $URL');
      print('Request Fields: ${request.fields}');
      print('Karigar Images: ${karigarImages?.length ?? 0}');
      print('Bhagwati Images: ${bhagwatiImages?.length ?? 0}');
      print('Default Images: ${defaultImage != null ? 1 : 0}');

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      final responseData = json.decode(responseBody);
      print("API Response Data (Success): $responseData");
      if (responseData['status'] == 200) {
        customFields.showSnackbar(context, responseData['message']);
        return responseData;
      } else {
        customFields.showSnackbar(context, responseData['message']);
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Updates a design master entry via API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param designId The ID of the design to update.
  /// @param productId The ID of the selected product.
  /// @param subProductId The ID of the selected sub-product.
  /// @param description The description of the design.
  /// @param karigarId The ID of the selected karigar.
  /// @param polishColorId The ID of the selected polish color (optional).
  /// @param stoneColorId The ID of the selected stone color (optional).
  /// @param karigarImages List of karigar images (optional).
  /// @param bhagwatiImages List of bhagwati images (optional).
  /// @param defaultImage Default image (optional, expected to have at most one).
  /// @return The response data if successful, otherwise null.
  Future<Map<String, dynamic>?> updateDesignMaster(
      BuildContext context,
      int designId,
      int productId,
      int subProductId,
      String description, {
        required String designCode,
        required String karigarId,
        int? polishColorId,
        int? stoneColorId,
        List<PlatformFile>? karigarImages,
        List<PlatformFile>? bhagwatiImages,
        PlatformFile? defaultImage,
      }) async {
    const CustomFields customFields = CustomFields();

    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/add-edit-design-master');

      var request = http.MultipartRequest('POST', URL);
      request.headers['Content-Type'] = 'multipart/form-data';
      if (token != null) {
        request.headers['authorization'] = 'Bearer $token';
      }

      // Add fields to the request
      request.fields['id'] = designId.toString();
      request.fields['product_id'] = productId.toString();
      request.fields['sub_product_id'] = subProductId.toString();
      request.fields['description'] = description;
      request.fields['karigar_id'] = karigarId.toString();
      request.fields['design_number'] = designCode.toString();
      if (polishColorId != null) {
        request.fields['polish_color_id'] = polishColorId.toString();
      }
      if (stoneColorId != null) {
        request.fields['stone_color_id'] = stoneColorId.toString();
      }

      // Add karigar images
      if (karigarImages != null && karigarImages.isNotEmpty) {
        for (var image in karigarImages) {
          if (image.bytes != null) {
            request.files.add(http.MultipartFile.fromBytes(
              'karigar_images[]',
              image.bytes!,
              filename: image.name,
            ));
          }
        }
      }

      // Add bhagwati images
      if (bhagwatiImages != null && bhagwatiImages.isNotEmpty) {
        for (var image in bhagwatiImages) {
          if (image.bytes != null) {
            request.files.add(http.MultipartFile.fromBytes(
              'bhagwati_images[]',
              image.bytes!,
              filename: image.name,
            ));
          }
        }
      }

      // Add default image (single)
      if (defaultImage != null && defaultImage.bytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'default_image',
          defaultImage.bytes!,
          filename: designId.toString(),
        ));
      }

      print('Sending POST request to: $URL');
      print('Request Fields: ${request.fields}');
      print('Karigar Images: ${karigarImages?.length ?? 0}');
      print('Bhagwati Images: ${bhagwatiImages?.length ?? 0}');
      print('Default Images: ${defaultImage != null ? 1 : 0}');

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      final responseData = json.decode(responseBody);
      print("API Response Data (Success): $responseData");
      if (responseData['status'] == 200) {
        customFields.showSnackbar(context, responseData['message']);
        return responseData;
      } else {
        customFields.showSnackbar(context, responseData['message']);
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Fetches polish colors from the API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @return A list of polish color data or null if the request fails.
  Future<List<Map<String, dynamic>>?> getPolishColors(
      BuildContext context) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/get-polish-colors');

      final response = await http.get(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 200 && responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          customFields.showSnackbar(
              context, responseData['message'] ?? 'No polish colors found.');
          return null;
        }
      } else {
        customFields.showSnackbar(context, 'Failed to fetch polish colors: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Fetches stone colors from the API.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @return A list of stone color data or null if the request fails.
  Future<List<Map<String, dynamic>>?> getStoneColors(
      BuildContext context) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/get-stone-colors');

      final response = await http.get(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 200 && responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          customFields.showSnackbar(
              context, responseData['message'] ?? 'No stone colors found.');
          return null;
        }
      } else {
        customFields.showSnackbar(context, 'Failed to fetch stone colors: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }

  /// Fetches design numbers based on the sub-product ID.
  ///
  /// @param context The BuildContext to show Snackbars.
  /// @param subProductId The ID of the selected sub-product.
  /// @return A list of design number data or null if the request fails.
  Future<List<Map<String, dynamic>>?> getDesignNumbersBySubProduct(
      BuildContext context, int subProductId) async {
    const CustomFields customFields = CustomFields();
    try {
      final String? token = await SharedPreferenceService().getString("token");
      final URL = Uri.parse('$baseUrl/get-design-numbers-by-sub-product');

      final response = await http.post(
        URL,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) "authorization": "Bearer $token",
        },
        body: jsonEncode({"sub_product_id": subProductId}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print(responseData);
        if (responseData['status'] == 200 && responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          customFields.showSnackbar(
              context, responseData['message'] ?? 'No design numbers found.');
          return null;
        }
      } else {
        customFields.showSnackbar(context, 'Failed to fetch design numbers: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      customFields.showSnackbar(context, 'An error occurred: $e');
      return null;
    }
  }
}

