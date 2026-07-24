import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_sizes.dart';

enum AppIconButtonType { primary, secondary, ghost, danger }

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonType type;
  final double size;
  final String? tooltip;
  final bool isDanger;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.type = AppIconButtonType.ghost,
    this.size = AppSizes.iconMedium,
    this.tooltip,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;

    final AppIconButtonType effectiveType = isDanger ? AppIconButtonType.danger : type;

    switch (effectiveType) {
      case AppIconButtonType.primary:
        backgroundColor = AppColors.primary;
        foregroundColor = AppColors.textInverse;
        break;
      case AppIconButtonType.secondary:
        backgroundColor = AppColors.secondarySurface;
        foregroundColor = AppColors.textPrimary;
        break;
      case AppIconButtonType.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.iconPrimary;
        break;
      case AppIconButtonType.danger:
        backgroundColor = AppColors.dangerBackground;
        foregroundColor = AppColors.danger;
        break;
    }

    final bool isDisabled = onPressed == null;
    if (isDisabled) {
      if (effectiveType == AppIconButtonType.ghost) {
        backgroundColor = Colors.transparent;
      } else {
        backgroundColor = AppColors.border;
      }
      foregroundColor = AppColors.textDisabled;
    }

    Widget button = InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppRadius.r12),
      child: Container(
        width: size + 20,
        height: size + 20,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.r12),
        ),
        child: Icon(
          icon,
          size: size,
          color: foregroundColor,
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}
