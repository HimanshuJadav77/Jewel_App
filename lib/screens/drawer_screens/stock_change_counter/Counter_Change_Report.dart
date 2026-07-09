import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../controller/Counter_Change_Report_Controller.dart';
import '../../../controller/EXL_data.dart';
import '../../../utils/custom_fields.dart';
import '../../login/login_screen.dart' as ThemeColors;

/// A StatefulWidget for the Counter Change Report page.
/// Displays a report of counter changes with filtering by counter change number and date range.
class CounterChangePage extends StatefulWidget {
  /// Creates an instance of [CounterChangePage].
  const CounterChangePage({super.key});

  @override
  State<CounterChangePage> createState() => _CounterChangePageState();
}

/// The state class for [CounterChangePage], managing the UI and logic for the counter change report screen.
/// Handles data fetching, filtering, and exporting the report to PDF or Excel.
class _CounterChangePageState extends State<CounterChangePage> {
  /// Controller for handling counter change report data operations.
  final CounterChangeReportController controller =
      CounterChangeReportController();

  /// Controller for the counter change number input field.
  final TextEditingController counterChangeNoController =
      TextEditingController();

  /// Controller for the from date input field.
  final TextEditingController fromDateController = TextEditingController();

  /// Controller for the to date input field.
  final TextEditingController toDateController = TextEditingController();

  /// Selected start date for the report filter, defaults to the current date.
  DateTime? fromDate;

  /// Selected end date for the report filter, defaults to the current date.
  DateTime? toDate;

  /// List of report data fetched from the server.
  List<Map<String, dynamic>> reportData = [];

  /// Indicates whether data is currently being loaded.
  bool isLoading = false;

  /// Scroll controller for horizontal scrolling in the data table.
  final ScrollController _horizontalScrollController = ScrollController();

  /// Scroll controller for vertical scrolling in the data table.
  final ScrollController _verticalScrollController = ScrollController();

