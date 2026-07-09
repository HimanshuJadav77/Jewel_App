import 'dart:convert';

import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:bhagwatiadmin/utils/custom_fields.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'global_controller.dart';

/// Controller for changing the admin password
class ChangePassController {

  /// Change the admin password
  /// @param context The BuildContext for showing Snackbars
  ///   @param oldPassword The old password
  ///   @param newPassword The new password
  ///   @return Future<void>
  ///   Throws an error if the request fails or if the passwords are empty

  Future<void> changePassword(
      BuildContext context, String oldPassword, String newPassword) async {
    if (oldPassword == "" || newPassword == "") {
      const CustomFields().showSnackbar(context, "Please fill all the fields");
    } else {
      try {
        final String? token =
            await SharedPreferenceService().getString("token");
        final response = await http.post(
          Uri.parse(
              "$api_url/change-password"),
          body: {
            "old_password": oldPassword,
            "new_password": newPassword,
          },
          headers: {
            "Accept": "application/json",
            "authorization": "Bearer $token"
          },
        );
        final data = jsonDecode(response.body);
        if (data["status"] == 200) {
          // print("✅ Password changed successfully");
          const CustomFields()
              .showSnackbar(context, "Password changed successfully");
          Navigator.pop(context);
        } else {
          // print("❌ Failed to change password: ${data}");
          const CustomFields().showSnackbar(context, data["message"]);
        }
      } catch (e) {
        print("❌ Error during Change Password: $e");
      }
    }
  }
}
