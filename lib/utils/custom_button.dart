import 'package:flutter/material.dart';

/// Theme Colors used for consistency
const Color buttonscolor = Color(0xFF3B2F2F); // Rich dark brown
const Color accentColor = Color(0xFFF4C07A); // Gold-like color

/// A customizable button widget with a consistent look and feel.
class CustomButton extends StatelessWidget {
  /// The text to display on the button.
  final String text;

  /// The callback function to be executed when the button is pressed.
  final VoidCallback onPressed;

  /// The font size of the button's text. If null, defaults to 20.
  final dynamic fontSize;

  /// Creates a [CustomButton].
  ///
  /// @param key: The key for this widget.
  /// @param text: The text to display on the button (required).
  /// @param onPressed: The callback function when the button is pressed (required).
  /// @param fontSize: The font size for the button's text (optional).
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.fontSize,
  });

  /// Describes the part of the user interface represented by this widget.
  ///
  /// @param context: The BuildContext for the widget.
  /// @return Widget: A SizedBox containing an ElevatedButton with the specified text, styling, and onPressed callback.
  @override
  Widget build(BuildContext context) {
    /// SizedBox: A box with a specified size.
    return SizedBox(
      /// width: Sets the width of the box to the full width of the screen.
      width: MediaQuery.of(context).size.width,
      /// height: Sets the height of the box to 50 logical pixels.
      height: 50,
      /// child: The widget below this widget in the tree.
      child: ElevatedButton(
        /// style: Defines the visual properties of the button.
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor, // gold color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 4,
          shadowColor: Colors.black45,
        ),
        /// onPressed: The callback that is called when the button is tapped or otherwise activated.
        onPressed: onPressed,
        /// child: The widget below this widget in the tree.
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize ?? 20,
            color: buttonscolor,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
