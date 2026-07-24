import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/utils/logger.dart';
import 'package:bhagwatiadmin/features/authentication/models/auth_user.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository.dart';

/// Concrete implementation of AuthRepository using ApiClient & SharedPreferenceService.
class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final SharedPreferenceService _prefs;

  AuthRepositoryImpl({ApiClient? apiClient, SharedPreferenceService? prefs})
      : _apiClient = apiClient ?? ApiClient(),
        _prefs = prefs ?? SharedPreferenceService();

  @override
  Future<ApiResponse<AuthUser>> login(String username, String password) async {
    try {
      final response = await _apiClient.post<AuthUser>(
        '/login',
        body: {'username': username, 'password': password},
        requireAuth: false,
        transform: (data) {
          String tokenStr = 'authenticated_session';
          if (data is Map) {
            final t = data['token'] ??
                data['access_token'] ??
                data['auth_token'] ??
                data['data']?['token'] ??
                data['data']?['access_token'] ??
                data['authorisation']?['token'];
            if (t != null && t.toString().trim().isNotEmpty) {
              tokenStr = t.toString().trim();
            }
          }
          return AuthUser(username: username, token: tokenStr, isLoggedIn: true);
        },
      );

      if (response.success && response.data != null) {
        await _prefs.setBool('login', true);
        await _prefs.saveString('token', response.data!.token);
        await _prefs.saveString('username', username);
        AppLogger.i('User $username logged in successfully', 'AuthRepository');
      }

      return response;
    } catch (e, stack) {
      AppLogger.e('Login failed for $username', e, stack, 'AuthRepository');
      rethrow;
    }
  }

  @override
  Future<ApiResponse<void>> changePassword(String oldPassword, String newPassword) async {
    try {
      final response = await _apiClient.post<void>(
        '/change-password',
        body: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );
      return response;
    } catch (e, stack) {
      AppLogger.e('Change password failed', e, stack, 'AuthRepository');
      rethrow;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final flag = await _prefs.getBool('login', defaultValue: false);
    return flag == true;
  }

  @override
  Future<String?> getToken() async {
    return await _prefs.getString('token');
  }

  @override
  Future<void> logout() async {
    await _prefs.setBool('login', false);
    await _prefs.remove('token');
    await _prefs.remove('username');
    AppLogger.i('User logged out', 'AuthRepository');
  }
}
