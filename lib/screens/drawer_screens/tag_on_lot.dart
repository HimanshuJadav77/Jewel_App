import 'dart:convert';
import 'package:bhagwatiadmin/controller/lot_tag_controller.dart';
import 'package:bhagwatiadmin/controller/lot_list_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:universal_html/html.dart' as html;

import '../../controller/lot_form_controller.dart';
import '../../utils/custom_button.dart';
import '../../utils/custom_fields.dart';
import '../../utils/theme.dart';
import '../../service/shared_preference_service.dart';

/// A [StatefulWidget] that displays the detailed view of a lot,
/// including a form for entering and modifying tag information.
class Lot_Tag_Form extends StatefulWidget {
  /// The data for the specific lot to be displayed.
  final Map<String, dynamic> lotData;

  /// Callback to navigate back to LotListDetail.
  final VoidCallback onNavigateBack;

  /// Creates a [Lot_Tag_Form] widget.
  ///
  /// Requires `lotData` which is a map containing details of a single lot.
  const Lot_Tag_Form(
      {super.key, required this.lotData, required this.onNavigateBack});

  @override
  State<Lot_Tag_Form> createState() => _Lot_Tag_FormState();
}

/// The state class for [Lot_Tag_Form].
///
/// Manages the form's state, including controller initialization,
/// calculations, image picking, and displaying lot information.
class _Lot_Tag_FormState extends State<Lot_Tag_Form> {
  // Form and controllers
  final _formKey = GlobalKey<FormState>();
  final focusNode = FocusNode();
  late TextEditingController selectedPronameController;
  late TextEditingController selectedStockCounterController;
  late TextEditingController lotProductTypesController;
  final TextEditingController karigarController = TextEditingController();
  final TextEditingController orderRepairController = TextEditingController();
  final TextEditingController qcByController = TextEditingController();
  final TextEditingController grossWeightController = TextEditingController();
  final TextEditingController lessWeightController = TextEditingController();
  final TextEditingController netWeightController =
  TextEditingController(text: '0.0');
  final TextEditingController huidController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController narrationController = TextEditingController();
  final TextEditingController piecesController = TextEditingController(text: '1');
  final FocusNode _focusNode = FocusNode();

  // State variables
  late String selectedProname;
  late String selectedStockCounter;
  String selectedProductType = '01';
  String selectedSize = '16';
  late String karigarselected;
  bool _isCtrlPressed = false;
  XFile? selectedImage;
  List<Map<String, dynamic>> productList = [];
  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> productMap = {};
  Map<String, int> subProductMap = {};
  String Productselected = 'Select Product Name';
  late int productId;
  String subProductselected = 'Select Sub Product Name';
  Map<String, int> designNoMap = {};
  String designNoSelected = 'Select Design Number';
  String? lastTagNo; // Track last tag number
  List<Map<String, dynamic>> recentTags = []; // Store tags for bottom sheet
  bool _isHovering = false; // Track hover state for Last Tag No.

  // Shared Preferences
  final SharedPreferenceService _prefs = SharedPreferenceService();

  // Lot Details
  final List<String> totalKeys = [
    'pieces',
    'gross_weight',
    'net_weight',
  ];

  final List<String> pendingKeys = [
    'tagdonepcs',
    'tagdonegross',
    'tagnetwt',
  ];

  final List<String> balanceKeys = [
    'balpcs',
    'balgross',
    'balnetwt',
  ];

  final Map<String, String> keyLabels = {
    'pieces': 'Total Pieces',
    'gross_weight': 'Total Gross Weight',
    'net_weight': 'Total Net Weight',
    'total_tags': 'Pending Pieces',
    'total_gross_weight': 'Pending Gross Weight',
    'total_net_weight': 'Pending Net Weight',
    'tagdonepcs': 'Tag Done Pieces',
    'tagdonegross': 'Tag Done Gross Weight',
    'tagnetwt': 'Tag Done Net Weight',
    'balpcs': 'Balance Pieces',
    'balgross': 'Balance Gross Weight',
    'balnetwt': 'Balance Net Weight',
  };

