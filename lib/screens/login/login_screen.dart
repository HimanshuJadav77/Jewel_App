import 'package:bhagwatiadmin/controller/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For RawKeyboardListener
import 'package:google_fonts/google_fonts.dart';

import '../../utils/custom_button.dart';
import '../dashboard/dashboard.dart';

/// Theme Colors
const Color primaryColor = Color(0xFF3B2F2F);
const Color backgroundColor = Color(0xFF231F20);
const Color accentColor = Color(0xFFF4C07A);
const Color textColor = Color(0xFFF3E5AB);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Login Screen
/// Description: Displays a login form with username and password fields.
/// Provides a "Login" button to initiate the login process.
/// Handles user input and validation.
/// Handles navigation to the dashboard screen upon successful login.
/// Author: Firstname Lastname
class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final LoginController loginController = LoginController();
  final FocusNode _keyboardFocus = FocusNode(); // Keyboard listener focus
  final FocusNode _usernameFocusNode = FocusNode(); // FocusNode for username
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Added Form Key for validation
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Request focus for the username field after the first frame has been rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _usernameFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _usernameFocusNode.dispose(); // Dispose the FocusNode
    _keyboardFocus.dispose(); // Dispose the keyboard listener focus node
    usernameController.dispose(); // Dispose the username controller
    passwordController.dispose(); // Dispose the password controller
    super.dispose();
  }

  void login() async {
    if (_formKey.currentState!.validate()) { // Validate the form before proceeding
      setState(() => _isLoading = true);

      final success = await loginController.loginAdmin(
        usernameController.text.trim(),
        passwordController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Dash()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid username or password")),
        );
      }
    }
  }

  // Handle Enter key
  void _handleKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.enter) {
      login();
    }
  }

  /// Build the login form
  /// Returns a Scaffold with a form for username and password input,
  /// a "Login" button, and a "Forgot Password" link.
  /// Handles user input and validation.
  /// Handles navigation to the dashboard screen upon successful login.
  /// Author: Firstname Lastname
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: RawKeyboardListener(
        focusNode: _keyboardFocus,
        autofocus: true, // Automatically grabs keyboard focus
        onKey: _handleKeyEvent,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Center(
            child: SingleChildScrollView(
              child: Form( // Wrapped the Column with Form widget
                key: _formKey, // Assigned the form key
                child: Column(
                  children: [
                    Container(
                      width: 400,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Login',
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            height: 150,
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              fit: BoxFit.cover, // Ensures the full image fits inside
                            ),
                          ),
                          Text(
                            "Welcome to Bhagwati Impex",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 25),

                          /// Username Field
                          TextFormField( // Changed to TextFormField for validation
                            controller: usernameController,
                            focusNode: _usernameFocusNode,
                            style: const TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Username*',
                              labelStyle: const TextStyle(color: accentColor),
                              prefixIcon:
                              const Icon(Icons.person, color: accentColor),
                              filled: true,
                              fillColor: backgroundColor,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: accentColor.withValues(alpha: 0.5)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(color: accentColor),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              errorBorder: OutlineInputBorder( // Added errorBorder
                                borderSide: const BorderSide(color: Colors.red, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedErrorBorder: OutlineInputBorder( // Added focusedErrorBorder
                                borderSide: const BorderSide(color: Colors.redAccent, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) { // Added validator for username
                              if (value == null || value.isEmpty) {
                                return 'Please enter your username';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          /// Password Field
                          TextFormField( // Changed to TextFormField for validation
                            controller: passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Password*',
                              labelStyle: const TextStyle(color: accentColor),
                              prefixIcon:
                              const Icon(Icons.lock, color: accentColor),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: accentColor,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: backgroundColor,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: accentColor.withValues(alpha: 0.5)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(color: accentColor),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              errorBorder: OutlineInputBorder( // Added errorBorder
                                borderSide: const BorderSide(color: Colors.red, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedErrorBorder: OutlineInputBorder( // Added focusedErrorBorder
                                borderSide: const BorderSide(color: Colors.redAccent, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => login(), // Use onFieldSubmitted for TextFormField
                            validator: (value) { // Added validator for password
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 25),

                          /// Login Button
                          _isLoading
                              ? const CircularProgressIndicator(
                              color: accentColor)
                              : CustomButton(
                            text: "Login",
                            onPressed: login,
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}