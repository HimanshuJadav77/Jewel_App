import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/theme.dart';


/// A StatelessWidget that represents the Customer Data Master page.
/// 
/// This widget provides a user interface for managing customer data in the application.
/// It displays a simple welcome message and icon, and can be extended to include
/// customer data management functionality in the future.
class CustomerDataPage extends StatelessWidget {
  /// Creates a new instance of [CustomerDataPage].
  /// 
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const CustomerDataPage({super.key});

  /// Describes the part of the user interface represented by this widget.
  /// 
  /// The [build] method is called whenever this widget is included in the widget tree.
  /// It returns a [Scaffold] widget that provides the basic layout structure
  /// for the customer data management interface.
  /// 
  /// The [context] parameter contains the location of this widget in the widget tree.
  /// 
  /// Returns a [Widget] that represents the customer data management interface.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Customer Data Master',
          style: GoogleFonts.poppins(
            color: themecolors().accentColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: themecolors().primaryColor,
        iconTheme: IconThemeData(color: themecolors().accentColor),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 80,
                color: themecolors().primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                'Content for Customer Data Master goes here.',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  color: themecolors().textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'This page will allow you to manage customer data.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: themecolors().accentColor,
                ),
                textAlign: TextAlign.center,
              ),
              // You can add your forms, lists, etc., here.
            ],
          ),
        ),
      ),
    );
  }
}
