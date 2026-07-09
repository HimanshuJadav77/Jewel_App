import 'dart:core';

import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

import '../screens/login/login_screen.dart';

/// A constant color representing a brown shade, used across custom fields.
const Color brownColor = Color(0xFF6F4E37);

/// A stateless widget that provides various custom input fields and UI elements.
class CustomFields extends StatelessWidget {
  /// Constructor for CustomFields.
  const CustomFields({super.key, this.keyboardtype, this.maxleanth});

  /// The keyboard type to be used for text input fields.
  final keyboardtype;

  /// The maximum length of text allowed in input fields.
  final maxleanth;

  /// Describes the part of the user interface represented by this widget.
  ///
  /// This method is currently not implemented and will throw an [UnimplementedError] if called.
  ///
  /// @param context: The BuildContext for the widget.
  /// @return Widget: Throws [UnimplementedError].
  @override
  Widget build(BuildContext context) {
    throw UnimplementedError();
  }

  /// Builds a customizable dropdown search field.
  ///
  /// @param label: The label text for the dropdown.
  /// @param items: The list of items to display in the dropdown.
  /// @param value: The currently selected item in the dropdown.
  /// @param onChanged: A callback function that is called when the selected item changes.
  /// @return Widget: A Padding widget containing a DropdownSearch.
  Widget buildMultiSelectDropdown(
    String label,
    List<String> items,
    List<String> selectedItems,
    ValueChanged<List<String>> onChanged,
  ) {
    final colors = themecolors();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownSearch<String>.multiSelection(
        items: items,
        selectedItems: selectedItems,
        onChanged: onChanged,

        // ✅ Use comma-separated text in one line
        dropdownBuilder: (context, selectedItems) {
          final filteredList =
              selectedItems.where((item) => !item.contains("Select ")).toList();
          return Text(
            filteredList.isNotEmpty ? filteredList.join(', ') : 'Select $label',
            style: TextStyle(
              color: colors.accentColor,
              fontSize: 16,
            ),
            overflow: TextOverflow.ellipsis, // Prevents height jump
            maxLines: 1, // ✅ Single-line fix
          );
        },

        dropdownDecoratorProps: DropDownDecoratorProps(
          dropdownSearchDecoration: InputDecoration(
            suffixIconColor: themecolors().accentColor,
            labelText: label,
            labelStyle: TextStyle(color: colors.accentColor),
            filled: true,
            fillColor: colors.primaryColor,
            isDense: true,
            // ✅ Consistent height
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.accentColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.accentColor, width: 1.8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.accentColor),
            ),
          ),
        ),