  /// Initializes the text fields with the current date.
  /// Function Name: initState
  /// Function Use: Initializes the text fields with the current date.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void initState() {
    super.initState();
    // fromDateController.text = DateFormat('dd-MM-yyyy').format(fromDate!);
    // toDateController.text = DateFormat('dd-MM-yyyy').format(toDate!);
  }

  /// Disposes of the text field controllers and scroll controllers.
  /// Function Name: dispose
  /// Function Use: Disposes of the text field controllers and scroll controllers when the widget is removed from the tree.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void dispose() {
    counterChangeNoController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  /// Updates the fromDate state and text field when the user selects a new date.
  /// Function Name: _updateFromDate
  /// Function Use: Updates the fromDate state and text field when the user selects a new date.
  /// Function Parameters:
  ///   - DateTime pickedDate: The newly selected date.
  /// Return Type: void
  void _updateFromDate(DateTime pickedDate) {
    setState(() {
      fromDate = pickedDate;
      fromDateController.text =
          DateFormat('dd-MM-yyyy').format(pickedDate); // UI format
    });
  }

  /// Updates the toDate state and text field when the user selects a new date.
  /// Function Name: _updateToDate
  /// Function Use: Updates the toDate state and text field when the user selects a new date.
  /// Function Parameters:
  ///   - DateTime pickedDate: The newly selected date.
  /// Return Type: void
  void _updateToDate(DateTime pickedDate) {
    setState(() {
      toDate = pickedDate;
      toDateController.text =
          DateFormat('dd-MM-yyyy').format(pickedDate); // UI format
    });
  }

  /// Fetches the Counter Change Report data from the API and filters it.
  /// Function Name: fetchReport
  /// Function Use: Fetches the Counter Change Report data from the server, filters it by date range and counter change number, and updates the state.
  /// Function Parameters: None
  /// Return Type: Future<void>
  Future<void> fetchReport() async {
    setState(() => isLoading = true);
    try {
      // Fetch data based on available parameters
      List<Map<String, dynamic>> fetchedData =
          await controller.getCounterChangeReport(
        fromDate: fromDateController.text.isNotEmpty
            ? DateFormat('yyyy-MM-dd').format(fromDate!)
            : "",
        toDate: toDateController.text.isNotEmpty
            ? DateFormat('yyyy-MM-dd').format(toDate!)
            : "",
        counterChangeNumber: counterChangeNoController.text.isNotEmpty
            ? counterChangeNoController.text
            : "",
      );

      reportData = fetchedData; // Use all fetched data

      // Sort the report data by date in descending order
      reportData.sort((a, b) {
        DateTime dateA = DateTime.parse(a["date"]);
        DateTime dateB = DateTime.parse(b["date"]);
        return dateB.compareTo(dateA);
      });
    } catch (e) {
      print("Error: $e");
      const CustomFields()
          .showSnackbar(context, "❌ Error fetching report. Please try again.");
    }
    setState(() => isLoading = false);
  }

  /// Prints the Counter Change Report as a PDF.
  /// Function Name: _printReport
  /// Function Use: Generates and prints the Counter Change Report as a PDF document.
  /// Function Parameters:
  ///   - BuildContext context: The build context for displaying snackbars.
  /// Return Type: Future<void>
  Future<void> _printReport(BuildContext context) async {
    if (reportData.isEmpty) {
      const CustomFields().showSnackbar(context, "No Data Found");
      return;
    }

    await Printing.layoutPdf(onLayout: _generatePdfWithTable);
  }

  /// Generates the PDF content for the Counter Change Report.
  /// Function Name: _generatePdfWithTable
  /// Function Use: Generates the PDF content for the Counter Change Report with a table of data.
  /// Function Parameters:
  ///   - PdfPageFormat format: The page format for the PDF.
  /// Return Type: Future<Uint8List>
  Future<Uint8List> _generatePdfWithTable(PdfPageFormat format) async {
    try {
      final pdf = pw.Document();
      final font = await PdfGoogleFonts.poppinsRegular();

      /// Generate the PDF content
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Counter Change Report',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                defaultColumnWidth: const pw.FlexColumnWidth(),
                children: [
                  // Header row
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Sr.',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Date',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Counter Change No',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Gross Weight',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Less Weight',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Net Weight',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),

                  ///data row
                  // Data rows
                  ...reportData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${index + 1}',
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(_formatDate(row["date"])),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${row["bluck_number"] ?? ""}'),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                              '${row["product_tag"]["gross_weight"] ?? ""}',
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                              '${row["product_tag"]["less_weight"] ?? ""}',
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                              '${row["product_tag"]["net_weight"] ?? ""}',
                              textAlign: pw.TextAlign.right),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ];
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      const CustomFields()
          .showSnackbar(context, "❌ Error generating PDF. Please try again.");
      return Uint8List(0);
    }
  }

  /// Builds the UI for the Counter Change Report screen.
  /// Function Name: build
  /// Function Use: Builds the UI for the Counter Change Report screen, including input fields, action buttons, and a data table.
  /// Function Parameters:
  ///   - BuildContext context: The build context for rendering the widget.
  /// Return Type: Widget
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    /// Build the UI
    return Scaffold(
      backgroundColor: ThemeColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: ThemeColors.primaryColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                isWideScreen
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 400,
                          ),
                          Expanded(
                            child: const CustomFields().buildTextField(
                              label: "Counter Change No*",
                              controller: counterChangeNoController,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: const CustomFields().buildDateField(
                              "From Date*",
                              fromDateController,
                              fromDate,
                              _updateFromDate,
                              context,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: const CustomFields().buildDateField(
                              "To Date*",
                              toDateController,
                              toDate,
                              _updateToDate,
                              context,
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton.outlined(
                            tooltip: "Print Report",
                            onPressed: () {
                              _printReport(context); // ✅ new
                            },
                            icon: const FaIcon(FontAwesomeIcons.print,
                                size: 30, color: Colors.blueAccent),
                          ),
                          const SizedBox(width: 16),
                          IconButton.outlined(
                            tooltip: "Export to Excel",
                            onPressed: () async {
                              if (reportData.isNotEmpty) {
                                await exportCounterChangeToExcel(
                                    reportData, context);
                              } else {
                                const CustomFields()
                                    .showSnackbar(context, "No Data Found");
                              }
                            },
                            icon: const FaIcon(
                              FontAwesomeIcons.solidFileExcel,
                              size: 30,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: fetchReport,
                            icon: const Icon(Icons.search),
                            label: const Text("View"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ThemeColors.accentColor,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 18),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomFields().buildTextField(
                            label: "Counter Change No*",
                            controller: counterChangeNoController,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: const CustomFields().buildDateField(
                                  "From Date*",
                                  fromDateController,
                                  fromDate,
                                  _updateFromDate,
                                  context,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: const CustomFields().buildDateField(
                                  "To Date*",
                                  toDateController,
                                  toDate,
                                  _updateToDate,
                                  context,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton.outlined(
                                tooltip: "Print Report",
                                onPressed: () {
                                  _printReport(context); // ✅ new
                                },
                                icon: const FaIcon(FontAwesomeIcons.print,
                                    size: 30, color: Colors.blueAccent),
                              ),
                              const SizedBox(width: 16),
                              IconButton.outlined(
                                tooltip: "Export to Excel",
                                onPressed: () async {
                                  if (reportData.isNotEmpty) {
                                    await exportCounterChangeToExcel(
                                        reportData, context);
                                  } else {
                                    const CustomFields()
                                        .showSnackbar(context, "No Data Found");
                                  }
                                },
                                icon: const FaIcon(
                                  FontAwesomeIcons.solidFileExcel,
                                  size: 30,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 20),
                              ElevatedButton.icon(
                                onPressed: fetchReport,
                                icon: const Icon(Icons.search),
                                label: const Text("View"),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  backgroundColor: ThemeColors.accentColor,
                                  foregroundColor: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                const SizedBox(height: 20),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : reportData.isEmpty
                            ? const Center(
                                child: Text("No data found",
                                    style: TextStyle(
                                        color: ThemeColors.accentColor)))
                            : Scrollbar(
                                controller: _verticalScrollController,
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  controller: _horizontalScrollController,
                                  scrollDirection: Axis.horizontal,
                                  child: SingleChildScrollView(
                                    controller: _verticalScrollController,
                                    scrollDirection: Axis.vertical,
                                    child: DataTable(
                                      headingRowColor: WidgetStateProperty.all(
                                          ThemeColors.primaryColor),
                                      dataRowColor:
                                          WidgetStateProperty.all(Colors.white),
                                      border:
                                          TableBorder.all(color: Colors.black),
                                      columns: const [
                                        DataColumn(
                                            label: Text("Sr.",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                        DataColumn(
                                            label: Text("Date",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                        DataColumn(
                                            label: Text("Counter Change No",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                        DataColumn(
                                            label: Text("Gross Weight",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                        DataColumn(
                                            label: Text("Less Weight",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                        DataColumn(
                                            label: Text("Net Weight",
                                                style: TextStyle(
                                                    color: ThemeColors
                                                        .textColor))),
                                      ],
                                      rows: List.generate(reportData.length,
                                          (index) {
                                        final row = reportData[index];
                                        return DataRow(cells: [
                                          DataCell(Container(
                                            alignment: Alignment.centerRight,
                                            child: Text('${index + 1}'),
                                          )),
                                          DataCell(Container(
                                            alignment: Alignment.centerLeft,
                                            child:
                                                Text(_formatDate(row["date"])),
                                          )),
                                          DataCell(Container(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                                '${row["bluck_number"] ?? ""}'),
                                          )),
                                          DataCell(Container(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                                '${row["product_tag"]["gross_weight"].toStringAsFixed(3)}'),
                                          )),
                                          DataCell(Container(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                                '${row["product_tag"]["less_weight"].toStringAsFixed(3) ?? ""}'),
                                          )),
                                          DataCell(Container(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                                '${row["product_tag"]["net_weight"].toStringAsFixed(3) ?? ""}'),
                                          )),
                                        ]);
                                      }),
                                    ),
                                  ),
                                ),
                              ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Formats a date string to 'dd/MM/yyyy' format.
  /// Function Name: _formatDate
  /// Function Use: Formats a date string to 'dd/MM/yyyy' format, returning the original string if parsing fails.
  /// Function Parameters:
  ///   - String? dateString: The date string to format.
  /// Return Type: String
  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      return dateString; // fallback to raw if parsing fails
    }
  }
}
