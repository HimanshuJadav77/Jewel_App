import 'dart:io';

import 'package:bhagwatiadmin/screens/drawer_screens/stock_change_counter/Counter_Change_Summary_Detail.dart';
import 'package:bhagwatiadmin/screens/login/login_screen.dart';
import 'package:bhagwatiadmin/utils/custom_button.dart' hide accentColor;
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:universal_html/html.dart' as html; // for Web download

import '../../../controller/Counter_Change_summary_Controller.dart';
import '../../../service/shared_preference_service.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart';

/// A StatefulWidget for the Counter Change Summary page.
/// Displays a summary report of counter changes with filtering by date range and options to export to Excel or PDF.
class CounterChangeSummery extends StatefulWidget {
  /// Creates an instance of [CounterChangeSummery].
  const CounterChangeSummery({super.key});

  @override
  State<CounterChangeSummery> createState() => _CounterChangePageState();
}

/// The state class for [CounterChangeSummery], managing the UI and logic for the counter change summary screen.
/// Handles data fetching, filtering, exporting to Excel/PDF, and displaying detailed dialogs for selected rows.
class _CounterChangePageState extends State<CounterChangeSummery> {
  /// Controller for handling counter change summary data operations.
  final CounterChangeSummaryController controller =
      CounterChangeSummaryController();

  /// Controller for the from date input field.
  final TextEditingController fromDateController = TextEditingController();

  /// Controller for the to date input field.
  final TextEditingController toDateController = TextEditingController();

  /// Scroll controller for vertical scrolling in the data table.
  final ScrollController verticalScrollController = ScrollController();

  /// Scroll controller for horizontal scrolling in the data table.
  final ScrollController horizontalScrollController = ScrollController();

  /// Selected start date for the report filter, defaults to the current date.
  DateTime? fromDate;

  /// Selected end date for the report filter, defaults to the current date.
  DateTime? toDate;

  /// List of report data fetched from the server.
  List<Map<String, dynamic>> reportData = [];

  /// Indicates whether data is currently being loaded.
  bool isLoading = false;
  final sp = SharedPreferenceService();

  String? loggedUser;

