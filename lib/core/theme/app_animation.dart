import 'package:flutter/material.dart';

/// Centralized Animation System
///
/// Ensures all UI transitions are subtle, fast, and professional (100–250ms).
class AppAnimation {
  // Durations
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration normal = Duration(milliseconds: 150);
  static const Duration slow = Duration(milliseconds: 250);

  // Standard Curves
  static const Curve curve = Curves.easeInOut;
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
}
