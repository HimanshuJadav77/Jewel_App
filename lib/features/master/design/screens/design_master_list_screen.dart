// ignore_for_file: avoid_print, non_constant_identifier_names, unused_element, unused_local_variable, use_build_context_synchronously
import 'dart:io';

import 'package:bhagwatiadmin/features/master/design/controllers/design_master_controller.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/custom_button.dart';
import 'package:bhagwatiadmin/core/theme/app_theme.dart';
import 'package:excel/excel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:universal_html/html.dart' as html;

import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_tag_controller.dart';
import 'package:bhagwatiadmin/features/master/design/controllers/design_master_list_controller.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/features/master/design/screens/design_master_screen.dart';

class Designmasterlist extends StatefulWidget {
  const Designmasterlist({super.key});

  @override
  State<Designmasterlist> createState() => _DesignmasterlistState();
}

class _DesignmasterlistState extends State<Designmasterlist> {
  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  String karigarselected = 'All Karigar';

  List<Map<String, dynamic>> productList = [];
  Map<String, int> productMap = {};
  String Productselected = "All Product Name";

  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> subProductMap = {};
  String subProductselected = "All Sub Product Name";

  Map<String, int> polishMap = {};
  List<Map<String, dynamic>> polishList = [];
  String polishSelected = 'All Polish';

  Map<String, int> stoneMap = {};
  List<Map<String, dynamic>> stoneList = [];
  String stoneSelected = 'All Stone';

  List<Map<String, dynamic>> designList = [];
  bool isLoading = false;

  final DesignMasterListController _designMasterListController =
      DesignMasterListController();

  @override
  void initState() {
    super.initState();
    getkarigar();
    getproduct();
    getPolishColors();
    getStoneColors();
  }

