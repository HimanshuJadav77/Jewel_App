import 'dart:convert';

import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Controller for managing admin login
class LoginController {
  /// SharedPreferenceService instance for managing shared preferences
  final sp = SharedPreferenceService();

  /// API endpoint for admin login
  final String loginUrl = "http://127.0.0.1:8000/api/admin/v1/login";
  // "http://127.0.0.1:8000/api/admin/v1/login";

  /// Check if the admin is logged in
  /// @return Future<bool> True if logged in, false otherwise
  /// Throws an error if the token is invalid or not found.
  /// This function checks if the admin is logged in by checking the shared preferences for a token.
  /// If the token is found, it returns true; otherwise, it returns false.
  /// Login function: returns true on success
  Future<bool> loginAdmin(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      debugPrint("❌ Username or password is empty");
      return false;
    }

    try {
      var uri = Uri.parse(loginUrl);
      var response = await http.post(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      debugPrint("Response Status: ${response.statusCode}");
      debugPrint(
          "Response Body: ${response.body}"); // 👈 Prints exact validation fields if it fails again

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);

        // Check both a 200 message block or standard boolean success key
        if (json['status'] == 200 || json['success'] == true) {
          await sp.setBool("login", true);
          await sp.saveString("token", json['token'] ?? json['data']['token']);
          await sp.saveString("username", username);
          return true;
        } else {
          debugPrint("❌ API Error: ${json['message']}");
          return false;
        }
      } else {
        debugPrint("❌ HTTP Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("❌ Exception: $e");
      return false;
    }
  }
}
