import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized Elevation and Shadow System
///
/// Strictly uses soft, subtle shadows for enterprise aesthetics.
class AppShadow {
  
  // Shadow for floating elements like dropdowns or light cards
  static final List<BoxShadow> soft = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.05),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  // Shadow for Dialogs, Menus, or elevated Cards
  static final List<BoxShadow> medium = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // Shadow for Bottom Sheets or prominent modal overlays
  static final List<BoxShadow> large = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
