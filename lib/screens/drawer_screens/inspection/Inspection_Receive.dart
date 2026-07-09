import 'dart:convert';
import 'dart:typed_data';
import 'package:bhagwatiadmin/controller/inspection_issue_controller.dart';
import 'package:bhagwatiadmin/utils/custom_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../controller/global_controller.dart';
import '../../../service/shared_preference_service.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Controller for handling inspection receipt-related API calls.
class InspectionReceiveController {
  /// Fetches filtered inspection receipts using the /get-inspection-receipts endpoint.
  Future<Map<String, dynamic>?> fetchInspectionReceipts(
      BuildContext context, {
        String? customerId,
        String? tagNumber,
        String? inspectionIssueNumber,
        String? mobileNumber,
      }) async {
    try {
      // Start with the base URL
      String url = "$api_url/get-inspection-receipts";

      // Build query string by concatenating encoded parameters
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
      print(data);
      if (response.statusCode == 200) {
        return data;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch inspection receipts: ${data["message"]}")),
        );
        return null;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching inspection receipts: $e")),
      );
      return null;
    }
  }
}

/// A StatefulWidget representing the Inspection Receive screen.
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
      if (customers != null) {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching customers: $e")),
      );
    }
  }

  void _calculateSummary() {
    double tempGrossWeight = 0;
    double tempNetWeight = 0;
    int tempTotalPcsSelected = 0;
    int tempTotalItem = 0;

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
      backgroundColor: themecolors().primaryColor,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        final horizontalPadding = screenWidth * 0.04;
        final verticalSpacing = screenHeight * 0.02;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: horizontalPadding,
                right: horizontalPadding,
                top: verticalSpacing,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Options',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: themecolors().accentColor,
                    ),
                  ),
                  SizedBox(height: verticalSpacing),
                  const CustomFields().buildTextField(
                    label: "Inspection Issue Number",
                    controller: tempInspectionIssueNoController,
                    onChanged: null,
                  ),
                  SizedBox(height: verticalSpacing),
                  const CustomFields().buildTextField(
                    label: "Tag No",
                    controller: tempTagNoController,
                    onChanged: null,
                  ),
                  SizedBox(height: verticalSpacing),
                  const CustomFields().buildTextField(
                    label: "Customer Mobile No",
                    controller: tempMobileController,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    onChanged: null,
                  ),
                  SizedBox(height: verticalSpacing),
                  const CustomFields().buildDropdown(
                    "Customer Name",
                    customerNames,
                    tempCustomerSelected,
                        (val) => setModalState(() => tempCustomerSelected = val!),
                  ),
                  SizedBox(height: verticalSpacing * 1.5),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Search',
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
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: CustomButton(
                          text: 'Clear Filters',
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
                  SizedBox(height: verticalSpacing),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> applyFilters() async {
    String? customerId = Customerselected != 'All Customers'
        ? CustomerMap[Customerselected]?.toString()
        : null;
    String? tagNumber = tagNoController.text.trim().isNotEmpty
        ? tagNoController.text.trim()
        : null;
    String? inspectionIssueNumber = inspectionIssueNoController.text.trim().isNotEmpty
        ? inspectionIssueNoController.text.trim()
        : null;
    String? mobileNumber = mobileController.text.trim().isNotEmpty
        ? mobileController.text.trim()
        : null;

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

      if (response == null || response['data'] == null) {
        await Future.delayed(const Duration(milliseconds: 500));
        setState(() {
          _isLoading = false;
          _noDataFound = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No records found matching the filters.")),
        );
        return;
      }

      final List<Map<String, dynamic>> rawData =
      List<Map<String, dynamic>>.from(response['data']);
      final List<Map<String, dynamic>> detailedList = [];

      for (var item in rawData) {
        final List<dynamic> receiptTags = item['pending_receipt_tags'] ?? [];
        for (var tag in receiptTags) {
          detailedList.add({
            'id': tag['id'],
            'created_at': item['created_at'],
            'inspection_issue_id': item['inspection_issue_id'],
            'customer_name': item['customer']['username'] ?? 'N/A',
           // 'customer_name': item['customer_name'] ?? 'N/A', show in table data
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No records found matching the filters.")),
        );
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
      String errorMessage = "Error applying filters: $e";
      if (e.toString().contains("No response") || e.toString().contains("No data")) {
        errorMessage = "Failed to fetch data from server. Please check your connection or try again later.";
      } else if (e.toString().contains("Expected a List")) {
        errorMessage = "Invalid server response format. Please contact support.";
      }
      setState(() {
        _isLoading = false;
        _noDataFound = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } finally {
      _calculateSummary();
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
      'INS_DATE',
      'ISSUE_NO',
      'CUSTOMER NAME',
      'MOBILE',
      'PRO_NAME',
      'SUBPRO_NAME',
      'TAGNO',
      'COUNTER',
      'PCS',
      'GROSSWT',
      'LESSWT',
      'NETWT',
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

  /// Saves the inspection receipt and optionally generates a PDF.
  void _saveInspectionReceipt(bool shouldGeneratePdf) async {
    List<int> inspectionIds = [];
    for (int i = 0; i < inspectionList.length; i++) {
      if (_selectedRows[i]) {
        inspectionIds.add(inspectionList[i]['id'] as int);
      }
    }

    if (inspectionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items selected for saving.")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$api_url/add-receipt-of-inspection"),
        headers: {
          "Accept": "application/json",
          "authorization": "Bearer ${await SharedPreferenceService().getString("token")}",
        },
        body: {
          "inspection_receipts": jsonEncode(inspectionIds),
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final int receiptNumber = data['data']['inspection_receipt_number'];

        if (shouldGeneratePdf) {
          final List<Map<String, dynamic>> selectedDataForPdf = [];
          for (int i = 0; i < inspectionList.length; i++) {
            if (_selectedRows[i]) {
              selectedDataForPdf.add(inspectionList[i]);
            }
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Generating PDF...")),
          );

          try {
            final pdfBytes = await _generatePdf(selectedDataForPdf);
            await Printing.sharePdf(bytes: pdfBytes, filename: 'inspection_receipt.pdf');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("PDF generated and saved/downloaded!")),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Failed to generate/save PDF: $e")),
            );
          }
        }

        showDialog(
          context: context,
          builder: (BuildContext context) {
            final screenWidth = MediaQuery.of(context).size.width;
            final isTablet = screenWidth > 600;

            return AlertDialog(
              backgroundColor: themecolors().primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: Text(
                'Successfully Received!',
                style: GoogleFonts.poppins(
                  color: themecolors().accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 22 : 18,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inspection Receipt Number: $receiptNumber',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isTablet ? 18 : 16,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    clearAllFilters();
                  },
                  child: Text(
                    'OK',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isTablet ? 18 : 16,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save inspection: ${data["message"]}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving inspection: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isWideScreen = screenWidth > 600;
    final isTablet = screenWidth > 600;
    final verticalSpacing = screenHeight * 0.02;

    final List<String> customerNames = [
      'All Customers',
      ...CustomerList.map((e) => e['customer_name'].toString()).toSet()
    ];

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 30),
        )
            : null,
        title: Text(
          'Inspection Receipt',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 24 : 20,
          ),
        ),
        centerTitle: true,
        actions: [
          if (areFiltersActive && !isWideScreen)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: clearAllFilters,
            ),
          if (!isWideScreen)
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              onPressed: _showFilterBottomSheet,
            ),
        ],
        backgroundColor: themecolors().primaryColor,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: EdgeInsets.all(isTablet ? 16.0 : 8.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Card(
                  color: themecolors().primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        if (isWideScreen)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.02, vertical: verticalSpacing),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width: 250,
                                  child: const CustomFields().buildTextField(
                                    label: "Inspection Issue Number",
                                    controller: inspectionIssueNoController,
                                    onChanged: null,
                                  ),
                                ),
                                SizedBox(
                                  width: 250,
                                  child: const CustomFields().buildTextField(
                                    label: "Tag No",
                                    controller: tagNoController,
                                    onChanged: null,
                                  ),
                                ),
                                SizedBox(
                                  width: 250,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: const CustomFields().buildTextField(
                                      label: "Customer Mobile No",
                                      controller: mobileController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 10,
                                      onChanged: null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 250,
                                  child: const CustomFields().buildDropdown(
                                    "Customer Name",
                                    customerNames,
                                    Customerselected,
                                        (val) => setState(() => Customerselected = val!),
                                  ),
                                ),
                                SizedBox(
                                  width: 120,
                                  child: CustomButton(
                                    text: 'Search',
                                    onPressed: applyFilters,
                                  ),
                                ),
                                SizedBox(
                                  width: 200,
                                  child: CustomButton(
                                    text: 'Clear Filters',
                                    onPressed: clearAllFilters,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (isWideScreen) SizedBox(height: verticalSpacing),
                        Expanded(
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : _noDataFound
                              ? const Center(
                            child: Text(
                              "No Data Found",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                              : _hasSearched
                              ? SingleChildScrollView(
                            child: Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.vertical,
                                      child: DataTable(
                                        border: TableBorder.all(color: Colors.black),
                                        columnSpacing: isTablet ? 24 : 16,
                                        headingRowColor: WidgetStateProperty.all(themecolors().backgroundColor),
                                        dataRowColor: WidgetStateProperty.all(Colors.white),
                                        columns: [
                                          DataColumn(
                                            label: Checkbox(
                                              value: inspectionList.isNotEmpty && _selectedRows.every((selected) => selected),
                                              onChanged: (value) {
                                                setState(() {
                                                  _selectedRows = List.generate(inspectionList.length, (index) => value!);
                                                  _calculateSummary();
                                                });
                                              },
                                              checkColor: Colors.white,
                                            ),
                                          ),
                                          const DataColumn(label: Text('INS_DATE', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('ISSUE_NO', style: TextStyle(color: Colors.white)), numeric: true),
                                          const DataColumn(label: Text('CUSTOMER NAME', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('MOBILE', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('PRO_NAME', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('SUBPRO_NAME', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('TAGNO', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('COUNTER', style: TextStyle(color: Colors.white))),
                                          const DataColumn(label: Text('PCS', style: TextStyle(color: Colors.white)), numeric: true),
                                          const DataColumn(label: Text('GROSSWT', style: TextStyle(color: Colors.white)), numeric: true),
                                          const DataColumn(label: Text('LESSWT', style: TextStyle(color: Colors.white)), numeric: true),
                                          const DataColumn(label: Text('NETWT', style: TextStyle(color: Colors.white)), numeric: true),
                                        ],
                                        rows: List.generate(inspectionList.length, (index) {
                                          final item = inspectionList[index];
                                          return DataRow(
                                            selected: _selectedRows[index],
                                            cells: [
                                              DataCell(
                                                Checkbox(
                                                  value: _selectedRows[index],
                                                  onChanged: (value) {
                                                    setState(() {
                                                      _selectedRows[index] = value!;
                                                      _calculateSummary();
                                                    });
                                                  },
                                                  checkColor: Colors.white,
                                                ),
                                              ),
                                              DataCell(Text(DateFormat('dd-MM-yyyy').format(DateTime.parse(item['created_at'] ?? DateTime.now().toIso8601String())))),
                                              DataCell(Text(item['inspection_issue_id']?.toString() ?? 'N/A', textAlign: TextAlign.right)),
                                              DataCell(Text(item['customer_name']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['customer_mobile']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['product_name']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['sub_product_name']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['tag_number']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['stock_counter']?.toString() ?? 'N/A')),
                                              DataCell(Text(item['pieces']?.toString() ?? 'N/A', textAlign: TextAlign.right)),
                                              DataCell(Text(item['gross_weight']?.toStringAsFixed(3) ?? 'N/A', textAlign: TextAlign.right)),
                                              DataCell(Text(item['less_weight']?.toStringAsFixed(3) ?? 'N/A', textAlign: TextAlign.right)),
                                              DataCell(Text(item['net_weight']?.toStringAsFixed(3) ?? 'N/A', textAlign: TextAlign.right)),
                                            ],
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: EdgeInsets.all(isTablet ? 16.0 : 8.0),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(minWidth: isTablet ? 1000 : 1200),
                                    child: Container(
                                      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                                      padding: EdgeInsets.all(isTablet ? 16.0 : 8.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 30,
                                            runSpacing: 12,
                                            children: [
                                              SizedBox(
                                                width: 250,
                                                child: Text(
                                                  "Total Item: $Total_Item",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: isTablet ? 18 : 15,
                                                    color: themecolors().accentColor,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 250,
                                                child: Text(
                                                  "Gross Weight: ${Gross_Weight.toStringAsFixed(3)}",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: isTablet ? 18 : 15,
                                                    color: themecolors().accentColor,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 250,
                                                child: Text(
                                                  "Net Weight: ${Net_Weight.toStringAsFixed(3)}",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: isTablet ? 18 : 15,
                                                    color: themecolors().accentColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          Wrap(
                                            spacing: 20,
                                            runSpacing: 8,
                                            children: [
                                              Text(
                                                "Total Balance",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: isTablet ? 20 : 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "Selected: ${_selectedRows.where((s) => s).length}",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: isTablet ? 20 : 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "Pcs: $Total_Pcs_Selected",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: isTablet ? 20 : 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                "Gross Weight: ${Gross_Weight.toStringAsFixed(3)}",
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: isTablet ? 20 : 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 200 : 16.0,
                                    vertical: isTablet ? 20.0 : 10.0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Checkbox(
                                            value: _shouldSavePdf,
                                            onChanged: (value) {
                                              setState(() {
                                                _shouldSavePdf = value!;
                                              });
                                            },
                                            activeColor: themecolors().accentColor,
                                            checkColor: Colors.white,
                                          ),
                                          Text(
                                            'Save as PDF',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: isTablet ? 16 : 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: isTablet ? 20 : 10),
                                      Expanded(
                                        child: CustomButton(
                                          text: "Save",
                                          onPressed: () => _saveInspectionReceipt(_shouldSavePdf),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                              : Center(
                            child: Text(
                              "Please apply filters and click 'Search' to view data.",
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: isTablet ? 20 : 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}