  Future<void> getkarigar() async {
    List<Map<String, dynamic>>? result =
        await LotFormController().getkarigar(context);
    if (result != null) {
      setState(() {
        karigarList = result;
        karigarMap = {
          "All Karigar": 0,
          for (var item in karigarList)
            item["customer_name"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching karigar");
    }
  }

  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result =
        await LotFormController().getproduct(context);
    if (result != null) {
      setState(() {
        productList = result;
        productMap = {
          "All Product Name": 0,
          for (var item in productList)
            item["title"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching product");
    }
  }

  Future<void> getSubProductList(int productId) async {
    List<Map<String, dynamic>>? result =
        await LotTagController().getSubProducts(context, productId);
    if (result != null) {
      setState(() {
        subProductList = result;
        subProductMap = {
          "All Sub Product Name": 0,
          for (var item in subProductList)
            item["name"].toString(): item["id"] as int
        };
        subProductselected = 'All Sub Product Name';
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching sub-products");
      setState(() {
        subProductList = [];
        subProductMap = {};
        subProductselected = 'All Sub Product Name';
      });
    }
  }

  Future<void> getPolishColors() async {
    List<Map<String, dynamic>>? result =
        await DesignMasterController().getPolishColors(context);
    if (result != null) {
      setState(() {
        polishList = result;
        polishMap = {
          "All Polish": 0,
          for (var item in polishList)
            item["name"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching polish colors");
    }
  }

  Future<void> getStoneColors() async {
    List<Map<String, dynamic>>? result =
        await DesignMasterController().getStoneColors(context);
    if (result != null) {
      setState(() {
        stoneList = result;
        stoneMap = {
          "All Stone": 0,
          for (var item in stoneList) item["name"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching stone colors");
    }
  }

  void _getFilteredDesigns() async {
    setState(() {
      isLoading = true;
    });

    int? selectedProductId = Productselected == 'All Product Name'
        ? null
        : productMap[Productselected];
    int? selectedSubProductId = subProductselected == 'All Sub Product Name'
        ? null
        : subProductMap[subProductselected];
    int? selectedKarigarId =
        karigarselected == 'All Karigar' ? null : karigarMap[karigarselected];
    int? selectedPolishId =
        polishSelected == 'All Polish' ? null : polishMap[polishSelected];
    int? selectedStoneId =
        stoneSelected == 'All Stone' ? null : stoneMap[stoneSelected];

    List<Map<String, dynamic>>? result =
        await DesignMasterListController().getDesignMasters(
      context: context,
      productId: selectedProductId,
      subProductId: selectedSubProductId,
      karigarId: selectedKarigarId,
      polishColorId: selectedPolishId,
      stoneColorId: selectedStoneId,
    );

    setState(() {
      isLoading = false;
      designList = result ?? [];
    });
  }

  void _clearFilters() {
    setState(() {
      karigarselected = 'All Karigar';
      Productselected = 'All Product Name';
      subProductselected = 'All Sub Product Name';
      polishSelected = 'All Polish';
      stoneSelected = 'All Stone';
      subProductList = [];
      subProductMap = {};
      designList = [];
    });
  }

  void _showDesignDetailsPopup(Map<String, dynamic> design) {}

  void _showDeleteConfirmationDialog(int designId, String designNumber) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: Text(
              "Are you sure you want to delete design number $designNumber?"),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                bool success = await _designMasterListController
                    .deleteDesignMaster(context: context, id: designId);
                Navigator.of(dialogContext).pop();
                print(success);
                if (success) {
                  _getFilteredDesigns();
                }
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      backgroundColor: AppTheme.primary,
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.61,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Filter Options",
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accent),
                  ),
                  const SizedBox(height: 5),
                  const CustomFields().buildDropdown(
                    "Karigar*",
                    karigarMap.keys.toList(),
                    karigarselected,
                    (val) {
                      setState(() {
                        karigarselected = val!;
                      });
                    },
                  ),
                  const SizedBox(height: 5),
                  const CustomFields().buildDropdown(
                    "Product Name*",
                    productMap.keys.toList(),
                    Productselected,
                    (val) {
                      setState(() {
                        Productselected = val!;
                        if (Productselected != "All Product Name" &&
                            productMap.containsKey(Productselected)) {
                          getSubProductList(productMap[Productselected]!);
                        } else {
                          subProductList = [];
                          subProductMap = {};
                          subProductselected = "All Sub Product Name";
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 5),
                  const CustomFields().buildDropdown(
                    "Sub Product Name*",
                    subProductMap.keys.toList(),
                    subProductselected,
                    (val) {
                      setState(() {
                        subProductselected = val!;
                      });
                    },
                  ),
                  const SizedBox(height: 5),
                  const CustomFields().buildDropdown(
                    "Polish Color*",
                    polishMap.keys.toList(),
                    polishSelected,
                    (val) => setState(() => polishSelected = val!),
                  ),
                  const SizedBox(height: 5),
                  const CustomFields().buildDropdown(
                    "Stone Color*",
                    stoneMap.keys.toList(),
                    stoneSelected,
                    (val) => setState(() => stoneSelected = val!),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: "Apply Filter",
                          onPressed: () {
                            Navigator.pop(context);
                            _getFilteredDesigns();
                          },
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: CustomButton(
                          text: "Clear Filter",
                          onPressed: () {
                            Navigator.pop(context);
                            _clearFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Future<void> exportToExcel(List<Map<String, dynamic>> designList) async {
  //   // Create a new Excel workbook
  //   final workbook = xlsio.Workbook();
  //   final sheet = workbook.worksheets[0];
  //   sheet.name = "Designs";
  //
  //   // Header row
  //   sheet.getRangeByName('A1').setText('ID');
  //   sheet.getRangeByName('B1').setText('Design No');
  //   sheet.getRangeByName('C1').setText('Product');
  //   sheet.getRangeByName('D1').setText('Sub Product');
  //   sheet.getRangeByName('E1').setText('Karigar');
  //   sheet.getRangeByName('F1').setText('Price');
  //   sheet.getRangeByName('G1').setText('Default Image');
  //
  //   // Set column widths (so images fit properly)
  //   sheet.getRangeByName('G1').columnWidth = 30;
  //   sheet.getRangeByName('A1:F1').cellStyle.bold = true;
  //
  //   int row = 2;
  //
  //   for (var design in designList) {
  //     // Write text fields
  //     sheet.getRangeByIndex(row, 1).setText(design['id']?.toString() ?? 'N/A');
  //     sheet.getRangeByIndex(row, 2).setText(design['design_number'] ?? 'N/A');
  //     sheet.getRangeByIndex(row, 3).setText(design['product']?['title'] ?? 'N/A');
  //     sheet.getRangeByIndex(row, 4).setText(design['sub_product']?['name'] ?? 'N/A');
  //     sheet.getRangeByIndex(row, 5).setText(design['karigar']?['customer_name'] ?? 'N/A');
  //     sheet.getRangeByIndex(row, 6).setText(design['product']?['price']?.toString() ?? 'N/A');
  //
  //     // Only use default_image
  //     if (design['default_image_url'] != null) {
  //       final String imageUrl =
  //           "${design['default_image_url']}"; // Replace with your image URL";
  //
  //       try {
  //         // Download image
  //
  //         final response = await http.get(Uri.parse(imageUrl),headers: {
  //           "Accept" : "bytes",
  //           // "Authorization" : "Bearer $token"
  //
  //         });
  //         if (response.statusCode == 304) {
  //           final Uint8List imageBytes = response.bodyBytes;
  //
  //           // Insert image into column G of current row
  //           sheet.pictures.addStream(row, 7, imageBytes);
  //         }
  //       } catch (e) {
  //         print("⚠️ Failed to load image: $e");
  //       }
  //     }
  //
  //     row++;
  //   }
  //
  //   // Save the workbook
  //   final List<int> bytes = workbook.saveAsStream();
  //   final file = File('designs_with_images.xlsx');
  //   await file.writeAsBytes(bytes, flush: true);
  //
  //   workbook.dispose();
  //
  //   print("✅ Excel with images saved: ${file.path}");
  // }

  Future<void> exportToExcel() async {
    if (designList.isEmpty) {
      const CustomFields().showSnackbar(context, "No Data Found");
      return;
    }

    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel['Design Master List'];

    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Design Number'),
      TextCellValue('Product Name'),
      TextCellValue('Sub Product Name'),
      TextCellValue('Karigar Name'),
      TextCellValue('Price'),
      TextCellValue('Image Url'),
    ]);

    for (var design in designList) {
      sheet.appendRow([
        TextCellValue(design['id']?.toString() ?? 'N/A'),
        TextCellValue(design['design_number'] ?? 'N/A'),
        TextCellValue(design['product']?['title'] ?? 'N/A'),
        TextCellValue(design['sub_product']?['name'] ?? 'N/A'),
        TextCellValue(design['karigar']?['customer_name'] ?? 'N/A'),
        TextCellValue(design['product']?['price']?.toString() ?? 'N/A'),
        TextCellValue(design['default_image_url']?.toString() ?? 'N/A'),
      ]);
    }

    final Uint8List fileBytes = Uint8List.fromList(excel.encode()!);

    if (kIsWeb) {
      final blob = html.Blob([fileBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download",
            "Design_Master_List_${DateTime.now().millisecondsSinceEpoch}.xlsx")
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      try {
        Directory downloadPath = Directory("/storage/emulated/0/Download");
        final file = await File(
                "${downloadPath.path}/Design_Master_List_${DateTime.now().millisecondsSinceEpoch}.xlsx")
            .writeAsBytes(fileBytes);
        const CustomFields()
            .showSnackbar(context, "Excel Saved successfully In Downloads");
      } catch (e) {
        print(e);
        const CustomFields().showSnackbar(context, "Error saving Excel file");
      }
    }
  }

  Future<void> _printReport() async {
    if (designList.isEmpty) {
      const CustomFields().showSnackbar(context, "No Data Found");
      return;
    }
    await Printing.layoutPdf(onLayout: _generatePdf);
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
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
                  'Design Master List',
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
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _pdfHeaderCell('ID', font),
                      _pdfHeaderCell('Design Number', font),
                      _pdfHeaderCell('Product Name', font),
                      _pdfHeaderCell('Sub Product Name', font),
                      _pdfHeaderCell('Karigar Name', font),
                      _pdfHeaderCell('Price', font),
                    ],
                  ),
                  ...designList.map((design) => pw.TableRow(
                        children: [
                          _pdfDataCell(design['id']?.toString() ?? 'N/A', font,
                              align: pw.TextAlign.right),
                          _pdfDataCell(design['design_number'] ?? 'N/A', font),
                          _pdfDataCell(
                              design['product']?['title'] ?? 'N/A', font),
                          _pdfDataCell(
                              design['sub_product']?['name'] ?? 'N/A', font),
                          _pdfDataCell(
                              design['karigar']?['customer_name'] ?? 'N/A',
                              font),
                          _pdfDataCell(
                              design['product']?['price']?.toString() ?? 'N/A',
                              font,
                              align: pw.TextAlign.right),
                        ],
                      )),
                ],
              ),
            ];
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      const CustomFields().showSnackbar(context, "Error generating PDF");
      return Uint8List(0);
    }
  }

  pw.Widget _pdfHeaderCell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _pdfDataCell(String text, pw.Font font,
      {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font),
        textAlign: align,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back,
                    color: Colors.white, size: 30),
              )
            : null,
        title: Text(
          "Design Master List",
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primary,
        actions: [
          if (!kIsWeb)
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  onPressed: _showFilterBottomSheet,
                ),
                Expanded(
                  flex: -5,
                  child: IconButton.outlined(
                    tooltip: "Print Report",
                    onPressed: _printReport,
                    icon: const FaIcon(FontAwesomeIcons.print,
                        size: 30, color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: -5,
                  child: IconButton.outlined(
                    tooltip: "Export to Excel",
                    onPressed: () {
                      exportToExcel();
                    },
                    icon: const FaIcon(
                      FontAwesomeIcons.solidFileExcel,
                      color: Colors.green,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
          if (kIsWeb)
            Row(
              children: [
                Expanded(
                  flex: -5,
                  child: IconButton.outlined(
                    tooltip: "Print Report",
                    onPressed: _printReport,
                    icon: const FaIcon(FontAwesomeIcons.print,
                        size: 30, color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: -5,
                  child: IconButton.outlined(
                    tooltip: "Export to Excel",
                    onPressed: () {
                      exportToExcel();
                    },
                    icon: const FaIcon(
                      FontAwesomeIcons.solidFileExcel,
                      color: Colors.green,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (kIsWeb)
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const CustomFields().buildDropdown(
                        "Karigar*",
                        karigarMap.keys.toList(),
                        karigarselected,
                        (val) {
                          setState(() {
                            karigarselected = val!;
                          });
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const CustomFields().buildDropdown(
                        "Product Name*",
                        productMap.keys.toList(),
                        Productselected,
                        (val) {
                          setState(() {
                            Productselected = val!;
                            if (Productselected != "All Product Name" &&
                                productMap.containsKey(Productselected)) {
                              getSubProductList(productMap[Productselected]!);
                            } else {
                              subProductList = [];
                              subProductMap = {};
                              subProductselected = "All Sub Product Name";
                            }
                          });
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const CustomFields().buildDropdown(
                        "Sub Product Name*",
                        subProductMap.keys.toList(),
                        subProductselected,
                        (val) {
                          setState(() {
                            subProductselected = val!;
                          });
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: const CustomFields().buildDropdown(
                        "Polish Color*",
                        polishMap.keys.toList(),
                        polishSelected,
                        (val) => setState(() => polishSelected = val!),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: const CustomFields().buildDropdown(
                        "Stone Color*",
                        stoneMap.keys.toList(),
                        stoneSelected,
                        (val) => setState(() => stoneSelected = val!),
                      ),
                    ),
                  ),
                ],
              ),
            if (kIsWeb)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                      child: CustomButton(
                          text: "Apply Filter",
                          onPressed: _getFilteredDesigns)),
                  const SizedBox(width: 20),
                  Expanded(
                      child: CustomButton(
                          text: "Clear Filter", onPressed: _clearFilters)),
                ],
              ),
            const SizedBox(height: 20),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : designList.isEmpty
                    ? const Center(
                        child: Text(
                          "No designs found. Apply filters to search.",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: constraints.maxWidth,
                                ),
                                child: Table(
                                  border: TableBorder.all(
                                      color: Colors.grey.shade400),
                                  defaultVerticalAlignment:
                                      TableCellVerticalAlignment.middle,
                                  columnWidths: const {
                                    0: FixedColumnWidth(60), // Image
                                    1: FixedColumnWidth(60), // ID
                                    2: FixedColumnWidth(120), // Design Number
                                    3: FixedColumnWidth(120), // Product Name
                                    4: FixedColumnWidth(
                                        120), // Sub Product Name
                                    5: FixedColumnWidth(120), // Karigar Name
                                    6: FixedColumnWidth(80), // Price
                                    7: FixedColumnWidth(100), // Actions
                                  },
                                  children: [
                                    TableRow(
                                      decoration: BoxDecoration(
                                          color: AppTheme.background),
                                      children: [
                                        _buildHeaderCell("Image"),
                                        _buildHeaderCell("ID",
                                            align: TextAlign.right),
                                        _buildHeaderCell("Design Number",
                                            align: TextAlign.right),
                                        _buildHeaderCell("Product Name"),
                                        _buildHeaderCell("Sub Product Name"),
                                        _buildHeaderCell("Karigar Name"),
                                        _buildHeaderCell("Price",
                                            align: TextAlign.right),
                                        _buildHeaderCell("Actions"),
                                      ],
                                    ),
                                    ...designList
                                        .map((design) {
                                          final String imageUrl =
                                              "${design['default_image_url']}";
                                          return TableRow(
                                            decoration: BoxDecoration(
                                                color: Colors.white),
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(4.0),
                                                child: imageUrl.isNotEmpty
                                                    ? Image.network(
                                                        imageUrl,
                                                        width: 30,
                                                        height: 30,
                                                        errorBuilder: (context,
                                                            error, stackTrace) {
                                                          return const Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 25);
                                                        },
                                                      )
                                                    : const Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        size: 25),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  design['id']?.toString() ??
                                                      'N/A',
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  design['design_number'] ??
                                                      'N/A',
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(design['product']
                                                        ?['title'] ??
                                                    'N/A'),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                    design['sub_product']
                                                            ?['name'] ??
                                                        'N/A'),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(design['karigar']
                                                        ?['customer_name'] ??
                                                    'N/A'),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  design['product']?['price']
                                                          ?.toString() ??
                                                      'N/A',
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  IconButton(
                                                    icon: Icon(Icons.edit,
                                                        color: Colors
                                                            .yellow.shade700),
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              DesignMasterPage(
                                                                  designData:
                                                                      design),
                                                        ),
                                                      ).then((value) {
                                                        _getFilteredDesigns();
                                                      });
                                                    },
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red),
                                                    onPressed: () {
                                                      _showDeleteConfirmationDialog(
                                                          design['id'] as int,
                                                          design['design_number'] ??
                                                              'N/A');
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        })
                                        .toList()
                                        .reversed,
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {TextAlign align = TextAlign.center}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style:
            const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        textAlign: align,
      ),
    );
  }
}


