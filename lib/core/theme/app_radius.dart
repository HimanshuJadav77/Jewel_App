import 'package:flutter/material.dart';

/// Centralized Border Radius System
///
/// Follows specific enterprise definitions for UI consistency.
class AppRadius {
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;

  // Specific Element Radius
  static const double cards = r16;
  static const double buttons = r12;
  static const double textFields = r12;
  static const double dialogs = r20;
  static const double bottomSheets = r24;
  static const double tables = r12;

  // Convenience BorderRadius
  static final BorderRadius cardRadius = BorderRadius.circular(cards);
  static final BorderRadius buttonRadius = BorderRadius.circular(buttons);
  static final BorderRadius textFieldRadius = BorderRadius.circular(textFields);
  static final BorderRadius dialogRadius = BorderRadius.circular(dialogs);
  static final BorderRadius tableRadius = BorderRadius.circular(tables);
  static final BorderRadius bottomSheetRadius = BorderRadius.vertical(top: Radius.circular(bottomSheets));
}
