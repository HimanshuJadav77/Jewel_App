import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:bhagwatiadmin/features/stock/controllers/counter_change_report_controller.dart';
import 'package:bhagwatiadmin/features/stock/controllers/exl_data_controller.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_date_picker.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';

class CounterChangePage extends StatefulWidget {
  const CounterChangePage({super.key});

  @override
  State<CounterChangePage> createState() => _CounterChangePageState();
}

class _CounterChangePageState extends State<CounterChangePage> {
  final CounterChangeReportController controller = CounterChangeReportController();
  final TextEditingController counterChangeNoController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();

  DateTime? fromDate;
  DateTime? toDate;

  List<Map<String, dynamic>> reportData = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = now;
    toDate = now;
    fromDateController.text = DateFormat('dd-MM-yyyy').format(now);
    toDateController.text = DateFormat('dd-MM-yyyy').format(now);
    fetchReport();
  }

  @override
  void dispose() {
    counterChangeNoController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  void _updateFromDate(DateTime pickedDate) {
    setState(() {
      fromDate = pickedDate;
      fromDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
    });
  }

  void _updateToDate(DateTime pickedDate) {
    setState(() {
      toDate = pickedDate;
      toDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
    });
  }

  Future<void> fetchReport() async {
    setState(() => isLoading = true);
    try {
      List<Map<String, dynamic>> fetchedData = await controller.getCounterChangeReport(
        fromDate: fromDateController.text.isNotEmpty ? DateFormat('yyyy-MM-dd').format(fromDate!) : "",
        toDate: toDateController.text.isNotEmpty ? DateFormat('yyyy-MM-dd').format(toDate!) : "",
        counterChangeNumber: counterChangeNoController.text.isNotEmpty ? counterChangeNoController.text : "",
      );

      reportData = fetchedData; 
      reportData.sort((a, b) {
        DateTime dateA = DateTime.parse(a["date"]);
        DateTime dateB = DateTime.parse(b["date"]);
        return dateB.compareTo(dateA);
      });
    } catch (e) {
      if(mounted) AppSnackbar.showError(context, "❌ Error fetching report. Please try again.");
    }
    if(mounted) setState(() => isLoading = false);
  }

  Future<void> _printReport(BuildContext context) async {
    if (reportData.isEmpty) {
      AppSnackbar.showWarning(context, "No Data Found");
      return;
    }
    await Printing.layoutPdf(onLayout: _generatePdfWithTable);
  }

  Future<Uint8List> _generatePdfWithTable(PdfPageFormat format) async {
    try {
      final pdf = pw.Document();
      final font = await PdfGoogleFonts.poppinsRegular();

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
                  style: pw.TextStyle(font: font, fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                defaultColumnWidth: const pw.FlexColumnWidth(),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Sr.', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Date', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Counter Change No', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Gross Weight', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Less Weight', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Net Weight', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  ...reportData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    return pw.TableRow(
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${index + 1}', textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_formatDate(row["date"]))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row["bluck_number"] ?? ""}')),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row["product_tag"]["gross_weight"] ?? ""}', textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row["product_tag"]["less_weight"] ?? ""}', textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row["product_tag"]["net_weight"] ?? ""}', textAlign: pw.TextAlign.right)),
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
      AppSnackbar.showError(context, "❌ Error generating PDF. Please try again.");
      return Uint8List(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppSpacing.p16,
        child: AppCard(
          padding: AppSpacing.p16,
          child: Column(
            children: [
              if (isWideScreen)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: "Counter Change No*",
                        controller: counterChangeNoController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      flex: 2,
                      child: AppDatePicker(
                        label: "From Date*",
                        controller: fromDateController,
                        selectedDate: fromDate,
                        onDateSelected: _updateFromDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      flex: 2,
                      child: AppDatePicker(
                        label: "To Date*",
                        controller: toDateController,
                        selectedDate: toDate,
                        onDateSelected: _updateToDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    IconButton.outlined(
                      tooltip: "Print Report",
                      onPressed: () => _printReport(context),
                      icon: const FaIcon(FontAwesomeIcons.print, color: AppColors.info),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    IconButton.outlined(
                      tooltip: "Export to Excel",
                      onPressed: () async {
                        if (reportData.isNotEmpty) {
                          await exportCounterChangeToExcel(reportData, context);
                        } else {
                          AppSnackbar.showWarning(context, "No Data Found");
                        }
                      },
                      icon: const FaIcon(FontAwesomeIcons.solidFileExcel, color: AppColors.success),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    AppButton(
                      label: "View",
                      icon: Icons.search,
                      onPressed: fetchReport,
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: "Counter Change No*",
                      controller: counterChangeNoController,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: AppDatePicker(
                            label: "From Date*",
                            controller: fromDateController,
                            selectedDate: fromDate,
                            onDateSelected: _updateFromDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        Expanded(
                          child: AppDatePicker(
                            label: "To Date*",
                            controller: toDateController,
                            selectedDate: toDate,
                            onDateSelected: _updateToDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton.outlined(
                          tooltip: "Print Report",
                          onPressed: () => _printReport(context),
                          icon: const FaIcon(FontAwesomeIcons.print, color: AppColors.info),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        IconButton.outlined(
                          tooltip: "Export to Excel",
                          onPressed: () async {
                            if (reportData.isNotEmpty) {
                              await exportCounterChangeToExcel(reportData, context);
                            } else {
                              AppSnackbar.showWarning(context, "No Data Found");
                            }
                          },
                          icon: const FaIcon(FontAwesomeIcons.solidFileExcel, color: AppColors.success),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        AppButton(
                          label: "View",
                          icon: Icons.search,
                          onPressed: fetchReport,
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : reportData.isEmpty
                        ? Center(child: Text("No data found", style: AppTypography.subtitle))
                        : AppDataTable(
                            columns: const [
                              "Sr.",
                              "Date",
                              "Counter Change No",
                              "Gross Weight",
                              "Less Weight",
                              "Net Weight",
                            ],
                            rows: reportData.asMap().entries.map((entry) {
                              final index = entry.key;
                              final row = entry.value;
                              return DataRow(
                                cells: [
                                  DataCell(Text('${index + 1}')),
                                  DataCell(Text(_formatDate(row["date"]))),
                                  DataCell(Text('${row["bluck_number"] ?? ""}')),
                                  DataCell(Text('${row["product_tag"]["gross_weight"].toStringAsFixed(3)}')),
                                  DataCell(Text('${row["product_tag"]["less_weight"].toStringAsFixed(3) ?? ""}')),
                                  DataCell(Text('${row["product_tag"]["net_weight"].toStringAsFixed(3) ?? ""}')),
                                ],
                              );
                            }).toList(),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      return dateString;
    }
  }
}
