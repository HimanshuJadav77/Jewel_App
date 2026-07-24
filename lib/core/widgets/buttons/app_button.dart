import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_spacing.dart';

enum AppButtonType { primary, secondary, outlined, danger, success, text }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double? width;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.secondary;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.outlined;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.danger;

  const AppButton.success({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.success;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
  }) : type = AppButtonType.text;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    Color? borderColor;

    switch (type) {
      case AppButtonType.primary:
        backgroundColor = AppColors.primary;
        foregroundColor = AppColors.textInverse;
        break;
      case AppButtonType.secondary:
        backgroundColor = AppColors.secondarySurface;
        foregroundColor = AppColors.primaryDark;
        break;
      case AppButtonType.outlined:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.textPrimary;
        borderColor = AppColors.border;
        break;
      case AppButtonType.danger:
        backgroundColor = AppColors.danger;
        foregroundColor = AppColors.textInverse;
        break;
      case AppButtonType.success:
        backgroundColor = AppColors.success;
        foregroundColor = AppColors.textInverse;
        break;
      case AppButtonType.text:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.primary;
        break;
    }

    final bool isDisabled = onPressed == null || isLoading;
    if (isDisabled && type != AppButtonType.text && type != AppButtonType.outlined) {
      backgroundColor = AppColors.border;
      foregroundColor = AppColors.textDisabled;
    } else if (isDisabled && type == AppButtonType.outlined) {
      foregroundColor = AppColors.textDisabled;
      borderColor = AppColors.border;
    }

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
      minimumSize: Size(width ?? (isFullWidth ? double.infinity : 0), AppSizes.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.buttonRadius,
        side: borderColor != null
            ? BorderSide(color: borderColor)
            : BorderSide.none,
      ),
    );

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: AppSizes.iconSmall,
            height: AppSizes.iconSmall,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
        ] else if (icon != null) ...[
          Icon(icon, size: AppSizes.iconSmall),
          const SizedBox(width: AppSpacing.s8),
        ],
        Text(
          label,
          style: AppTypography.label.copyWith(color: foregroundColor),
        ),
      ],
    );

    if (type == AppButtonType.text) {
      return TextButton(
        onPressed: isDisabled ? null : onPressed,
        style: TextButton.styleFrom(
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          minimumSize: Size(width ?? (isFullWidth ? double.infinity : 0), AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
        child: content,
      );
    }

    return ElevatedButton(
      onPressed: isDisabled ? null : onPressed,
      style: buttonStyle,
      child: content,
    );
  }
}
