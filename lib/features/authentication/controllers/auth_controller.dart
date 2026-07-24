import 'package:bhagwatiadmin/core/base/base_controller.dart';
import 'package:bhagwatiadmin/core/network/api_exception.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';
import 'package:bhagwatiadmin/features/authentication/models/auth_user.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository.dart';

/// Presentation Controller for managing Login and Authentication state.
class AuthController extends BaseController {
  final AuthRepository _authRepository;
  AuthUser? _currentUser;

  AuthController({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepositoryImpl();

  AuthUser? get currentUser => _currentUser;

  /// Handles admin login
  Future<bool> login(String username, String password) async {
    if (username.trim().isEmpty || password.trim().isEmpty) {
      setError('Please enter both username and password.');
      return false;
    }

    setLoading();

    try {
      final response = await _authRepository.login(username.trim(), password.trim());
      if (response.success && response.data != null) {
        _currentUser = response.data;
        setSuccess();
        return true;
      } else {
        setError(response.message.isNotEmpty ? response.message : 'Invalid username or password.');
        return false;
      }
    } on ApiException catch (e) {
      setError(e.message);
      return false;
    } catch (e) {
      setError('An unexpected error occurred. Please try again.');
      return false;
    }
  }

  /// Handles user logout
  Future<void> logout() async {
    setLoading();
    await _authRepository.logout();
    _currentUser = null;
    setState(ViewState.initial);
  }
}
