import 'package:flutter/material.dart';

/// Centralized Spacing System
///
/// Use only these predefined constants for padding and margins.
class AppSpacing {
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;
  static const double s64 = 64.0;

  // Radius Constants
  static const double radiusLg = 16.0;
  static const double radiusMd = 12.0;
  static const double radiusSm = 8.0;

  // Convenience EdgeInsets
  static const EdgeInsets p0 = EdgeInsets.zero;
  static const EdgeInsets p4 = EdgeInsets.all(s4);
  static const EdgeInsets p8 = EdgeInsets.all(s8);
  static const EdgeInsets p12 = EdgeInsets.all(s12);
  static const EdgeInsets p16 = EdgeInsets.all(s16);
  static const EdgeInsets p20 = EdgeInsets.all(s20);
  static const EdgeInsets p24 = EdgeInsets.all(s24);
  static const EdgeInsets p32 = EdgeInsets.all(s32);
  static const EdgeInsets p40 = EdgeInsets.all(s40);
  static const EdgeInsets p48 = EdgeInsets.all(s48);
  static const EdgeInsets p64 = EdgeInsets.all(s64);

  // Horizontal Padding
  static const EdgeInsets px8 = EdgeInsets.symmetric(horizontal: s8);
  static const EdgeInsets px16 = EdgeInsets.symmetric(horizontal: s16);
  static const EdgeInsets px24 = EdgeInsets.symmetric(horizontal: s24);
  static const EdgeInsets px32 = EdgeInsets.symmetric(horizontal: s32);

  // Vertical Padding
  static const EdgeInsets py8 = EdgeInsets.symmetric(vertical: s8);
  static const EdgeInsets py16 = EdgeInsets.symmetric(vertical: s16);
  static const EdgeInsets py24 = EdgeInsets.symmetric(vertical: s24);
  static const EdgeInsets py32 = EdgeInsets.symmetric(vertical: s32);
}
