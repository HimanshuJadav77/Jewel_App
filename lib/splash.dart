import 'package:bhagwatiadmin/screens/dashboard/dashboard.dart';
import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:flutter/material.dart';

import 'screens/login/login_screen.dart';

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
    // await SharedPreferenceService().init();
    bool? login = await SharedPreferenceService().getBool("login");
    // Trigger fade + scale animation
    setState(() {
      _opacity = 1.0;
      _scale = 1.0;
    });
    await Future.delayed(const Duration(seconds: 2), () {});
    print("Login flag from SP: $login");
    if (login == null) {
      await SharedPreferenceService().setBool("login", false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else if (!login) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else if (login) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Dash()),
      );
    }
  }

  /// Builds the splash screen widget.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// backgroundColor: Sets the background color of the scaffold.
      backgroundColor: backgroundColor, // Updated to theme background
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
                color: primaryColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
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
