// ignore_for_file: use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';

class CityMasterController {
  static const String _getStatesEndpoint = '/get-states';
  static const String _getCitiesEndpoint = '/get-cities';
  static const String _addCityEndpoint = '/add-city';

  Future<List<Map<String, dynamic>>?> getStates(BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        const CustomFields().showSnackbar(context, 'Authentication required');
        return null;
      }

      final response = await http.get(
        Uri.parse('$AppConfig.apiBaseUrl$_getStatesEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
          'Get states response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          const CustomFields().showSnackbar(
            context,
            'Invalid response format for states: ${data['message'] ?? 'No data field found'}',
          );
          return null;
        }
      } else {
        final errorData = jsonDecode(response.body);
        const CustomFields().showSnackbar(
          context,
          'Failed to fetch states: ${errorData['message'] ?? 'Status code ${response.statusCode}'}',
        );
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, 'Error fetching states: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getCitiesByStateId(
      int stateId, BuildContext context) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        const CustomFields().showSnackbar(context, 'Authentication required');
        return null;
      }

      final response = await http.post(
        Uri.parse('$AppConfig.apiBaseUrl$_getCitiesEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'state_id': stateId.toString(),
        },
      );

      debugPrint('Get cities request: state_id=$stateId');
      debugPrint(
          'Get cities response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          const CustomFields().showSnackbar(
            context,
            'Invalid response format for cities: ${data['message'] ?? 'No data field found'}',
          );
          return null;
        }
      } else {
        final errorData = jsonDecode(response.body);
        const CustomFields().showSnackbar(
          context,
          'Failed to fetch cities: ${errorData['message'] ?? 'Status code ${response.statusCode}'}',
        );
        return null;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, 'Error fetching cities: $e');
      return null;
    }
  }

  Future<bool> addCity(BuildContext context, String name, int stateId) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        const CustomFields().showSnackbar(context, 'Authentication required');
        return false;
      }

      final body = {
        'name': name,
        'state_id': stateId.toString(),
      };
      debugPrint('Add city request: $body');

      final response = await http.post(
        Uri.parse('$AppConfig.apiBaseUrl$_addCityEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      debugPrint(
          'Add city response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        const CustomFields().showSnackbar(
          context,
          'Failed to add city: ${errorData['message'] ?? 'Status code ${response.statusCode}'}',
        );
        return false;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, 'Error adding city: $e');
      return false;
    }
  }

  Future<bool> updateCity(
      BuildContext context, int id, String name, int stateId) async {
    try {
      final String? token = await SharedPreferenceService().getString("token");
      if (token == null) {
        const CustomFields().showSnackbar(context, 'Authentication required');
        return false;
      }

      final body = {
        'id': id.toString(),
        'name': name,
        'state_id': stateId.toString(),
      };
      debugPrint('Update city request: $body');

      final response = await http.post(
        Uri.parse('$AppConfig.apiBaseUrl$_addCityEndpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      debugPrint(
          'Update city response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        const CustomFields().showSnackbar(
          context,
          'Failed to update city: ${errorData['message'] ?? 'Status code ${response.statusCode}'}',
        );
        return false;
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, 'Error updating city: $e');
      return false;
    }
  }
}


