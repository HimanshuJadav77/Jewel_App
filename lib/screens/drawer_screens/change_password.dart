import 'package:bhagwatiadmin/utils/custom_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controller/changepasscontoller.dart';
import '../../utils/theme.dart';

/// A [StatefulWidget] for changing the user's password.
///
/// This widget provides a form for users to input their old password,
/// new password, and confirm the new password. It includes validation
/// and password visibility toggles for enhanced user experience.
class ChangePassword extends StatefulWidget {
  /// Creates a [ChangePassword] widget.
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

/// The state class for the `ChangePassword` widget.
///
/// Manages the state and logic for the change password form, including
/// controller initialization, password visibility toggles, form validation,
/// and the core logic for updating the password.
class _ChangePasswordState extends State<ChangePassword> {
  /// A [GlobalKey] used to uniquely identify and access the [Form] widget's state.
  /// This is crucial for triggering form validation.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// [TextEditingController] for the old password input field.
  final TextEditingController oldPasswordController = TextEditingController();

  /// [TextEditingController] for the new password input field.
  final TextEditingController newPasswordController = TextEditingController();

  /// [TextEditingController] for the confirm new password input field.
  final TextEditingController confirmPasswordController =
      TextEditingController();

  /// A boolean that controls the visibility of text in the old password field.
  /// When `true`, text is obscured; when `false`, it's visible.
  bool _obscureOldPassword = true;

  /// A boolean that controls the visibility of text in the new password field.
  bool _obscureNewPassword = true;

  /// A boolean that controls the visibility of text in the confirm password field.
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    // Dispose of all text editing controllers to release resources
    // and prevent potential memory leaks when the widget is removed from the tree.
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  /// Handles the password update logic.
  ///
  /// This method is called when the "Update Password" button is pressed.
  /// It first validates the entire form using `_formKey.currentState!.validate()`.
  /// If the form is valid (i.e., all input fields pass their respective validations),
  /// a success message is displayed using a [SnackBar].
  /// In a real-world application, this is where you would typically integrate
  /// with an authentication service or API to actually change the user's password.
  Future<void> _updatePassword() async {
    // Validate all form fields. If all validators return null, the form is valid.
    if (_formKey.currentState!.validate()) {
      await ChangePassController().changePassword(context,
          oldPasswordController.text.trim(), newPasswordController.text.trim());
      // Display a success message using a SnackBar.
    }
  }

  /// Builds a [TextFormField] specifically tailored for password input.
  ///
  /// This helper method encapsulates the common UI and logic for password fields,
  /// including a label, a controller, the ability to obscure text, and a toggle
  /// icon to switch password visibility. It also includes basic validation
  /// to ensure the field is not left empty.
  ///
  /// * `label`: The hint text displayed in the input field, describing its purpose (e.g., "New Password").
  /// * `controller`: The [TextEditingController] linked to this field, used to get or set its text content.
  /// * `obscureText`: A boolean indicating whether the input text should be hidden (e.g., with asterisks).
  /// * `onToggle`: A [VoidCallback] function that is executed when the visibility icon is pressed.
  ///     This function should typically update the `_obscureText` state variable for the respective field.
  ///
  /// Returns a [Widget] representing the styled password input field.
  Widget buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        style: TextStyle(color: themecolors().textColor),
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: themecolors().accentColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: themecolors().primaryColor),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
            BorderSide(color: themecolors().accentColor.withValues(alpha: 0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: themecolors().accentColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: themecolors().accentColor, width: 2),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_off : Icons.visibility,
              color: themecolors().accentColor,
            ),
            onPressed: onToggle,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    // Get the current screen width for responsive layout adjustments.
    final width = MediaQuery.of(context).size.width;
    // Determine if the screen is a tablet or larger based on a width threshold.
    final isTabletOrLarger = width > 600;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      /// The [AppBar] for the Change Password screen.
      /// It provides a consistent top bar with a title and navigation.
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        // Title of the app bar.
        title: Text(
          'Change Password',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize:
                isTabletOrLarger ? 24 : 20, // Responsive font size for title.
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true, // Centers the title text.
        backgroundColor: themecolors().primaryColor, // Sets the background color of the app bar.
      ),

      /// The main content of the screen.
      /// Wrapped in a [SingleChildScrollView] to prevent overflow on small screens
      /// or when the keyboard is active.
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTabletOrLarger
                ? width * 0.2
                : 16, // Responsive horizontal padding.
            vertical: 24, // Vertical padding.
          ),

          /// The [Form] widget encapsulates the input fields for validation.
          /// The `_formKey` is essential for managing the form's state and triggering validation.
          child: Form(
            key: _formKey, // Associates the GlobalKey with this Form.

            /// A [Column] widget to arrange all the password input fields and the button vertically.
            child: Card(
              color: themecolors().primaryColor,
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(

                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    /// Input field for the "Old Password".
                    buildPasswordField(
                      label: 'Old Password',
                      controller: oldPasswordController,
                      obscureText: _obscureOldPassword,
                      onToggle: () {
                        setState(() {
                          _obscureOldPassword = !_obscureOldPassword;
                        });
                      },
                    ),

                    /// Input field for the "New Password".
                    buildPasswordField(
                      label: 'New Password',
                      controller: newPasswordController,
                      obscureText: _obscureNewPassword,
                      onToggle: () {
                        setState(() {
                          _obscureNewPassword = !_obscureNewPassword;
                        });
                      },

                    ),

                    /// Input field for "Confirm Password".
                    /// This field has additional validation to ensure it matches the "New Password".
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: TextFormField(
                        style: TextStyle(color: themecolors().textColor),
                        controller: confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          labelStyle: TextStyle(color: themecolors().accentColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: themecolors().primaryColor),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                            BorderSide(color: themecolors().accentColor.withValues(alpha: 0.5)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: themecolors().accentColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: themecolors().accentColor, width: 2),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              // Dynamically changes icon based on obscure text state.
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: themecolors().accentColor,
                            ),
                            onPressed: () {
                              // Toggles the visibility of the confirm password text.
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          // Validation for "Confirm Password" field.
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password'; // Error if empty.
                          } else if (value != newPasswordController.text) {
                            return 'Passwords do not match'; // Error if it doesn't match new password.
                          }
                          return null; // Valid if all checks pass.
                        },
                      ),
                    ),
                    const SizedBox(height: 20), // Spacing below the input fields.

                    CustomButton(text: "Update", onPressed: _updatePassword,),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
