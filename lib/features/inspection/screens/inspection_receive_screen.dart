import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:bhagwatiadmin/features/inspection/controllers/inspection_issue_controller.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';

class InspectionReceiveController {
  Future<Map<String, dynamic>?> fetchInspectionReceipts(
    BuildContext context, {
    String? customerId,
    String? tagNumber,
    String? inspectionIssueNumber,
    String? mobileNumber,
  }) async {
    try {
      String url = "${AppConfig.apiBaseUrl}/get-inspection-receipts";

      final Map<String, dynamic> queryParams = {};
      if (customerId != null && customerId.isNotEmpty) {
        queryParams['customer_id'] = customerId;
      }
      if (tagNumber != null && tagNumber.isNotEmpty) {
        queryParams['tag_number'] = tagNumber;
      }
      if (inspectionIssueNumber != null && inspectionIssueNumber.isNotEmpty) {
        queryParams['inspection_issue_number'] = inspectionIssueNumber;
      }
      if (mobileNumber != null && mobileNumber.isNotEmpty) {
        queryParams['customer_mobile'] = mobileNumber;
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer ${await SharedPreferenceService().getString("token")}",
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data;
      } else {
        AppSnackbar.showError(context, "Failed to fetch inspection receipts: ${data["message"]}");
        return null;
      }
    } catch (e) {
      AppSnackbar.showError(context, "Error fetching inspection receipts: $e");
      return null;
    }
  }
}

class InspectionReceive extends StatefulWidget {
  const InspectionReceive({super.key});

  @override
  State<InspectionReceive> createState() => _InspectionReceiveState();
}

class _InspectionReceiveState extends State<InspectionReceive> {
  int Total_Item = 0;
  double Gross_Weight = 0;
  double Net_Weight = 0;
  int Total_Pcs_Selected = 0;
  List<bool> _selectedRows = [];
  bool _shouldSavePdf = false;
  final tagNoController = TextEditingController();
  final inspectionIssueNoController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  Map<String, int> CustomerMap = {};
  List<Map<String, dynamic>> CustomerList = [];
  String Customerselected = 'All Customers';
  List<Map<String, dynamic>> inspectionList = [];
  bool _hasSearched = false;
  bool _isLoading = false;
  bool _noDataFound = false;
  final InspectionReceiveController _inspectionReceiveController = InspectionReceiveController();
  final inspectionIssueController _inspectionController = inspectionIssueController();

  @override
  void initState() {
    super.initState();
    getcustomer();
    _calculateSummary();
  }

