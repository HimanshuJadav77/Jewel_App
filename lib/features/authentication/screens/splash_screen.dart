import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';

/// A splash screen widget that displays an animated logo before navigating to the login screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;
  double _scale = 0.8;

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  /// Checks the login status and navigates to the appropriate screen.
  /// @async
  /// @await
  /// @returns void
  Future<void> checkLoginStatus() async {
    final authRepo = AuthRepositoryImpl();
    final loggedIn = await authRepo.isLoggedIn();

    if (mounted) {
      setState(() {
        _opacity = 1.0;
        _scale = 1.0;
      });
    }

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (loggedIn) {
      context.go('/dashboard');
    } else {
      context.go('/login');
    }
  }

  /// Builds the splash screen widget.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// backgroundColor: Sets the background color of the scaffold.
      backgroundColor: AppColors.background, // Updated to theme background
      body: Center(
        child: AnimatedOpacity(
          duration: const Duration(seconds: 2),
          opacity: _opacity,
          child: AnimatedScale(
            duration: const Duration(seconds: 2),
            scale: _scale,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SizedBox(
                width: 200,
                height: 150,
                child: Image.asset('assets/images/app_logo.png'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
