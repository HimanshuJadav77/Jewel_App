import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final ChangePasswordController _controller = ChangePasswordController();

  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (_formKey.currentState!.validate()) {
      final success = await _controller.changePassword(
        oldPasswordController.text,
        newPasswordController.text,
        confirmPasswordController.text,
      );

      if (!mounted) return;

      if (success) {
        AppSnackbar.showSuccess(context, 'Password changed successfully');
        Navigator.pop(context);
      } else if (_controller.hasError) {
        AppSnackbar.showError(context, _controller.errorMessage ?? 'Failed to update password');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back),
              )
            : null,
        title: const Text('Change Password'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: AppCard(
                elevated: true,
                padding: AppSpacing.p32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Update Password',
                      style: AppTypography.title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      'Enter your old password and a new strong password.',
                      style: AppTypography.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s32),

                    AppTextField(
                      controller: oldPasswordController,
                      label: 'Old Password',
                      hintText: 'Enter current password',
                      obscureText: _obscureOldPassword,
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureOldPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        ),
                        onPressed: () => setState(() => _obscureOldPassword = !_obscureOldPassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter Old Password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s20),

                    AppTextField(
                      controller: newPasswordController,
                      label: 'New Password',
                      hintText: 'Enter new password',
                      obscureText: _obscureNewPassword,
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNewPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        ),
                        onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter New Password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s20),

                    AppTextField(
                      controller: confirmPasswordController,
                      label: 'Confirm Password',
                      hintText: 'Re-enter new password',
                      obscureText: _obscureConfirmPassword,
                      prefixIcon: const Icon(Icons.check_circle_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        ),
                        onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        } else if (value != newPasswordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s32),

                    AppButton.primary(
                      label: 'Update Password',
                      isFullWidth: true,
                      isLoading: _controller.isLoading,
                      onPressed: _updatePassword,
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
