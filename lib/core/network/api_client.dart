import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/utils/logger.dart';
import 'package:bhagwatiadmin/core/network/api_exception.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';

/// Centralized HTTP API Client supporting authentication, error mapping, and logging.
class ApiClient {
  final http.Client _client;
  final SharedPreferenceService _prefs;

  ApiClient({http.Client? client, SharedPreferenceService? prefs})
      : _client = client ?? http.Client(),
        _prefs = prefs ?? SharedPreferenceService();

  Future<Map<String, String>> _getHeaders({Map<String, String>? customHeaders, bool requireAuth = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (requireAuth) {
      final token = await _prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    return headers;
  }

  Uri _buildUri(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    final baseUrl = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$cleanPath');
  }

  /// Performs GET request
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, String>? headers,
    bool requireAuth = true,
    T Function(dynamic)? transform,
  }) async {
    return _sendRequest<T>(
      'GET',
      path,
      headers: headers,
      requireAuth: requireAuth,
      transform: transform,
    );
  }

  /// Performs POST request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic body,
    Map<String, String>? headers,
    bool requireAuth = true,
    T Function(dynamic)? transform,
  }) async {
    return _sendRequest<T>(
      'POST',
      path,
      body: body,
      headers: headers,
      requireAuth: requireAuth,
      transform: transform,
    );
  }

  /// Performs PUT request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic body,
    Map<String, String>? headers,
    bool requireAuth = true,
    T Function(dynamic)? transform,
  }) async {
    return _sendRequest<T>(
      'PUT',
      path,
      body: body,
      headers: headers,
      requireAuth: requireAuth,
      transform: transform,
    );
  }

  /// Performs DELETE request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    Map<String, String>? headers,
    bool requireAuth = true,
    T Function(dynamic)? transform,
  }) async {
    return _sendRequest<T>(
      'DELETE',
      path,
      headers: headers,
      requireAuth: requireAuth,
      transform: transform,
    );
  }

  Future<ApiResponse<T>> _sendRequest<T>(
    String method,
    String path, {
    dynamic body,
    Map<String, String>? headers,
    bool requireAuth = true,
    T Function(dynamic)? transform,
  }) async {
    final uri = _buildUri(path);
    final requestHeaders = await _getHeaders(customHeaders: headers, requireAuth: requireAuth);

    AppLogger.d('$method Request to: $uri', 'ApiClient');

    try {
      late http.Response response;
      final encodedBody = body is Map || body is List ? jsonEncode(body) : body;

      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: requestHeaders);
          break;
        case 'POST':
          response = await _client.post(uri, headers: requestHeaders, body: encodedBody);
          break;
        case 'PUT':
          response = await _client.put(uri, headers: requestHeaders, body: encodedBody);
          break;
        case 'DELETE':
          response = await _client.delete(uri, headers: requestHeaders);
          break;
        default:
          throw ApiException('Unsupported HTTP method $method');
      }

      return _handleResponse<T>(response, transform);
    } on SocketException catch (e) {
      AppLogger.e('SocketException during $method $uri', e, null, 'ApiClient');
      throw NetworkException('Unable to reach server. Please check internet connection.');
    } catch (e, stack) {
      if (e is ApiException) rethrow;
      AppLogger.e('Unexpected error during $method $uri', e, stack, 'ApiClient');
      throw ApiException('Request failed: ${e.toString()}');
    }
  }

  ApiResponse<T> _handleResponse<T>(http.Response response, T Function(dynamic)? transform) {
    final statusCode = response.statusCode;
    AppLogger.d('Response Status Code: $statusCode', 'ApiClient');

    dynamic decodedJson;
    try {
      decodedJson = jsonDecode(response.body);
    } catch (_) {
      decodedJson = {'message': response.body};
    }

    if (statusCode >= 200 && statusCode < 300) {
      if (decodedJson is Map<String, dynamic>) {
        return ApiResponse.fromMap(decodedJson, transform);
      }
      return ApiResponse<T>(
        success: true,
        statusCode: statusCode,
        message: 'Success',
        data: transform != null ? transform(decodedJson) : decodedJson as T?,
      );
    }

    final message = (decodedJson is Map && decodedJson['message'] != null)
        ? decodedJson['message'].toString()
        : 'Request failed with status $statusCode';

    if (statusCode == 401 || statusCode == 403) {
      throw AuthException(message, statusCode: statusCode, data: decodedJson);
    } else if (statusCode == 422) {
      throw ValidationException(message, statusCode: statusCode, errors: decodedJson is Map<String, dynamic> ? decodedJson : null);
    } else if (statusCode >= 500) {
      throw ServerException(message, statusCode);
    } else {
      throw ApiException(message, statusCode: statusCode, data: decodedJson);
    }
  }
}
