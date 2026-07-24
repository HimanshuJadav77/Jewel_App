import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/features/authentication/models/auth_user.dart';

/// Abstract repository contract for authentication operations.
abstract class AuthRepository extends BaseRepository {
  Future<ApiResponse<AuthUser>> login(String username, String password);
  Future<ApiResponse<void>> changePassword(String oldPassword, String newPassword);
  Future<bool> isLoggedIn();
  Future<String?> getToken();
  Future<void> logout();
}
