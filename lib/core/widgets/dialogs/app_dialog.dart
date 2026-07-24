import 'package:flutter/material.dart';
import '../buttons/app_button.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_sizes.dart';

class AppDialogs {
  static Future<T?> showConfirmation<T>({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDanger = false,
  }) {
    return showDialog<T>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r20)),
          backgroundColor: AppColors.surface,
          title: Text(title, style: AppTypography.title),
          content: Text(message, style: AppTypography.body),
          actions: [
            AppButton.text(
              label: cancelLabel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            if (isDanger)
              AppButton.danger(
                label: confirmLabel,
                onPressed: () => Navigator.of(context).pop(true as T?),
              )
            else
              AppButton.primary(
                label: confirmLabel,
                onPressed: () => Navigator.of(context).pop(true as T?),
              ),
          ],
        );
      },
    );
  }

  static Future<void> showSuccess({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    return _showStatusDialog(
      context: context,
      title: title,
      message: message,
      icon: AppIcons.success,
      color: AppColors.success,
    );
  }

  static Future<void> showError({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    return _showStatusDialog(
      context: context,
      title: title,
      message: message,
      icon: AppIcons.error,
      color: AppColors.danger,
    );
  }

  static Future<void> _showStatusDialog({
    required BuildContext context,
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r20)),
          backgroundColor: AppColors.surface,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: AppSizes.iconExtraLarge),
              const SizedBox(height: AppSpacing.s16),
              Text(title, style: AppTypography.title, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.s8),
              Text(message, style: AppTypography.body, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.s24),
              AppButton.primary(
                label: 'Close',
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
