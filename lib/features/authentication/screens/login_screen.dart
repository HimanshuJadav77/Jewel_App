import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_controller.dart';
import '../../../core/services/shared_preference_service.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/snackbar/app_snackbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthController _authController = AuthController();

  final FocusNode _keyboardFocus = FocusNode();
  final FocusNode _usernameFocusNode = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _authController.addListener(_onAuthStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _usernameFocusNode.requestFocus();
    });
  }

  void _onAuthStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthStateChanged);
    _authController.dispose();
    _usernameFocusNode.dispose();
    _keyboardFocus.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final success = await _authController.login(
        usernameController.text,
        passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        await SharedPreferenceService()
            .saveString('last_visited_route', '/dashboard');
        if (mounted) {
          context.go('/dashboard');
        }
      } else if (_authController.hasError) {
        AppSnackbar.showError(context,
            _authController.errorMessage ?? "Invalid username or password");
      }
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.enter) {
      _handleLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: KeyboardListener(
        focusNode: _keyboardFocus,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.p24,
            child: Form(
              key: _formKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWideScreen = MediaQuery.of(context).size.width >= 850;

                  if (isWideScreen) {
                    // Desktop / Wide Layout: Clean Split Poster & Form Card
                    return ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: 1100, maxHeight: 540),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardRadius,
                          boxShadow: [AppColors.subtleShadow],
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left Column: Clean Artwork Poster (Flush full height top-to-bottom)
                            Expanded(
                              flex: 5,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomLeft: Radius.circular(12),
                                ),
                                child: Container(
                                  color: AppColors.secondarySurface,
                                  child: Image.asset(
                                    'assets/images/app_poster1.png',
                                    fit: BoxFit.fitHeight,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: AppColors.darkBackground,
                                        child: const Icon(
                                            Icons.business_rounded,
                                            size: 100,
                                            color: AppColors.primary),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),

                            // Right Column: Clean Authentication Form
                            Expanded(
                              flex: 6,
                              child: Padding(
                                padding: const EdgeInsets.all(36.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome Back',
                                      style: AppTypography.headline
                                          .copyWith(fontSize: 26),
                                    ),
                                    const SizedBox(height: AppSpacing.s8),
                                    Text(
                                      'Login to Kuber Jewellery Management System',
                                      style: AppTypography.subtitle,
                                    ),
                                    const SizedBox(height: AppSpacing.s32),
                                    AppTextField(
                                      controller: usernameController,
                                      focusNode: _usernameFocusNode,
                                      label: 'Username',
                                      hintText: 'Enter your username',
                                      prefixIcon:
                                          const Icon(Icons.person_rounded),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your username';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.s20),
                                    AppTextField(
                                      controller: passwordController,
                                      label: 'Password',
                                      hintText: 'Enter your password',
                                      obscureText: _obscurePassword,
                                      prefixIcon:
                                          const Icon(Icons.lock_rounded),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.s32),
                                    AppButton.primary(
                                      label: 'Sign In',
                                      isFullWidth: true,
                                      isLoading: _authController.isLoading,
                                      onPressed: _handleLogin,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Mobile / Compact Layout: Clean Card Header Poster
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.cardRadius,
                        boxShadow: [AppColors.subtleShadow],
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Poster Banner Header (Clean Image)
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                            child: SizedBox(
                              height: 220,
                              width: double.infinity,
                              child: Container(
                                color: AppColors.darkBackground,
                                child: Image.asset(
                                  'assets/images/app_poster.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: AppColors.darkBackground,
                                      child: const Icon(Icons.business_rounded,
                                          size: 60, color: AppColors.primary),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                          // Form Content Body
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.s24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Welcome Back',
                                  style: AppTypography.headline,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  'Login to Kuber Jewellery Management',
                                  style: AppTypography.subtitle,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.s24),
                                AppTextField(
                                  controller: usernameController,
                                  focusNode: _usernameFocusNode,
                                  label: 'Username',
                                  hintText: 'Enter your username',
                                  prefixIcon: const Icon(Icons.person_rounded),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your username';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.s16),
                                AppTextField(
                                  controller: passwordController,
                                  label: 'Password',
                                  hintText: 'Enter your password',
                                  obscureText: _obscurePassword,
                                  prefixIcon: const Icon(Icons.lock_rounded),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppSpacing.s24),
                                AppButton.primary(
                                  label: 'Sign In',
                                  isFullWidth: true,
                                  isLoading: _authController.isLoading,
                                  onPressed: _handleLogin,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
