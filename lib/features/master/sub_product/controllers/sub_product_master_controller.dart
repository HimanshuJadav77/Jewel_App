// ignore_for_file: avoid_print, dead_code
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SubProductMasterController {
  final String _baseUrl = 'http://localhost/bhagwatiapi/public/api/admin/v1';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<Map<String, dynamic>>> getAllSubProducts(String productId) async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return [];
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/get-sub-product?product_id=$productId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['status'] == 200) {
          return List<Map<String, dynamic>>.from(jsonResponse['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching sub products: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> saveSubProduct(BuildContext context, Map<String, dynamic> subProductData) async {
    try {
      final String? token = await _getToken();
      if (token == null) {
        print('❌ No token found');
        return null;
      }

      if (subProductData['name'].isEmpty ?? true || subProductData['product_id'].isEmpty ?? true) {
        print('❌ Invalid sub product data');
        return null;
      }

      final uri = Uri.parse('$_baseUrl/add-edit-sub-product');
      final request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['id'] = subProductData['id'] ?? '';
      request.fields['name'] = subProductData['name'];
      request.fields['product_id'] = subProductData['product_id'];

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse;
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error saving sub product: $e');
      return null;
    }
  }
}

