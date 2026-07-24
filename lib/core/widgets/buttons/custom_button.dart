import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';

/// A customizable button widget with a consistent look and feel.
class CustomButton extends StatelessWidget {
  /// The text to display on the button.
  final String text;

  /// The callback function to be executed when the button is pressed.
  final VoidCallback onPressed;

  /// The font size of the button's text. If null, defaults to 20.
  final dynamic fontSize;

  /// Creates a [CustomButton].
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 50,
      child: AppButton(
        label: text,
        onPressed: onPressed,
      ),
    );
  }
}

// Legacy color constants preserved for files that still reference them.
// These are non-const Color instances delegating to AppColors.
// ignore: prefer_const_declarations
final Color buttonscolor = AppColors.primary;
// ignore: prefer_const_declarations
final Color accentColor = AppColors.warning;
// ignore: prefer_const_declarations
final Color primaryColor = AppColors.primary;
