import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralized Enterprise Typography System
///
/// Strictly uses Inter. No ad-hoc text styles are permitted.
class AppTypography {
  static TextStyle get _baseFont => GoogleFonts.inter();

  // Display (Hero headers, dashboard key metrics)
  static TextStyle get display => _baseFont.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      );

  // Headline (Page headers, major drawer sections)
  static TextStyle get headline => _baseFont.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.4,
        color: AppColors.textPrimary,
      );

  // Title (Section headers, card titles, dialog headers)
  static TextStyle get title => _baseFont.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      );

  // Subtitle (Medium headers, list tile titles)
  static TextStyle get subtitle => _baseFont.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.textPrimary,
      );

  // Body (Standard input text, readable table cells)
  static TextStyle get body => _baseFont.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textPrimary,
      );

  // Body Medium (Emphasized text, form labels)
  static TextStyle get bodyMedium => _baseFont.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: AppColors.textPrimary,
      );

  // Caption (Secondary details, timestamps, helper text)
  static TextStyle get caption => _baseFont.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textSecondary,
      );

  // Label (Buttons, Badges, Table Headers)
  static TextStyle get label => _baseFont.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.4,
        color: AppColors.textPrimary,
      );

  // Body Small (Fine print, secondary metadata)
  static TextStyle get bodySmall => _baseFont.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: AppColors.textSecondary,
      );

  // Heading aliases
  static TextStyle get h1 => display;
  static TextStyle get h2 => headline;
  static TextStyle get h3 => title;
}