        popupProps: PopupPropsMultiSelection.menu(
          showSearchBox: true,
          menuProps: MenuProps(
            backgroundColor: colors.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colors.accentColor),
            ),
          ),
          searchFieldProps: TextFieldProps(
            cursorColor: colors.accentColor,
            style: TextStyle(color: colors.textColor),
            decoration: InputDecoration(
              hintText: "Search...",
              hintStyle: TextStyle(color: colors.accentColor.withValues(alpha: 0.8)),
              filled: true,
              fillColor: colors.primaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.accentColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.accentColor, width: 1.8),
              ),
            ),
          ),
          itemBuilder: (context, item, isSelected) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.accentColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item,
              style: TextStyle(
                color: colors.accentColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void showConfirmationDialog(
      BuildContext context,
      String DialogTitle,
      String DialogText,
      String PositiveButtonName,
      VoidCallback PositiveOnPressed,
      String NegativeButtonName,
      VoidCallback NegativeOnPressed) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: primaryColor,
        title: Text(
          DialogTitle,
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: accentColor),
        ),
        content: Text(DialogText, style: const TextStyle(color: accentColor)),
        actions: [
          TextButton(
              onPressed: PositiveOnPressed,
              child: Text(PositiveButtonName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white))),
          TextButton(
            onPressed: NegativeOnPressed,
            child: Text(NegativeButtonName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Dropdown with custom theme colors and styling
  Widget buildDropdown(
    String label,
    List<String> items,
    String value,
    ValueChanged<String?> onChanged, {
    bool? enabled,
  }) {
    final colors = themecolors();
    final isEnabled = enabled ?? true;

    final Color effectiveTextColor =
        isEnabled ? colors.textColor : colors.accentColor;
    final Color effectiveBorderColor = colors.accentColor;
    final Color effectiveFillColor = isEnabled
        ? colors.primaryColor.withValues(alpha: 0.1)
        : colors.primaryColor.withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownSearch<String>(

        items: items,
        selectedItem: value,
        onChanged: isEnabled ? onChanged : null,
        popupProps: PopupProps.menu(
          showSearchBox: isEnabled,
          disabledItemFn: (_) => !isEnabled,
          interceptCallBacks: !isEnabled, // 👈 Prevents tap
          menuProps: MenuProps(
            backgroundColor: colors.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: colors.accentColor),
            ),
          ),
          searchFieldProps: TextFieldProps(
            decoration: InputDecoration(
              hintText: 'Search...',
              hintStyle: TextStyle(color: effectiveTextColor),
              filled: true,
              fillColor: colors.primaryColor.withValues(alpha: 0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.primaryColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.accentColor),
              ),
            ),
            cursorColor: colors.accentColor,
            style: TextStyle(color: effectiveTextColor),
          ),
          itemBuilder: (context, item, isSelected) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.accentColor.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item,
              style: TextStyle(
                color: colors.accentColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
        dropdownBuilder: (context, selectedItem) {
          return Text(
            selectedItem ?? '',
            style: TextStyle(
              color: effectiveTextColor,
              fontSize: 16,
            ),
          );
        },
        dropdownDecoratorProps: DropDownDecoratorProps(
          dropdownSearchDecoration: InputDecoration(
            suffixIconColor: effectiveBorderColor,
            labelText: label,
            labelStyle: TextStyle(color: effectiveBorderColor),
            filled: true,
            fillColor: effectiveFillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: effectiveBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: effectiveBorderColor, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: effectiveBorderColor),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a custom ListTile with an icon, title, and tap functionality.
  ///
  /// @param icon: The icon to display at the leading edge of the list tile.
  /// @param title: The title text of the list tile.
  /// @param onTap: The callback function to be executed when the list tile is tapped.
  /// @return Widget: A ListTile widget.
  Widget customLT(IconData icon, String title, VoidCallback onTap) {
    /// ListTile: A single fixed-height row that typically contains some text as well as a leading or trailing icon.
    return ListTile(

        /// leading: A widget to display at the leading edge of the list tile.
        leading: Icon(
          /// icon: The icon to display.
          icon,

          /// color: The color of the icon.
          color: Colors.yellow[800],
        ),

        /// title: The primary content of the list tile.
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: accentColor)),

        /// onTap: Called when the user taps this list tile.
        onTap: onTap);
  }

  /// Builds a customizable text input field.
  ///
  /// @param label: The label text for the text field.
  /// @param controller: The controller for the text being edited.
  /// @param keyboardType: The type of keyboard to use for editing the text. Defaults to TextInputType.text.
  /// @param maxLength: The maximum number of characters to allow in the text field.
  /// @param enabled: Whether the text field is enabled for interaction.
  /// @param onChanged: A callback function that is called when the text in the field changes.
  /// @param readOnly: Whether the text field is read-only. Defaults to false.
  /// @return Widget: A Padding widget containing a TextFormField.
  // Make sure this is imported correctly

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool? enabled,
    ValueChanged<String>? onChanged,
    bool readOnly = false,
    ValueChanged<String>? onFieldSubmitted,
    FocusNode? focusNode,
    bool? obscureText,
    Widget? suffix,
    String? Function(String?)? validator, // Added validator parameter
  }) {
    return TextFormField(
      focusNode: focusNode,
      obscureText: obscureText ?? false,
      readOnly: readOnly,
      onChanged: onChanged,
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      enabled: enabled,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator, // Use the provided validator
      style: TextStyle(color: themecolors().textColor),
      cursorColor: themecolors().accentColor,
      decoration: InputDecoration(
        suffixIcon: suffix,
        labelText: label,
        labelStyle: TextStyle(color: themecolors().accentColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().primaryColor),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor, width: 2),
        ),
      ),
    );
  }

  Widget buildDateField(
    String label,
    TextEditingController controller,
    DateTime? date,
    Function(DateTime) onDatePicked,
    BuildContext context,
  ) {
    return TextFormField(
      readOnly: true,
      controller: controller,
      style: TextStyle(color: themecolors().textColor),
      // Light tan text
      cursorColor: Colors.yellow,
      // Gold cursor
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: themecolors().accentColor),
        suffixIcon:
            Icon(Icons.calendar_today, color: themecolors().accentColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
      ),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
          builder: (context, child) {
            // Optionally theme the date picker itself
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: themecolors().accentColor, // Header background
                  onPrimary: themecolors().primaryColor, // Header text
                  onSurface: themecolors().primaryColor, // Body text
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: themecolors().accentColor, // Button text
                  ),
                ),
              ),
              child: child!,
            );
          },
        );

        controller.text =
            "${pickedDate!.day}-${pickedDate.month}-${pickedDate.year}";
        onDatePicked(pickedDate);
            },
    );
  }

  /// Shows a snackbar with a custom message.
  void showSnackbar(BuildContext context, String message) {
    final snackBar = SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontSize: 14, color: Colors.black),
      ),
      backgroundColor: Colors.white,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      duration: const Duration(seconds: 3),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
