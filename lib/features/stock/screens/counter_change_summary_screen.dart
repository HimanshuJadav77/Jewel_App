import 'dart:io';

import 'package:bhagwatiadmin/features/stock/screens/counter_change_summary_detail_screen.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_date_picker.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:universal_html/html.dart' as html; // for Web download

import 'package:bhagwatiadmin/features/stock/controllers/counter_change_summary_controller.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart'; // Keeping for showConfirmationDialog

class CounterChangeSummery extends StatefulWidget {
  const CounterChangeSummery({super.key});

  @override
  State<CounterChangeSummery> createState() => _CounterChangePageState();
}

class _CounterChangePageState extends State<CounterChangeSummery> {
  final CounterChangeSummaryController controller = CounterChangeSummaryController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  
  DateTime? fromDate;
  DateTime? toDate;

  List<Map<String, dynamic>> reportData = [];
  bool isLoading = false;
  final sp = SharedPreferenceService();

  String? loggedUser;

  @override
  void initState() {
    super.initState();
    getUserInfo();
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  Future<void> getUserInfo() async {
    final username = await sp.getString("username");
    final token = await sp.getString("token");

    if (username != null || token != null) {
      if(mounted) {
        setState(() {
          loggedUser = username;
        });
      }
    }
    final now = DateTime.now();
    fromDate = now;
    toDate = now;
    fromDateController.text = DateFormat('dd-MM-yyyy').format(now);
    toDateController.text = DateFormat('dd-MM-yyyy').format(now);
    await _fetchData();
  }

  Future<void> _fetchData() async {
    if (fromDate == null || toDate == null) {
      AppSnackbar.showWarning(context, "Please select both from and to dates");
      return;
    }
    setState(() {
      isLoading = true;
    });
    try {
      final data = await controller.getCounterChangeReport(
        fromDate: DateFormat('yyyy-MM-dd').format(fromDate!),
        toDate: DateFormat('yyyy-MM-dd').format(toDate!), 
      );
      if(mounted) setState(() => reportData = data);
    } catch (e) {
      debugPrint("Error fetching summary: $e");
      if(mounted) AppSnackbar.showError(context, "Failed to fetch data");
    } finally {
      if(mounted) setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> exportToExcel() async {
    if (reportData.isEmpty) {
      AppSnackbar.showWarning(context, "No Data Found");
    } else {
      final Excel excel = Excel.createExcel();
      final Sheet sheet = excel['Counter Summary'];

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

      for (int i = 0; i < reportData.length; i++) {
        final row = reportData[i];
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

      final totalPcs = reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
      final totalGross = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble(),);
      final totalNetWt = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble(),);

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
        html.AnchorElement(href: url)
          ..setAttribute("download", "Counter_Change_Summary.xlsx")
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        try {
          Directory downloadPath = Directory("/storage/emulated/0/Download");
          await File("${downloadPath.path}/Counter_Change_Summary.xlsx").writeAsBytes(fileBytes);
          if(mounted) AppSnackbar.showSuccess(context, "Excel Saved successfully In Downloads");
        } catch (_) {}
      }
    }
  }

  Future<void> _printReport() async {
    if (reportData.isNotEmpty) {
      await Printing.layoutPdf(onLayout: _generatePdfWithTable);
    } else {
      AppSnackbar.showWarning(context, "No Data Found");
    }
  }

  Future<Uint8List> _generatePdfWithTable(PdfPageFormat format) async {
    try {
      final pdf = pw.Document();
      final font = await PdfGoogleFonts.poppinsRegular();

      final totalPcs = reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
      final totalGross = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble(),);
      final totalNetWt = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble(),);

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
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Sr No', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Date', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Counter Change No', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Pieces', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Gross Wt', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Net Wt', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('New Counter', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Remark', style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  ...reportData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    final netWt = row['gross_weight'] as double;
                    return pw.TableRow(
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${index + 1}', textAlign: pw.TextAlign.center)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_formatUIDate(row['date']))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row['group_data']}', textAlign: pw.TextAlign.center)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row['pieces']}', textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row['gross_weight']}', textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(netWt.toStringAsFixed(3), textAlign: pw.TextAlign.right)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('${row['stock_counter_id']}', textAlign: pw.TextAlign.center)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('N/A', textAlign: pw.TextAlign.left)),
                      ],
                    );
                  }),
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('', textAlign: pw.TextAlign.center)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Total', textAlign: pw.TextAlign.left)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('-', textAlign: pw.TextAlign.center)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(totalPcs.toString(), textAlign: pw.TextAlign.right)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(totalGross.toStringAsFixed(3), textAlign: pw.TextAlign.right)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(totalNetWt.toStringAsFixed(3), textAlign: pw.TextAlign.right)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('-', textAlign: pw.TextAlign.center)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('-', textAlign: pw.TextAlign.left)),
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
      AppSnackbar.showError(context, "❌ Error generating PDF. Please try again.");
      return Uint8List(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPcs = reportData.fold<int>(0, (sum, row) => sum + (row['pieces'] as int));
    final totalGross = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble());
    final totalNetWt = reportData.fold<double>(0.0, (sum, r) => sum + (r['gross_weight'] as num).toDouble());

    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppSpacing.p16,
        child: AppCard(
          padding: AppSpacing.p16,
          child: Column(
            children: [
              isWide ? _buildWideFilters() : _buildMobileFilters(),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : reportData.isEmpty
                        ? Center(child: Text("No data found", style: AppTypography.subtitle))
                        : AppDataTable(
                            columns: [
                              "Sr No",
                              "Date",
                              "Counter Change No.",
                              "Pieces",
                              "Gross Wt",
                              "Net Wt",
                              "New Counter",
                              "Remark",
                              if (loggedUser == "superadmin") "Undo",
                            ],
                            rows: [
                              ...reportData.asMap().entries.map((entry) {
                                final index = entry.key;
                                final row = entry.value;
                                final netWt = row['gross_weight'].toDouble();
                                
                                return DataRow(
                                  onSelectChanged: (_) {
                                    Navigator.push(context, MaterialPageRoute(
                                      builder: (context) => CounterChangeSummaryDetailPage(
                                        counterChangeNumber: row["group_data"].toString(),
                                      ),
                                    ));
                                  },
                                  cells: [
                                    DataCell(Text((index + 1).toString())),
                                    DataCell(Text(_formatUIDate(row['date']))),
                                    DataCell(Text(row['group_data'].toString())),
                                    DataCell(Text(row['pieces'].toString())),
                                    DataCell(Text(row['gross_weight'].toStringAsFixed(3))),
                                    DataCell(Text(netWt.toStringAsFixed(3))),
                                    DataCell(Text(row['stock_counter_id'].toString())),
                                    DataCell(const Text("N/A")),
                                    if (loggedUser == "superadmin")
                                      DataCell(
                                        IconButton(
                                          onPressed: () {
                                            const CustomFields().showConfirmationDialog(
                                              context,
                                              "Undo",
                                              "Are Sure To Undo Counter?",
                                              "Cancel",
                                              () => Navigator.pop(context),
                                              "Undo",
                                              () async {
                                                Navigator.pop(context);
                                                await CounterChangeSummaryController().deleteBunchEntry(context, row['group_data'].toString());
                                                _fetchData();
                                              },
                                            );
                                          },
                                          icon: const Icon(Icons.undo, color: AppColors.error),
                                        ),
                                      ),
                                  ],
                                );
                              }),
                              DataRow(
                                color: WidgetStateProperty.all(AppColors.surface),
                                cells: [
                                  DataCell(Text("Total", style: AppTypography.subtitle)),
                                  DataCell(Text("--", style: AppTypography.subtitle)),
                                  DataCell(Text("--", style: AppTypography.subtitle)),
                                  DataCell(Text(totalPcs.toString(), style: AppTypography.subtitle)),
                                  DataCell(Text(totalGross.toStringAsFixed(3), style: AppTypography.subtitle)),
                                  DataCell(Text(totalNetWt.toStringAsFixed(3), style: AppTypography.subtitle)),
                                  DataCell(Text("--", style: AppTypography.subtitle)),
                                  DataCell(Text("--", style: AppTypography.subtitle)),
                                  if (loggedUser == "superadmin") DataCell(Text("--", style: AppTypography.subtitle)),
                                ],
                              ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWideFilters() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Spacer(),
        Expanded(
          flex: 2,
          child: AppDatePicker(
            label: "From Date*",
            controller: fromDateController,
            selectedDate: fromDate,
            onDateSelected: (picked) {
              setState(() {
                fromDate = picked;
                fromDateController.text = DateFormat('dd-MM-yyyy').format(picked);
              });
            },
          ),
        ),
        const SizedBox(width: AppSpacing.s16),
        Expanded(
          flex: 2,
          child: AppDatePicker(
            label: "To Date*",
            controller: toDateController,
            selectedDate: toDate,
            onDateSelected: (picked) {
              setState(() {
                toDate = picked;
                toDateController.text = DateFormat('dd-MM-yyyy').format(picked);
              });
            },
          ),
        ),
        const SizedBox(width: AppSpacing.s16),
        IconButton.outlined(
          tooltip: "Print Report",
          onPressed: _printReport,
          icon: const FaIcon(FontAwesomeIcons.print, color: AppColors.info),
        ),
        const SizedBox(width: AppSpacing.s16),
        IconButton.outlined(
          tooltip: "Export to Excel",
          onPressed: exportToExcel,
          icon: const FaIcon(FontAwesomeIcons.solidFileExcel, color: AppColors.success),
        ),
        const SizedBox(width: AppSpacing.s16),
        AppButton(
          label: "View",
          icon: Icons.search,
          onPressed: _fetchData,
        ),
      ],
    );
  }

  Widget _buildMobileFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDatePicker(
          label: "From Date*",
          controller: fromDateController,
          selectedDate: fromDate,
          onDateSelected: (picked) {
            setState(() {
              fromDate = picked;
              fromDateController.text = DateFormat('dd-MM-yyyy').format(picked);
            });
          },
        ),
        const SizedBox(height: AppSpacing.s12),
        AppDatePicker(
          label: "To Date*",
          controller: toDateController,
          selectedDate: toDate,
          onDateSelected: (picked) {
            setState(() {
              toDate = picked;
              toDateController.text = DateFormat('dd-MM-yyyy').format(picked);
            });
          },
        ),
        const SizedBox(height: AppSpacing.s12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton.outlined(
              tooltip: "Print Report",
              onPressed: _printReport,
              icon: const FaIcon(FontAwesomeIcons.print, color: AppColors.info),
            ),
            const SizedBox(width: AppSpacing.s16),
            IconButton.outlined(
              tooltip: "Export to Excel",
              onPressed: exportToExcel,
              icon: const FaIcon(FontAwesomeIcons.solidFileExcel, color: AppColors.success),
            ),
            const SizedBox(width: AppSpacing.s16),
            AppButton(
              label: "View",
              icon: Icons.search,
              onPressed: _fetchData,
            ),
          ],
        ),
      ],
    );
  }

  String _formatUIDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(parsedDate);
    } catch (e) {
      return dateString; 
    }
  }
}