  // Calculated values for Tag Done and Balance
  late int tagDonePcs;
  late double tagDoneGross;
  late double tagDoneNetwt;
  late int balPcs;
  late double balGross;
  late double balNetwt;

  // Store updated lotData
  late Map<String, dynamic> lotData;

  @override
  void initState() {
    super.initState();
    lotData = Map<String, dynamic>.from(widget.lotData);
    selectedPronameController = TextEditingController();
    selectedStockCounterController = TextEditingController();
    lotProductTypesController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(focusNode);
    });

    // Initialize SharedPreferences and load tags
    _prefs.init().then((_) {
      _loadTagsFromPrefs();
    });

    getmethods();
    gettagdetails();

    getproduct().then((_) {
      if (productId != 0) {
        getSubProductList(productId).then((_) {
          if (productMap.containsKey(Productselected) &&
              subProductMap.containsKey(subProductselected) &&
              subProductselected != 'Select Sub Product Name') {
            _fetchDesignNumbers();
          }
        });
      }
    });

    qcByController.text = lotData["qc_by"]?["username"]?.toString() ?? 'N/A';
    huidController.text = lotData["huid"]?.toString() ?? '';
    grossWeightController.addListener(_calculateNetWeight);
    lessWeightController.addListener(_calculateNetWeight);
    rateController.addListener(_calculateNetWeight);
    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
        }
      });
    }
    _calculateTagDoneAndBalance();
  }

  // Load tags from SharedPreferences
  Future<void> _loadTagsFromPrefs() async {
    String? tagsJson = await _prefs.getString('recent_tags_${lotData["id"]}');
    if (tagsJson != null) {
      try {
        List<dynamic> tagsList = jsonDecode(tagsJson);
        setState(() {
          recentTags = tagsList.cast<Map<String, dynamic>>();
          lastTagNo = recentTags.isNotEmpty
              ? recentTags.last['tag_number']?.toString()
              : null;
        });
      } catch (e) {
        print("Error decoding tags from SharedPreferences: $e");
      }
    }
  }

  // Save tags to SharedPreferences
  Future<void> _saveTagsToPrefs() async {
    try {
      String tagsJson = jsonEncode(recentTags);
      await _prefs.saveString('recent_tags_${lotData["id"]}', tagsJson);
    } catch (e) {
      print("Error saving tags to SharedPreferences: $e");
    }
  }

  void _calculateTagDoneAndBalance() {
    setState(() {
      tagDonePcs = lotData["total_tags"] ?? 0;
      tagDoneGross = (lotData["total_gross_weight"] as num?)?.toDouble() ?? 0.0;
      tagDoneNetwt = (lotData["total_net_weight"] as num?)?.toDouble() ?? 0.0;

      balPcs = (lotData["pieces"] ?? 0) - tagDonePcs;
      balGross =
          ((lotData["gross_weight"] as num?)?.toDouble() ?? 0.0) - tagDoneGross;
      balNetwt = ((lotData["gross_weight"] as num?)?.toDouble() ?? 0.0) -
          ((lotData["less_weight"] as num?)?.toDouble() ?? 0.0) -
          tagDoneNetwt;

      if (balNetwt < 0) balNetwt = 0.0;
      if (balGross < 0) balGross = 0.0;
      if (balPcs < 0) balPcs = 0;
    });
  }

  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getproduct(context);
    if (result != null) {
      setState(() {
        productList = result;
        productMap = {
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
          for (var item in subProductList)
            item["name"].toString(): item["id"] as int,
        };
        if (!subProductMap.keys.contains(subProductselected)) {
          subProductselected = 'Select Sub Product Name';
        }
        if (subProductselected == 'Select Sub Product Name' &&
            subProductMap.isNotEmpty) {
          subProductselected = subProductMap.keys.first;
        }
      });
      if (subProductselected != 'Select Sub Product Name' &&
          subProductMap.isNotEmpty) {
        _fetchDesignNumbers();
      }
    } else {
      const CustomFields().showSnackbar(context, "Error fetching sub-products");
      setState(() {
        subProductList = [];
        subProductMap = {};
        subProductselected = 'Select Sub Product Name';
        designNoMap = {};
        designNoSelected = 'Select Design Number';
      });
    }
  }

  Future<void> _fetchDesignNumbers() async {
    final int? selectedProductId = productMap[Productselected];
    final int? selectedSubProductId = subProductMap[subProductselected];

    if (selectedProductId != null &&
        selectedSubProductId != null &&
        Productselected != 'Select Product Name' &&
        subProductselected != 'Select Sub Product Name') {
      List<Map<String, dynamic>>? result = await LotTagController()
          .getDesignMaster(context, selectedProductId, selectedSubProductId);

      if (result != null && result.isNotEmpty) {
        setState(() {
          designNoMap = {
            for (var item in result)
              item["design_number"].toString(): item["id"] as int,
          };
          if (!designNoMap.keys.contains(designNoSelected)) {
            designNoSelected = 'Select Design Number';
          }
          // if (designNoSelected == 'Select Design Number' &&
          //     designNoMap.isNotEmpty) {
          //   designNoSelected = designNoMap.keys.first;
          // }
        });
      } else {
        setState(() {
          designNoMap = {};
          designNoSelected = 'Select Design Number';
        });
        const CustomFields().showSnackbar(context,
            "No design numbers found for the selected product/sub-product combination.");
            }
    } else {
      setState(() {
        designNoMap = {};
        designNoSelected = 'Select Design Number';
      });
    }
  }

  @override
  void dispose() {
    selectedPronameController.dispose();
    selectedStockCounterController.dispose();
    lotProductTypesController.dispose();
    karigarController.dispose();
    orderRepairController.dispose();
    qcByController.dispose();
    grossWeightController.dispose();
    lessWeightController.dispose();
    netWeightController.dispose();
    huidController.dispose();
    rateController.dispose();
    amountController.dispose();
    narrationController.dispose();
    piecesController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void getmethods() {
    gettagdetails();
  }

  void gettagdetails() {
    print(lotData);
    final product = lotData['product'] ?? {};
    selectedProname = product['title']?.toString() ?? 'N/A';
    selectedPronameController.text = selectedProname;

    karigarselected = lotData['karigar']?['customer_name']?.toString() ?? 'N/A';
    karigarController.text = karigarselected;

    rateController.text = lotData["per_item_rate"]?.toString() ?? '0';
    lessWeightController.text = "0.0";
    Productselected = product['title']?.toString() ?? 'Select Product Name';
    productId = product['id'] ?? 0;
    final stockCounter = lotData['stock_counter'] ?? {};
    selectedStockCounter = stockCounter['title']?.toString() ?? 'N/A';
    selectedStockCounterController.text = selectedStockCounter;
    final List<dynamic> lotProductTypes = lotData['lotproducttypes'] ?? [];
    final formattedTitles = lotProductTypes
        .map((e) => e['product_type']?['title']?.toString() ?? '')
        .join(',');
    lotProductTypesController.text = formattedTitles;
  }

  void _calculateNetWeight() {
    final gross = double.tryParse(grossWeightController.text) ?? 0.0;
    final less = double.tryParse(lessWeightController.text) ?? 0.0;
    final net = gross - less;
    final rate = double.tryParse(rateController.text) ?? 0.0;
    final amount = net * rate;
    setState(() {
      netWeightController.text = net.toStringAsFixed(3);
      amountController.text = amount.toStringAsFixed(3);
    });
  }

  // Show bottom sheet with recent tags in table format
  void _showRecentTagsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: themecolors().backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Text(
                "Recent Tags for Lot No. ${lotData["lot_no"]}",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: recentTags.isEmpty
                    ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "No tags available.",
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                )
                    : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(
                        label: Text(
                          "Tag No.",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Gross Wt.",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Less Wt.",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Net Wt.",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ],
                    rows: recentTags.reversed.map((tag) {
                      return DataRow(cells: [
                        DataCell(Text(
                          tag['tag_number']?.toString() ?? 'N/A',
                          style: GoogleFonts.poppins(color: Colors.white),
                        )),
                        DataCell(Text(
                          tag['gross_weight']?.toStringAsFixed(3) ??
                              '0.000',
                          style: GoogleFonts.poppins(color: Colors.white),
                        )),
                        DataCell(Text(
                          tag['less_weight']?.toStringAsFixed(3) ??
                              '0.000',
                          style: GoogleFonts.poppins(color: Colors.white),
                        )),
                        DataCell(Text(
                          tag['net_weight']?.toStringAsFixed(3) ??
                              '0.000',
                          style: GoogleFonts.poppins(color: Colors.white),
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> saveLotTag() async {
    if (_formKey.currentState!.validate()) {
      if (lotData["id"] != null &&
          lotData['stock_counter']?['id'] != null &&
          grossWeightController.text.isNotEmpty &&
          lessWeightController.text.isNotEmpty &&
          netWeightController.text.isNotEmpty &&
          rateController.text.isNotEmpty &&
          amountController.text.isNotEmpty &&
          karigarController.text.isNotEmpty
          // designNoSelected != "Select Design Number"
          ) {
        // Validate net weight
        final gross = double.tryParse(grossWeightController.text) ?? 0.0;
        final less = double.tryParse(lessWeightController.text) ?? 0.0;
        if (less > gross) {
          const CustomFields().showSnackbar(
              context, "Less Weight cannot be greater than Gross Weight");
          return;
        }

        Map<String, dynamic> lotFormData = {
          "lot_form_id": lotData['id'],
          "stock_counter_id": lotData['stock_counter']['id'],
          "gross_weight": grossWeightController.text,
          "less_weight": lessWeightController.text,
          "net_weight": netWeightController.text,
          "rate": rateController.text,
          "qc_by_id": lotData["qc_by_id"],
          "sub_product_id": subProductMap[subProductselected]?.toString(),
          "amount": amountController.text,
          "huid": huidController.text,
          "narration": narrationController.text,
        };

        Map<String, dynamic>? response = await LotTagController().saveLotTag(
            context: context,
            designNumber: designNoSelected,
            karigar: lotData["karigar"]["id"].toString(),
            productId: productMap[Productselected]!.toString(),
            productType: selectedProductType,
            itemName: selectedProname,
            netWeight: netWeightController.text,
            lotFormData: lotFormData,
            pickedFile: selectedImage,
            rate: rateController.text);

        if (response != null && response['status'] == 200) {
          // Update lotData with latest data
          try {
            List<Map<String, dynamic>> lotList =
            await LotListController().getLotList();
            final updatedLot = lotList.firstWhere(
                  (lot) => lot["id"] == lotData["id"],
              orElse: () => lotData,
            );
            setState(() {
              lotData = updatedLot;
              // Update recent tags from API response
              recentTags = (response['LotForms']['tags'] as List<dynamic>?)
                  ?.cast<Map<String, dynamic>>() ??
                  recentTags;
              lastTagNo = recentTags.isNotEmpty
                  ? recentTags.last['tag_number']?.toString()
                  : null;
              grossWeightController.clear();
              lessWeightController.clear();
              netWeightController.clear();
              amountController.clear();
              narrationController.clear();
              selectedImage = null;
              _calculateTagDoneAndBalance();
            });

            // Save tags to SharedPreferences
            await _saveTagsToPrefs();

            WidgetsBinding.instance.addPostFrameCallback((_) {
              FocusScope.of(context).requestFocus(focusNode);
            });

            // Check if no pending pieces
            if (balPcs == 0) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(
                    "All Tags Done",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  content: Text(
                    "Your Lot All Tags Creation Done",
                    style: GoogleFonts.poppins(),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        widget
                            .onNavigateBack(); // Navigate back to LotListDetail
                      },
                      child: Text(
                        "OK",
                        style: GoogleFonts.poppins(
                            color: themecolors().accentColor),
                      ),
                    ),
                  ],
                ),
              );
            }
          } catch (e) {
            print("Error updating lot data: $e");
            const CustomFields()
                .showSnackbar(context, "Error updating lot data: $e");
          }
        }
      } else {
        const CustomFields().showSnackbar(context,
            """Please fill the following fields: ${lotData['stock_counter']?['id'] == null ? "Stock Counter, " : ""}${grossWeightController.text.isEmpty ? "Gross Weight, " : ""}${lessWeightController.text.isEmpty ? "Less Weight, " : ""}${netWeightController.text.isEmpty ? "Net Weight, " : ""}${rateController.text.isEmpty ? "Rate, " : ""}${karigarController.text.isEmpty ? "Karigar, " : ""}""");
      }
    }
  }

  // Refactored to a compact, non-scrolling view for web
  Widget _buildDetailItem(String label, String value, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MouseRegion(
        cursor:
        onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) {
          if (onTap != null) {
            setState(() => _isHovering = true);
          }
        },
        onExit: (_) {
          setState(() => _isHovering = false);
        },
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isHovering && onTap != null
                  ? themecolors().accentColor.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: themecolors().accentColor,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: GoogleFonts.poppins(
                      color: _isHovering && onTap != null
                          ? Colors.yellowAccent
                          : Colors.white,
                      decoration: onTap != null
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLotDetailsSection() {
    String getValue(String key) {
      switch (key) {
        case 'id':
          return lotData['lot_no']?.toString() ?? 'N/A';
        case 'pieces':
          return lotData[key]?.toString() ?? 'N/A';
        case 'gross_weight':
          final value = lotData[key];
          if (value is String) {
            return double.tryParse(value)?.toStringAsFixed(3) ?? 'N/A';
          }
          return (value as num?)?.toDouble().toStringAsFixed(3) ?? 'N/A';
        case 'net_weight':
          final value = lotData[key];
          if (value is String) {
            return double.tryParse(value)?.toStringAsFixed(3) ?? 'N/A';
          }
          return (value as num?)?.toDouble().toStringAsFixed(3) ?? 'N/A';
        case 'total_tags':
          return lotData[key]?.toString() ?? 'N/A';
        case 'total_gross_weight':
          final value = lotData[key];
          if (value is String) {
            return double.tryParse(value)?.toStringAsFixed(3) ?? 'N/A';
          }
          return (value as num?)?.toDouble().toStringAsFixed(3) ?? 'N/A';
        case 'total_net_weight':
          final value = lotData[key];
          if (value is String) {
            return double.tryParse(value)?.toStringAsFixed(3) ?? 'N/A';
          }
          return (value as num?)?.toDouble().toStringAsFixed(3) ?? 'N/A';
        case 'tagdonepcs':
          return tagDonePcs.toString();
        case 'tagdonegross':
          return tagDoneGross.toStringAsFixed(3);
        case 'tagnetwt':
          return tagDoneNetwt.toStringAsFixed(3);
        case 'balpcs':
          return balPcs.toString();
        case 'balgross':
          return balGross.toStringAsFixed(3);
        case 'balnetwt':
          return balNetwt.toStringAsFixed(3);
        default:
          return 'N/A';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lastTagNo != null)
            _buildDetailItem(
              "Last Tag No.",
              lastTagNo!,
              onTap: _showRecentTagsBottomSheet,
            ),
          if (lastTagNo != null) const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green[200]),
                    ),
                    const SizedBox(height: 8),
                    ...totalKeys.map(
                            (key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tag Done",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green[200]),
                    ),
                    const SizedBox(height: 8),
                    ...pendingKeys.map(
                            (key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Balance",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green[200]),
                    ),
                    const SizedBox(height: 8),
                    ...balanceKeys.map(
                            (key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const isWeb = kIsWeb;

    // This widget is specifically for the web UI, so we can hardcode the layout
    // for a desktop-like experience.
    if (!isWeb) {
      // Fallback for non-web platforms if needed, or simply return the original layout
      return const Center(child: Text("This UI is optimized for web."));
    }

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onNavigateBack,
          icon: const Icon(
            CupertinoIcons.back,
            color: Colors.white,
          ),
        ),
        title: Text(
          'Lot Tags Form (Lot No. : ${lotData["lot_no"]})',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: (RawKeyEvent event) {
          if (event is RawKeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
                event.logicalKey == LogicalKeyboardKey.controlRight) {
              setState(() => _isCtrlPressed = true);
            }
            if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
              saveLotTag();
            }
          } else if (event is RawKeyUpEvent) {
            if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
                event.logicalKey == LogicalKeyboardKey.controlRight) {
              setState(() => _isCtrlPressed = false);
            }
          }
        },
        // Main Row for the two-column layout
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Form Fields
            Expanded(
              flex: 2,
              child: Card(
                color: themecolors().primaryColor,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        // First row of fields
                        Row(
                          children: [
                            Expanded(
                              child:  const CustomFields().buildTextField(
                                label: "Order/Repair No.",
                                controller: orderRepairController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Karigar*",
                                controller: karigarController,
                                keyboardType: TextInputType.text,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "QC By",
                                controller: qcByController,
                                keyboardType: TextInputType.text,
                                enabled: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Second row of fields
                        Row(
                          children: [
                            Expanded(
                              child: const CustomFields().buildDropdown("Product Name*",
                                  productMap.keys.toList(), Productselected, (val) {
                                    setState(() {
                                      Productselected = val!;
                                      if (productMap.containsKey(Productselected)) {
                                        getSubProductList(productMap[Productselected]!);
                                      } else {
                                        subProductList = [];
                                        subProductMap = {};
                                        subProductselected = 'Select Sub Product Name';
                                        designNoMap = {};
                                        designNoSelected = 'Select Design Number';
                                      }
                                    });
                                  }),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildDropdown(
                                  "Sub Product Name*",
                                  subProductMap.keys.toList(),
                                  subProductselected, (val) {
                                setState(() {
                                  subProductselected = val!;
                                  _fetchDesignNumbers();
                                });
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Third row of fields
                        Row(
                          children: [
                            Expanded(
                              child: const CustomFields().buildDropdown(
                                "Design Number*",
                                designNoMap.keys.toList(),
                                designNoSelected,
                                    (val) => setState(() => designNoSelected = val!),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Stock Counter*",
                                controller: selectedStockCounterController,
                                keyboardType: TextInputType.text,
                                enabled: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Fourth row of fields
                        Row(
                          children: [
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Pieces*",
                                controller: piecesController,
                                keyboardType: TextInputType.number,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "HUID",
                                controller: huidController,
                                keyboardType: TextInputType.text,
                                enabled: true,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Narration",
                                controller: narrationController,
                                keyboardType: TextInputType.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Fifth row of fields
                        Row(
                          children: [
                            Expanded(
                              child: const CustomFields().buildTextField(
                                focusNode: focusNode,
                                label: "Gross Weight*",
                                controller: grossWeightController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Less Weight*",
                                controller: lessWeightController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Sixth row of fields
                        Row(
                          children: [
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Net Weight*",
                                controller: netWeightController,
                                keyboardType: TextInputType.number,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: const CustomFields().buildTextField(
                                label: "Rate*",
                                controller: rateController,
                                keyboardType: TextInputType.number,
                                readOnly: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Save button
                        CustomButton(
                          text: "Save",
                          onPressed: saveLotTag,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Right Column: Details and Image
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Lot Details Section
                  buildLotDetailsSection(),
                  const SizedBox(height: 16),
                  // Image Upload Section
                  Card(
                    color: themecolors().primaryColor,
                    margin: const EdgeInsets.only(right: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tag Item Image",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (selectedImage != null)
                            Column(
                              children: [
                                const Text("Image Selected", style: TextStyle(color: Colors.white)),
                                IconButton(
                                  onPressed: () => setState(() => selectedImage = null),
                                  icon: const Icon(Icons.close, color: Colors.white),
                                ),
                              ],
                            ),
                          if (selectedImage == null)
                            CustomButton(
                              text: "Upload Image",
                              onPressed: () async {
                                final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                                if (pickedFile != null) {
                                  setState(() => selectedImage = pickedFile);
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}