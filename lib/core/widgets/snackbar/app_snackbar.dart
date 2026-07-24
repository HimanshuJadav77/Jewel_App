import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';

class AppSnackbar {
  static void showSuccess(BuildContext context, String message) {
    _showSnackbar(context, message, AppColors.success, AppIcons.success);
  }

  static void showError(BuildContext context, String message) {
    _showSnackbar(context, message, AppColors.danger, AppIcons.error);
  }

  static void showWarning(BuildContext context, String message) {
    _showSnackbar(context, message, AppColors.warning, AppIcons.warning);
  }

  static void showInfo(BuildContext context, String message) {
    _showSnackbar(context, message, AppColors.info, AppIcons.info);
  }

  static void _showSnackbar(BuildContext context, String message, Color color, IconData icon) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r12),
          side: BorderSide(color: color.withValues(alpha: 0.5)),
        ),
        margin: const EdgeInsets.all(AppSpacing.s16),
        elevation: 8,
        content: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
