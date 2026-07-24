import 'package:bhagwatiadmin/core/base/base_controller.dart';
import 'package:bhagwatiadmin/core/network/api_exception.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository.dart';

/// Presentation Controller for handling Password Change state.
class ChangePasswordController extends BaseController {
  final AuthRepository _authRepository;

  ChangePasswordController({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepositoryImpl();

  Future<bool> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
    if (oldPassword.trim().isEmpty || newPassword.trim().isEmpty || confirmPassword.trim().isEmpty) {
      setError('Please fill in all required fields.');
      return false;
    }

    if (newPassword.trim() != confirmPassword.trim()) {
      setError('New password and confirm password do not match.');
      return false;
    }

    setLoading();

    try {
      final response = await _authRepository.changePassword(oldPassword.trim(), newPassword.trim());
      if (response.success) {
        setSuccess();
        return true;
      } else {
        setError(response.message.isNotEmpty ? response.message : 'Failed to change password.');
        return false;
      }
    } on ApiException catch (e) {
      setError(e.message);
      return false;
    } catch (e) {
      setError('An unexpected error occurred while updating password.');
      return false;
    }
  }
}
