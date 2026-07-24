import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_shadow.dart';

/// Centralized Decoration System
///
/// Use these decorations for structural elements like cards, containers, or panels.
class AppDecoration {
  // Standard card decoration
  static final BoxDecoration card = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppRadius.cardRadius,
    border: Border.all(color: AppColors.border),
    boxShadow: AppShadow.soft,
  );

  // Elevated card decoration (for dialogs or highlighted items)
  static final BoxDecoration elevatedCard = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppRadius.cardRadius,
    border: Border.all(color: AppColors.border),
    boxShadow: AppShadow.medium,
  );

  // Flat panel decoration (no shadows)
  static final BoxDecoration flatPanel = BoxDecoration(
    color: AppColors.secondarySurface,
    borderRadius: AppRadius.cardRadius,
    border: Border.all(color: AppColors.border),
  );

  // Top/bottom sheets
  static final BoxDecoration bottomSheet = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppRadius.bottomSheetRadius,
    boxShadow: AppShadow.large,
  );
}