  /// Initializes the widget state and sets initial dates for the filter fields.
  /// Function Name: initState
  /// Function Use: Initializes the widget state and sets initial dates for the filter fields.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void initState() {
    super.initState();
    // _setInitialDates();
    getUserInfo();
  }

  /// Disposes of the text field controllers and scroll controllers.
  /// Function Name: dispose
  /// Function Use: Disposes of the text field controllers and scroll controllers when the widget is removed from the tree.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    verticalScrollController.dispose();
    horizontalScrollController.dispose();
    super.dispose();
  }

  Future<void> getUserInfo() async {
    final username = await sp.getString("username");
    final token = await sp.getString("token");

    if (username != null || token != null) {
      setState(() {
        loggedUser = username;
      });
    }
  }

  /// Sets the initial dates for the from and to date fields.
  /// Function Name: _setInitialDates
  /// Function Use: Sets the initial dates for the from and to date fields, formatting them for display.
  /// Function Parameters: None
  /// Return Type: void
  void _setInitialDates() {
    final fmt = DateFormat('dd-MM-yyyy');
    fromDateController.text = fmt.format(fromDate!);
    toDateController.text = fmt.format(toDate!);
  }

  /// Fetches the counter change summary data from the API.
  /// Function Name: _fetchData
  /// Function Use: Fetches counter change summary data from the server based on the selected date range and updates the state.
  /// Function Parameters: None
  /// Return Type: Future<void>
  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await controller.getCounterChangeReport(
        fromDate: DateFormat('yyyy-MM-dd').format(fromDate!), // API format
        toDate: DateFormat('yyyy-MM-dd').format(toDate!), // API format
      );
      setState(() => reportData = data);
    } catch (e) {
      debugPrint("Error fetching summary: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to fetch data')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// Exports the counter change summary data to an Excel file.
  /// Function Name: exportToExcel
  /// Function Use: Exports the counter change summary data to an Excel file, saving it to the device or triggering a download on the web.
  /// Function Parameters: None
  /// Return Type: Future<void>
  Future<void> exportToExcel() async {
    if (reportData.isEmpty) {
      const CustomFields().showSnackbar(context, "No Data Found");
    } else {
      final Excel excel = Excel.createExcel();
      final Sheet sheet = excel['Counter Summary'];

      // Header row
      sheet.appendRow([
        TextCellValue('Sr No'),
        TextCellValue('Date'),
        TextCellValue('Counter Change No'),
        TextCellValue('Pieces'),
        TextCellValue('Gross Wt'),
        TextCellValue('Net Wt'),
        TextCellValue('New Counter'),
        TextCellValue('Remark'),
      ]);

      // Data rows
      for (int i = 0; i < reportData.length; i++) {
        final row = reportData[i];
        // Calculate NetWt (assuming no less_weight for now)
        final netWt = row['gross_weight'] as double;
        sheet.appendRow([
          TextCellValue((i + 1).toString()),
          TextCellValue(_formatUIDate(row['date'])),
          TextCellValue('${row['group_data']}'),
          TextCellValue('${row['pieces']}'),
          TextCellValue('${row['gross_weight'].toStringAsFixed(3)}'),
          TextCellValue(netWt.toStringAsFixed(3)),
          TextCellValue('${row['stock_counter_id']}'),
          TextCellValue('N/A'),
        ]);
      }

      // Footer (Total)
      final totalPcs =
          reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
      final totalGross = reportData.fold<double>(
        0.0,
        (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
      );
      final totalNetWt = reportData.fold<double>(
        0.0,
        (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
      );

      sheet.appendRow([
        TextCellValue(''),
        TextCellValue('Total'),
        TextCellValue('-'),
        TextCellValue(totalPcs.toString()),
        TextCellValue(totalGross.toStringAsFixed(3)),
        TextCellValue(totalNetWt.toStringAsFixed(3)),
        TextCellValue('-'),
        TextCellValue('-'),
      ]);

      final Uint8List fileBytes = Uint8List.fromList(excel.encode()!);

      if (kIsWeb) {
        final blob = html.Blob([fileBytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", "Counter_Change_Summary.xlsx")
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        try {
          Directory downloadPath = Directory("/storage/emulated/0/Download");
          final file =
              await File("${downloadPath.path}/Counter_Change_Summary.xlsx")
                  .writeAsBytes(fileBytes);
          print(file.path);
          const CustomFields()
              .showSnackbar(context, "Excel Saved successfully In Downloads");
        } catch (e) {
          print(e);
        }
      }
    }
  }

  /// Prints the counter change summary report as a PDF.
  /// Function Name: _printReport
  /// Function Use: Generates and prints the counter change summary report as a PDF document.
  /// Function Parameters: None
  /// Return Type: Future<void>
  Future<void> _printReport() async {
    if (reportData.isNotEmpty) {
      await Printing.layoutPdf(onLayout: _generatePdfWithTable);
    } else {
      const CustomFields().showSnackbar(context, "No Data Found");
    }
  }

  /// Generates the PDF content for the counter change summary report.
  /// Function Name: _generatePdfWithTable
  /// Function Use: Generates the PDF content for the counter change summary report with a table of data.
  /// Function Parameters:
  ///   - PdfPageFormat format: The page format for the PDF.
  /// Return Type: Future<Uint8List>
  Future<Uint8List> _generatePdfWithTable(PdfPageFormat format) async {
    try {
      final pdf = pw.Document();
      final font = await PdfGoogleFonts.poppinsRegular();

      final totalPcs =
          reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
      final totalGross = reportData.fold<double>(
        0.0,
        (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
      );
      final totalNetWt = reportData.fold<double>(
        0.0,
        (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Counter Change Summary Report',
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
                        child: pw.Text('Sr No',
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
                        child: pw.Text('group_data',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Pieces',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Gross Wt',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Net Wt',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('New Counter',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Remark',
                            style: pw.TextStyle(
                                font: font, fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Data rows
                  ...reportData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    final netWt = row['gross_weight'] as double;
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${index + 1}',
                              textAlign: pw.TextAlign.center),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(_formatUIDate(row['date'])),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${row['group_data']}',
                              textAlign: pw.TextAlign.center),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${row['pieces']}',
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${row['gross_weight']}',
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(netWt.toStringAsFixed(3),
                              textAlign: pw.TextAlign.right),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${row['stock_counter_id']}',
                              textAlign: pw.TextAlign.center),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('N/A', textAlign: pw.TextAlign.left),
                        ),
                      ],
                    );
                  }),
                  // Footer row
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('', textAlign: pw.TextAlign.center),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Total', textAlign: pw.TextAlign.left),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('-', textAlign: pw.TextAlign.center),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(totalPcs.toString(),
                            textAlign: pw.TextAlign.right),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(totalGross.toStringAsFixed(3),
                            textAlign: pw.TextAlign.right),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(totalNetWt.toStringAsFixed(3),
                            textAlign: pw.TextAlign.right),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('-', textAlign: pw.TextAlign.center),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('-', textAlign: pw.TextAlign.left),
                      ),
                    ],
                  ),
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

  /// Creates a styled header cell for the counter change summary table.
  /// Function Name: tableHeaderCell
  /// Function Use: Creates a styled header cell for the counter change summary table with a specified label.
  /// Function Parameters:
  ///   - String label: The text to display in the header cell.
  /// Return Type: Widget
  Widget tableHeaderCell(String label) => Container(
        color: themecolors().primaryColor,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: Text(
          label,
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          textAlign: TextAlign.center,
        ),
      );

  /// Creates a styled data cell for the counter change summary table.
  /// Function Name: tableDataCell
  /// Function Use: Creates a styled data cell for the counter change summary table with configurable text, alignment, and tap handling.
  /// Function Parameters:
  ///   - FontWeight? fontWeight: The font weight for the text (can be null for default).
  ///   - String value: The text content to display in the cell.
  ///   - TextAlign align: The text alignment (defaults to left).
  ///   - VoidCallback? onTap: Optional callback for tap events.
  /// Return Type: TableCell
  TableCell tableDataCell(FontWeight? fontWeight, String value,
          {TextAlign align = TextAlign.left, VoidCallback? onTap}) =>
      TableCell(
        child: Container(
          color: Colors.white,
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: align == TextAlign.right
              ? Alignment.centerRight
              : align == TextAlign.center
                  ? Alignment.center
                  : Alignment.centerLeft,
          child: InkWell(
            onTap: onTap,
            child: Text(
              value,
              style: TextStyle(fontWeight: fontWeight),
              textAlign: align,
            ),
          ),
        ),
      );

  /// Builds the main UI of the counter change summary screen.
  /// Function Name: build
  /// Function Use: Builds the main UI for the counter change summary screen, including filter controls and a data table.
  /// Function Parameters:
  ///   - BuildContext context: The build context for rendering the widget.
  /// Return Type: Widget
  @override
  Widget build(BuildContext context) {
    final totalPcs =
        reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
    final totalGross = reportData.fold<double>(
      0.0,
      (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
    );

    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: themecolors().primaryColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                isWide ? _buildWideFilters() : _buildMobileFilters(),
                const SizedBox(height: 20),
                Expanded(child: _buildTable(totalPcs, totalGross)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the filter controls for wide screens (desktop/tablet).
  /// Function Name: _buildWideFilters
  /// Function Use: Builds the filter controls for wide screens, arranging them in a single row with date pickers and action buttons.
  /// Function Parameters: None
  /// Return Type: Widget
  Widget _buildWideFilters() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const SizedBox(
          width: 600,
        ),
        Expanded(
          child: const CustomFields().buildDateField(
            "From Date*",
            fromDateController,
            fromDate,
            (picked) {
              setState(() {
                fromDate = picked;
                fromDateController.text =
                    DateFormat('dd-MM-yyyy').format(picked);
              });
            },
            context,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: const CustomFields().buildDateField(
            "To Date*",
            toDateController,
            toDate,
            (picked) {
              setState(() {
                toDate = picked;
                toDateController.text = DateFormat('dd-MM-yyyy').format(picked);
              });
            },
            context,
          ),
        ),
        const SizedBox(width: 16),
        IconButton.outlined(
          tooltip: "Print Report",
          onPressed: _printReport,
          icon: const FaIcon(FontAwesomeIcons.print,
              size: 30, color: Colors.blueAccent),
        ),
        const SizedBox(width: 16),
        IconButton.outlined(
          tooltip: "Export to Excel",
          onPressed: () async {
            exportToExcel();
          },
          icon: const FaIcon(
            FontAwesomeIcons.solidFileExcel,
            color: Colors.green,
            size: 30,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
            width: 100,
            height: 42,
            child:
                CustomButton(fontSize: 18, text: "View", onPressed: _fetchData))
      ],
    );
  }

  /// Builds the filter controls for mobile screens.
  /// Function Name: _buildMobileFilters
  /// Function Use: Builds the filter controls for mobile screens, arranging them in a column with date pickers and action buttons.
  /// Function Parameters: None
  /// Return Type: Widget
  Widget _buildMobileFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CustomFields().buildDateField(
          "From Date*",
          fromDateController,
          fromDate,
          (picked) {
            setState(() {
              fromDate = picked;
              fromDateController.text = DateFormat('dd-MM-yyyy').format(picked);
            });
          },
          context,
        ),
        const SizedBox(height: 12),
        const CustomFields().buildDateField(
          "To Date*",
          toDateController,
          toDate,
          (picked) {
            setState(() {
              toDate = picked;
              toDateController.text = DateFormat('dd-MM-yyyy').format(picked);
            });
          },
          context,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const SizedBox(width: 16),
            IconButton.outlined(
              tooltip: "Print Report",
              onPressed: _printReport,
              icon: const FaIcon(FontAwesomeIcons.print,
                  size: 30, color: Colors.blueAccent),
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              tooltip: "Export to Excel",
              onPressed: () async {
                exportToExcel();
              },
              icon: const FaIcon(
                FontAwesomeIcons.solidFileExcel,
                color: Colors.green,
                size: 30,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
                width: 100,
                height: 42,
                child: CustomButton(
                    fontSize: 18.00, text: "View", onPressed: _fetchData))
          ],
        ),
      ],
    );
  }

  /// Builds the data table showing the counter change summary.
  /// Function Name: _buildTable
  /// Function Use: Builds a scrollable data table displaying the counter change summary with clickable rows and a footer for totals.
  /// Function Parameters:
  ///   - int totalPcs: The total number of pieces across all records.
  ///   - double totalGross: The total gross weight across all records.
  /// Return Type: Widget
  Widget _buildTable(int totalPcs, double totalGross) {
    // Calculate total NetWt (assuming NetWt = GrossWt for now)
    final totalNetWt = reportData.fold<double>(
      0.0,
      (sum, r) => sum + (r['gross_weight'] as num).toDouble(),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reportData.isEmpty
              ? Center(
                  child: Text(
                    "No data found",
                    style: TextStyle(color: themecolors().accentColor),
                  ),
                )
              : Scrollbar(
                  controller: verticalScrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: verticalScrollController,
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      controller: horizontalScrollController,
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Table(
                            border: TableBorder.all(color: Colors.black),
                            columnWidths: {
                              0: const FixedColumnWidth(60), // Sr No
                              1: const FixedColumnWidth(100), // Date
                              2: const FixedColumnWidth(100), // group_data
                              3: const FixedColumnWidth(100), // Pieces
                              4: const FixedColumnWidth(100), // Gross Wt
                              5: const FixedColumnWidth(100), // Net Wt
                              6: const FixedColumnWidth(120), // New Counter
                              7: const FixedColumnWidth(150), // Remark
                              8: FixedColumnWidth(
                                  loggedUser == "superadmin" ? 120 : 0), // Undo
                            },
                            children: [
                              TableRow(children: [
                                tableHeaderCell("Sr No"),
                                tableHeaderCell("Date"),
                                tableHeaderCell("Counter Change No."),
                                tableHeaderCell("Pieces"),
                                tableHeaderCell("Gross Wt"),
                                tableHeaderCell("Net Wt"),
                                tableHeaderCell("New Counter"),
                                tableHeaderCell("Remark"),
                                loggedUser == "superadmin"
                                    ? tableHeaderCell("Undo")
                                    : const SizedBox(),
                              ]),
                            ],
                          ),
                          Table(
                            border: TableBorder.all(
                                color: themecolors().primaryColor),
                            columnWidths: {
                              0: const FixedColumnWidth(60),
                              1: const FixedColumnWidth(100),
                              2: const FixedColumnWidth(100),
                              3: const FixedColumnWidth(100),
                              4: const FixedColumnWidth(100),
                              5: const FixedColumnWidth(100),
                              6: const FixedColumnWidth(120),
                              7: const FixedColumnWidth(150),
                              8: FixedColumnWidth(
                                  loggedUser == "superadmin" ? 120 : 0),
                            },
                            children: [
                              ...reportData.asMap().entries.map((entry) {
                                final index = entry.key;
                                final row = entry.value;
                                // Calculate NetWt (assuming no less_weight for now)
                                final netWt = row['gross_weight'].toDouble();
                                return TableRow(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                  ),
                                  children: [
                                    tableDataCell(
                                      null,
                                      (index + 1).toString(),
                                      align: TextAlign.center,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      _formatUIDate(row['date']),
                                      align: TextAlign.center,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      row['group_data'].toString(),
                                      align: TextAlign.right,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      row['pieces'].toString(),
                                      align: TextAlign.right,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      row['gross_weight'].toStringAsFixed(3),
                                      align: TextAlign.right,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      netWt.toStringAsFixed(3),
                                      align: TextAlign.right,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      row['stock_counter_id'].toString(),
                                      align: TextAlign.center,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    tableDataCell(
                                      null,
                                      "N/A",
                                      align: TextAlign.left,
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                CounterChangeSummaryDetailPage(
                                                    counterChangeNumber:
                                                        row["group_data"]
                                                            .toString()),
                                          )),
                                    ),
                                    loggedUser == "superadmin"
                                        ? Container(
                                            height: 50,
                                            color: Colors.white,
                                            child: Center(
                                              child: IconButton(
                                                onPressed: () {
                                                  const CustomFields()
                                                      .showConfirmationDialog(
                                                    context,
                                                    "Undo",
                                                    "Are Sure To Undo Counter?",
                                                    "Cancel",
                                                    () =>
                                                        Navigator.pop(context),
                                                    "Undo",
                                                    () async {
                                                      Navigator.pop(context);
                                                      await CounterChangeSummaryController()
                                                          .deleteBunchEntry(
                                                              context,
                                                              row['group_data']
                                                                  .toString());
                                                      _fetchData();
                                                    },
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.undo,
                                                  color: Colors.red,
                                                  size: 24,
                                                ),
                                              ),
                                            ),
                                          )
                                        : const SizedBox(),
                                  ],
                                );
                              }),
                              // Footer Row
                              TableRow(children: [
                                tableDataCell(FontWeight.bold, "Total",
                                    align: TextAlign.center),
                                tableDataCell(null, "--",
                                    align: TextAlign.center),
                                tableDataCell(null, "--",
                                    align: TextAlign.left),
                                tableDataCell(
                                    FontWeight.bold, totalPcs.toString(),
                                    align: TextAlign.right),
                                tableDataCell(FontWeight.bold,
                                    totalGross.toStringAsFixed(3),
                                    align: TextAlign.right),
                                tableDataCell(FontWeight.bold,
                                    totalNetWt.toStringAsFixed(3),
                                    align: TextAlign.right),
                                tableDataCell(null, "--",
                                    align: TextAlign.center),
                                tableDataCell(null, "--",
                                    align: TextAlign.left),
                                tableDataCell(null, "--",
                                    align: TextAlign.center),
                              ]),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  /// Shows a dialog with row details and an action button when a row is tapped.
  /// Function Name: _showRowDetailsDialog
  /// Function Use: Displays a dialog with detailed information about a selected row, including a table of associated items.
  /// Function Parameters:
  ///   - BuildContext context: The build context for showing the dialog.
  ///   - Map<String, dynamic> row: The data for the tapped row.
  ///   - int index: The index of the tapped row.
  /// Return Type: void
  void _showRowDetailsDialog(
      BuildContext context, Map<String, dynamic> row, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: primaryColor,
          title: const Text(
            "Row Details",
            style: TextStyle(color: accentColor, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Sr No: ${index + 1}",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text("Date: ${_formatUIDate(row['date'])}",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text("Group Code: ${row['group_data']}",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text("Pieces: ${row['pieces']}",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text("Gross Weight: ${row['gross_weight'].toStringAsFixed(3)}",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(
                height: 15,
              ),
              const Text("List Of The Items : ",
                  style: TextStyle(
                      color: accentColor, fontWeight: FontWeight.bold)),
              const SizedBox(
                height: 15,
              ),
              Table(
                border: TableBorder.all(color: Colors.black),
                columnWidths: const {
                  0: FixedColumnWidth(100), // Lot No
                  1: FixedColumnWidth(200), // Tag Ids
                },
                children: [
                  // Header Row
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey[800]),
                    children: [
                      tableHeaderCell("Lot No"),
                      tableHeaderCell("Tag Ids"),
                    ],
                  ),
                  // Data Rows
                  TableRow(
                    children: [
                      tableDataCell(FontWeight.bold, "456",
                          align: TextAlign.center),
                      tableDataCell(FontWeight.bold, "202500001, 202500002",
                          align: TextAlign.center),
                    ],
                  ),
                  TableRow(
                    children: [
                      tableDataCell(FontWeight.bold, "123",
                          align: TextAlign.center),
                      tableDataCell(FontWeight.bold, "202500003 , 202500004",
                          align: TextAlign.center),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Ok",
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  )),
            ),
          ],
        );
      },
    );
  }

  /// Formats a date string from the API into a readable format.
  /// Function Name: _formatUIDate
  /// Function Use: Formats a date string from the API into 'dd-MM-yyyy' format, returning the original string if parsing fails.
  /// Function Parameters:
  ///   - String? dateString: The date string to format (expected format: yyyy-MM-dd).
  /// Return Type: String
  String _formatUIDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(parsedDate);
    } catch (e) {
      return dateString; // fallback to original string
    }
  }
}
