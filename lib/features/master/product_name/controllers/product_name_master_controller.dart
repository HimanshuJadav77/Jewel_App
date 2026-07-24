// ignore_for_file: avoid_print, strict_top_level_inference
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductNameMasterController {
  final String _baseUrl =
      'http://localhost/bhagwatiapi/public/api/admin/v1';

  // Method to get token from SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, dynamic>> saveProduct(
      context, Map<String, dynamic> productData, XFile? imageFile) async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return {};
      }

      var request = http.MultipartRequest(
          'POST', Uri.parse('$_baseUrl/add-edit-product'));

      // Add headers
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add text fields
      request.fields['id'] = productData['id'] ?? '';
      request.fields['title'] = productData['title'];
      request.fields['description'] = productData['description'];
      request.fields['making_charges'] = productData['making_charges'] ?? '';


      // Add image file if available
      if (imageFile != null) {
        String fileName = imageFile.name;
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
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
              imageFile.path,
              filename: fileName,
            ),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final jsonResponse = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return jsonResponse;
      } else {
        const CustomFields().showSnackbar(
          context,
          "❌ Error: ${jsonResponse["message"]}",
        );
        return {};
      }
    } catch (e) {
      print('Error saving product: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> getProductDetail(String id) async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return {};
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/get-product-detail'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'authorization': 'Bearer $token',
        },
        body: json.encode({'id': id}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 200) {
          return jsonResponse['data'];
        }
      }
      return {};
    } catch (e) {
      print('Error fetching product detail: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return [];
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/get-all-products'),
        headers: {
          'Accept': 'application/json',
          'authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 200) {
          return List<Map<String, dynamic>>.from(jsonResponse['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return false;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/delete-product'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'authorization': 'Bearer $token',
        },
        body: json.encode({'id': id}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['status'] == 200;
      }
      return false;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }
}

