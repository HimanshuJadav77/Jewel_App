import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// A [StatelessWidget] that displays the current stock status in a table format.
///
/// This widget presents a summary of various stock categories, including
/// opening balance, pending approvals, closing balance, and stock in different counters.
/// It is designed to be responsive, adjusting font sizes and column spacing
/// based on the screen width for better readability on various devices.
class StockStatus extends StatelessWidget {
  /// Creates a [StockStatus] widget.
  StockStatus({super.key});

  /// A hardcoded list of maps representing various stock categories and their
  /// corresponding piece counts and gross weights for demonstration purposes.
  /// In a real application, this data would typically be fetched from an API or database.
  final List<Map<String, dynamic>> stockData = [
    {"description": "OPENING +", "pcs": 16990, "grosswt": 429191.920},
    {
      "description": "APPROVAL REC_PENDING",
      "pcs": 36501,
      "grosswt": 838649.727
    },
    {"description": "CLOSING", "pcs": 16990, "grosswt": 429191.920},
    {"description": "COUNTER - 1", "pcs": 1, "grosswt": 5.620},
    {"description": "COUNTER - 2", "pcs": 6707, "grosswt": 194933.447},
    {"description": "SHOWROOM", "pcs": 9467, "grosswt": 198726.152},
    {"description": "unscanned", "pcs": 815, "grosswt": 35526.701},
  ];

  @override
  Widget build(BuildContext context) {
    /// Get the current screen width for responsive layout adjustments.
    final screenWidth = MediaQuery.of(context).size.width;

    /// Determine if the screen is considered a small screen (less than 600 logical pixels wide).
    final bool isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        title: Text(
          'Stock Status',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isSmallScreen ? 18 : 22,

            /// Adjusts font size based on screen size.
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,

        /// Centers the title in the app bar.
        backgroundColor: themecolors().primaryColor,

        /// Sets the background color of the app bar.
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 10 : 20),

        /// Adjusts padding based on screen size.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),

            /// Sets a maximum width for the content.
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,

              /// Allows horizontal scrolling if content overflows.
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(themecolors().primaryColor),

                /// Sets the background color for the header row.
                dataRowColor:
                    WidgetStateProperty.all(Colors.white),
                border: TableBorder.all(color: Colors.black),

                /// Defines the border for the table.
                columnSpacing: isSmallScreen ? 40 : 24,

                /// Adjusts spacing between columns.
                horizontalMargin: isSmallScreen ? 10 : 20,

                /// Adjusts horizontal margin of the table.
                columns: const [
                  DataColumn(
                      label: Text('DESCRIPTION',
                          style: TextStyle(color: Colors.white))),

                  /// Column header for 'DESCRIPTION'.
                  DataColumn(
                      label: Text('PCS', style: TextStyle(color: Colors.white)),

                      /// Column header for 'PCS'.
                      numeric: true),

                  /// Indicates that this column contains numeric data (right-aligned).
                  DataColumn(
                      label: Text('GROSSWT',
                          style: TextStyle(color: Colors.white)),

                      /// Column header for 'GROSSWT'.
                      numeric: true),

                  /// Indicates that this column contains numeric data (right-aligned).
                ],
                rows: stockData.map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item['description'],
                        style: TextStyle(fontSize: isSmallScreen ? 13 : 15))),

                    /// Data cell for 'description'.
                    DataCell(Text(item['pcs'].toString(),
                        style: TextStyle(fontSize: isSmallScreen ? 13 : 15))),

                    /// Data cell for 'pcs'.
                    DataCell(Text(item['grosswt'].toStringAsFixed(3),
                        style: TextStyle(fontSize: isSmallScreen ? 13 : 15))),

                    /// Data cell for 'grosswt', formatted to 3 decimal places.
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