  Future<void> getcustomer() async {
    try {
      final customers = await _inspectionController.getCustome(context);
      if (customers != null && mounted) {
        setState(() {
          CustomerList = customers;
          CustomerMap = {
            for (var item in CustomerList)
              item["customer_name"].toString(): item["id"] as int
          };
          CustomerMap['All Customers'] = 0;
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching customers: $e");
    }
  }

  void _calculateSummary() {
    double tempGrossWeight = 0;
    double tempNetWeight = 0;
    int tempTotalPcsSelected = 0;

    for (int i = 0; i < inspectionList.length; i++) {
      if (_selectedRows.length > i && _selectedRows[i]) {
        tempGrossWeight += (inspectionList[i]['gross_weight'] as num?)?.toDouble() ?? 0.0;
        tempNetWeight += (inspectionList[i]['net_weight'] as num?)?.toDouble() ?? 0.0;
        tempTotalPcsSelected += (inspectionList[i]['pieces'] as num?)?.toInt() ?? 0;
      }
    }

    setState(() {
      Gross_Weight = tempGrossWeight;
      Net_Weight = tempNetWeight;
      Total_Pcs_Selected = tempTotalPcsSelected;
      Total_Item = inspectionList.length;
    });
  }

  void _showFilterBottomSheet() {
    final List<String> customerNames = [
      'All Customers',
      ...CustomerList.map((e) => e['customer_name'].toString()).toSet()
    ];

    String tempCustomerSelected = Customerselected;
    TextEditingController tempInspectionIssueNoController = TextEditingController(text: inspectionIssueNoController.text);
    TextEditingController tempTagNoController = TextEditingController(text: tagNoController.text);
    TextEditingController tempMobileController = TextEditingController(text: mobileController.text);

    showModalBottomSheet(
      backgroundColor: AppColors.surface,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: AppSpacing.s16,
                right: AppSpacing.s16,
                top: AppSpacing.s16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Options',
                    style: AppTypography.h3,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    label: "Inspection Issue Number",
                    controller: tempInspectionIssueNoController,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppTextField(
                    label: "Tag No",
                    controller: tempTagNoController,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppTextField(
                    label: "Customer Mobile No",
                    controller: tempMobileController,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppDropdown(
                    label: "Customer Name",
                    items: customerNames,
                    value: tempCustomerSelected,
                    onChanged: (val) => setModalState(() => tempCustomerSelected = val!),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Search',
                          onPressed: () {
                            setState(() {
                              tagNoController.text = tempTagNoController.text;
                              inspectionIssueNoController.text = tempInspectionIssueNoController.text;
                              mobileController.text = tempMobileController.text;
                              Customerselected = tempCustomerSelected;
                            });
                            Navigator.pop(context);
                            applyFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: AppButton.outlined(
                          label: 'Clear Filters',
                          onPressed: () {
                            setModalState(() {
                              tempTagNoController.clear();
                              tempInspectionIssueNoController.clear();
                              tempMobileController.clear();
                              tempCustomerSelected = 'All Customers';
                            });
                            clearAllFilters();
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> applyFilters() async {
    String? customerId = Customerselected != 'All Customers' ? CustomerMap[Customerselected]?.toString() : null;
    String? tagNumber = tagNoController.text.trim().isNotEmpty ? tagNoController.text.trim() : null;
    String? inspectionIssueNumber = inspectionIssueNoController.text.trim().isNotEmpty ? inspectionIssueNoController.text.trim() : null;
    String? mobileNumber = mobileController.text.trim().isNotEmpty ? mobileController.text.trim() : null;

    setState(() {
      _hasSearched = true;
      _isLoading = true;
      _noDataFound = false;
      inspectionList = [];
      _selectedRows = [];
    });

    try {
      final response = await _inspectionReceiveController.fetchInspectionReceipts(
        context,
        customerId: customerId,
        tagNumber: tagNumber,
        inspectionIssueNumber: inspectionIssueNumber,
        mobileNumber: mobileNumber,
      );

      if (!mounted) return;

      if (response == null || response['data'] == null) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          setState(() {
            _isLoading = false;
            _noDataFound = true;
          });
          AppSnackbar.showInfo(context, "No records found matching the filters.");
        }
        return;
      }

      final List<Map<String, dynamic>> rawData = List<Map<String, dynamic>>.from(response['data']);
      final List<Map<String, dynamic>> detailedList = [];

      for (var item in rawData) {
        final List<dynamic> receiptTags = item['pending_receipt_tags'] ?? [];
        for (var tag in receiptTags) {
          detailedList.add({
            'id': tag['id'],
            'created_at': item['created_at'],
            'inspection_issue_id': item['inspection_issue_id'],
            'customer_name': item['customer']['username'] ?? 'N/A',
            'customer_mobile': item['customer']['mobile'] ?? 'N/A',
            'product_name': tag['product']['title'] ?? 'N/A',
            'sub_product_name': tag['subproduct']['name'] ?? 'N/A',
            'stock_counter': tag['stock_counter']['title'] ?? 'N/A',
            'tag_number': tag['tag_number'] ?? 'N/A',
            'pieces': tag['pieces'] ?? 0,
            'gross_weight': tag['gross_weight']?.toDouble() ?? 0.0,
            'less_weight': tag['less_weight']?.toDouble() ?? 0.0,
            'net_weight': tag['net_weight']?.toDouble() ?? 0.0,
          });
        }
      }

      if (detailedList.isEmpty) {
        setState(() {
          _isLoading = false;
          _noDataFound = true;
        });
        AppSnackbar.showInfo(context, "No records found matching the filters.");
      } else {
        setState(() {
          inspectionList = detailedList;
          _selectedRows = List.generate(detailedList.length, (index) => true);
          _hasSearched = true;
          _isLoading = false;
          _noDataFound = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      String errorMessage = "Error applying filters: $e";
      setState(() {
        _isLoading = false;
        _noDataFound = true;
      });
      AppSnackbar.showError(context, errorMessage);
    } finally {
      if (mounted) _calculateSummary();
    }
  }

  void clearAllFilters() {
    setState(() {
      tagNoController.clear();
      inspectionIssueNoController.clear();
      mobileController.clear();
      Customerselected = 'All Customers';
      inspectionList = [];
      _selectedRows = [];
      _hasSearched = false;
      _isLoading = false;
      _noDataFound = false;
    });
    _calculateSummary();
  }

  bool get areFiltersActive {
    return tagNoController.text.isNotEmpty ||
        inspectionIssueNoController.text.isNotEmpty ||
        mobileController.text.isNotEmpty ||
        Customerselected != 'All Customers';
  }

  Future<Uint8List> _generatePdf(List<Map<String, dynamic>> data) async {
    final pdf = pw.Document();
    final headers = [
      'INS_DATE', 'ISSUE_NO', 'CUSTOMER NAME', 'MOBILE', 'PRO_NAME', 'SUBPRO_NAME',
      'TAGNO', 'COUNTER', 'PCS', 'GROSSWT', 'LESSWT', 'NETWT'
    ];
    final List<List<String>> tableData = [];

    for (var item in data) {
      tableData.add([
        DateFormat('dd-MM-yyyy').format(DateTime.parse(item['created_at'] ?? DateTime.now().toIso8601String())),
        item['inspection_issue_id']?.toString() ?? 'N/A',
        item['customer_name']?.toString() ?? 'N/A',
        item['customer_mobile']?.toString() ?? 'N/A',
        item['product_name']?.toString() ?? 'N/A',
        item['sub_product_name']?.toString() ?? 'N/A',
        item['tag_number']?.toString() ?? 'N/A',
        item['stock_counter']?.toString() ?? 'N/A',
        item['pieces']?.toString() ?? 'N/A',
        item['gross_weight']?.toStringAsFixed(3) ?? 'N/A',
        item['less_weight']?.toStringAsFixed(3) ?? 'N/A',
        item['net_weight']?.toStringAsFixed(3) ?? 'N/A',
      ]);
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Inspection Receipt', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: headers,
                data: tableData,
                border: pw.TableBorder.all(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.all(5),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Summary:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Text('Total Items: ${data.length}'),
              pw.Text('Total Gross Weight: ${Gross_Weight.toStringAsFixed(3)}'),
              pw.Text('Total Net Weight: ${Net_Weight.toStringAsFixed(3)}'),
              pw.Text('Total Pieces Selected: $Total_Pcs_Selected'),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }

  void _saveInspectionReceipt(bool shouldGeneratePdf) async {
    List<int> inspectionIds = [];
    for (int i = 0; i < inspectionList.length; i++) {
      if (_selectedRows[i]) {
        inspectionIds.add(inspectionList[i]['id'] as int);
      }
    }

    if (inspectionIds.isEmpty) {
      AppSnackbar.showWarning(context, "No items selected for saving.");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("${AppConfig.apiBaseUrl}/add-receipt-of-inspection"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer ${await SharedPreferenceService().getString("token")}",
        },
        body: {
          "inspection_receipts": jsonEncode(inspectionIds),
        },
      );

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final int receiptNumber = data['data']['inspection_receipt_number'];

        if (shouldGeneratePdf) {
          final List<Map<String, dynamic>> selectedDataForPdf = [];
          for (int i = 0; i < inspectionList.length; i++) {
            if (_selectedRows[i]) {
              selectedDataForPdf.add(inspectionList[i]);
            }
          }
          AppSnackbar.showInfo(context, "Generating PDF...");
          try {
            final pdfBytes = await _generatePdf(selectedDataForPdf);
            await Printing.sharePdf(bytes: pdfBytes, filename: 'inspection_receipt.pdf');
            if (mounted) AppSnackbar.showSuccess(context, "PDF generated successfully!");
          } catch (e) {
            if (mounted) AppSnackbar.showError(context, "Failed to generate/save PDF: $e");
          }
        }

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
              title: Text('Successfully Received!', style: AppTypography.h3),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Inspection Receipt Number: $receiptNumber', style: AppTypography.body),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    clearAllFilters();
                  },
                  child: Text('OK', style: AppTypography.body.copyWith(color: AppColors.primary)),
                ),
              ],
            );
          },
        );
      } else {
        AppSnackbar.showError(context, "Failed to save inspection: ${data["message"]}");
      }
    } catch (e) {
      AppSnackbar.showError(context, "Error saving inspection: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    final List<String> customerNames = [
      'All Customers',
      ...CustomerList.map((e) => e['customer_name'].toString()).toSet()
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back, color: AppColors.textLight, size: 24),
              )
            : null,
        title: Text(
          'Inspection Receipt',
          style: AppTypography.h3.copyWith(color: AppColors.textLight),
        ),
        centerTitle: true,
        actions: [
          if (areFiltersActive && !isWide)
            IconButton(
              icon: const Icon(Icons.clear, color: AppColors.textLight),
              onPressed: clearAllFilters,
            ),
          if (!isWide)
            IconButton(
              icon: const Icon(Icons.filter_list, color: AppColors.textLight),
              onPressed: _showFilterBottomSheet,
            ),
        ],
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: AppSpacing.p16,
        child: Column(
          children: [
            if (isWide) ...[
              AppCard(
                padding: AppSpacing.p16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: "Inspection Issue Number",
                        controller: inspectionIssueNoController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: "Tag No",
                        controller: tagNoController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: "Customer Mobile No",
                        controller: mobileController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      flex: 2,
                      child: AppDropdown(
                        label: "Customer Name",
                        items: customerNames,
                        value: Customerselected,
                        onChanged: (val) => setState(() => Customerselected = val!),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    AppButton(
                      label: 'Search',
                      icon: Icons.search,
                      onPressed: applyFilters,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    AppButton.outlined(
                      label: 'Clear',
                      onPressed: clearAllFilters,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
            Expanded(
              child: AppCard(
                padding: AppSpacing.p0,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _noDataFound
                        ? Center(child: Text("No Data Found", style: AppTypography.subtitle))
                        : _hasSearched
                            ? Column(
                                children: [
                                  Expanded(
                                    child: AppDataTable(
                                      columns: const [
                                        "", // Checkbox
                                        "INS_DATE",
                                        "ISSUE_NO",
                                        "CUSTOMER NAME",
                                        "MOBILE",
                                        "PRO_NAME",
                                        "SUBPRO_NAME",
                                        "TAGNO",
                                        "COUNTER",
                                        "PCS",
                                        "GROSSWT",
                                        "LESSWT",
                                        "NETWT",
                                      ],
                                      rows: List.generate(inspectionList.length, (index) {
                                        final item = inspectionList[index];
                                        return DataRow(
                                          selected: _selectedRows[index],
                                          onSelectChanged: (val) {
                                            setState(() {
                                              _selectedRows[index] = val ?? false;
                                              _calculateSummary();
                                            });
                                          },
                                          cells: [
                                            DataCell(
                                              Checkbox(
                                                value: _selectedRows[index],
                                                onChanged: (value) {
                                                  setState(() {
                                                    _selectedRows[index] = value ?? false;
                                                    _calculateSummary();
                                                  });
                                                },
                                              ),
                                            ),
                                            DataCell(Text(DateFormat('dd-MM-yyyy').format(DateTime.parse(item['created_at'] ?? DateTime.now().toIso8601String())))),
                                            DataCell(Text(item['inspection_issue_id']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['customer_name']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['customer_mobile']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['product_name']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['sub_product_name']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['tag_number']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['stock_counter']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['pieces']?.toString() ?? 'N/A')),
                                            DataCell(Text(item['gross_weight']?.toStringAsFixed(3) ?? 'N/A')),
                                            DataCell(Text(item['less_weight']?.toStringAsFixed(3) ?? 'N/A')),
                                            DataCell(Text(item['net_weight']?.toStringAsFixed(3) ?? 'N/A')),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                                  Container(
                                    padding: AppSpacing.p16,
                                    decoration: BoxDecoration(
                                      border: Border(top: BorderSide(color: AppColors.border)),
                                      color: AppColors.surface,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: AppSpacing.s24,
                                          runSpacing: AppSpacing.s12,
                                          children: [
                                            Text("Total Item: $Total_Item", style: AppTypography.subtitle),
                                            Text("Gross Weight: ${Gross_Weight.toStringAsFixed(3)}", style: AppTypography.subtitle),
                                            Text("Net Weight: ${Net_Weight.toStringAsFixed(3)}", style: AppTypography.subtitle),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.s12),
                                        Wrap(
                                          spacing: AppSpacing.s24,
                                          runSpacing: AppSpacing.s12,
                                          children: [
                                            Text("Total Balance:", style: AppTypography.subtitle.copyWith(color: AppColors.success)),
                                            Text("Selected: ${_selectedRows.where((s) => s).length}", style: AppTypography.subtitle.copyWith(color: AppColors.success)),
                                            Text("Pcs: $Total_Pcs_Selected", style: AppTypography.subtitle.copyWith(color: AppColors.success)),
                                            Text("Gross Weight: ${Gross_Weight.toStringAsFixed(3)}", style: AppTypography.subtitle.copyWith(color: AppColors.success)),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.s16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Checkbox(
                                                  value: _shouldSavePdf,
                                                  onChanged: (value) {
                                                    setState(() {
                                                      _shouldSavePdf = value ?? false;
                                                    });
                                                  },
                                                ),
                                                Text('Save as PDF', style: AppTypography.body),
                                              ],
                                            ),
                                            const SizedBox(width: AppSpacing.s16),
                                            AppButton(
                                              label: "Save",
                                              icon: Icons.save,
                                              onPressed: () => _saveInspectionReceipt(_shouldSavePdf),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                child: Text(
                                  "Please apply filters and click 'Search' to view data.",
                                  style: AppTypography.subtitle,
                                  textAlign: TextAlign.center,
                                ),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
