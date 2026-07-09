import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/theme.dart';


class QCbyPage extends StatelessWidget {
  const QCbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'QC by Master',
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
                Icons.check_circle_outline,
                size: 80,
                color: themecolors().primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                'Content for QC by Master goes here.',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  color: themecolors().textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'This page will allow you to manage quality control personnel data.',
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
