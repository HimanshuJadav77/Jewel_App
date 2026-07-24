import 'dart:convert';
import 'package:bhagwatiadmin/features/lot/controllers/lot_tag_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_list_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:universal_html/html.dart' as html;

import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';

class Lot_Tag_Form extends StatefulWidget {
  final Map<String, dynamic> lotData;
  final VoidCallback onNavigateBack;

  const Lot_Tag_Form({super.key, required this.lotData, required this.onNavigateBack});

  @override
  State<Lot_Tag_Form> createState() => _Lot_Tag_FormState();
}

class _Lot_Tag_FormState extends State<Lot_Tag_Form> {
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
  final TextEditingController netWeightController = TextEditingController(text: '0.0');
  final TextEditingController huidController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController narrationController = TextEditingController();
  final TextEditingController piecesController = TextEditingController(text: '1');
  final FocusNode _focusNode = FocusNode();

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
  String? lastTagNo; 
  List<Map<String, dynamic>> recentTags = []; 
  bool _isHovering = false; 

  final SharedPreferenceService _prefs = SharedPreferenceService();

  final List<String> totalKeys = ['pieces', 'gross_weight', 'net_weight'];
  final List<String> pendingKeys = ['tagdonepcs', 'tagdonegross', 'tagnetwt'];
  final List<String> balanceKeys = ['balpcs', 'balgross', 'balnetwt'];

  final Map<String, String> keyLabels = {
    'pieces': 'Total Pieces', 'gross_weight': 'Total Gross Weight', 'net_weight': 'Total Net Weight',
    'total_tags': 'Pending Pieces', 'total_gross_weight': 'Pending Gross Weight', 'total_net_weight': 'Pending Net Weight',
    'tagdonepcs': 'Tag Done Pieces', 'tagdonegross': 'Tag Done Gross Weight', 'tagnetwt': 'Tag Done Net Weight',
    'balpcs': 'Balance Pieces', 'balgross': 'Balance Gross Weight', 'balnetwt': 'Balance Net Weight',
  };

  late int tagDonePcs;
  late double tagDoneGross;
  late double tagDoneNetwt;
  late int balPcs;
  late double balGross;
  late double balNetwt;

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

  Future<void> _loadTagsFromPrefs() async {
    String? tagsJson = await _prefs.getString('recent_tags_${lotData["id"]}');
    if (tagsJson != null) {
      try {
        List<dynamic> tagsList = jsonDecode(tagsJson);
        setState(() {
          recentTags = tagsList.cast<Map<String, dynamic>>();
          lastTagNo = recentTags.isNotEmpty ? recentTags.last['tag_number']?.toString() : null;
        });
      } catch (e) {
        debugPrint("Error decoding tags from SharedPreferences: $e");
      }
    }
  }

  Future<void> _saveTagsToPrefs() async {
    try {
      String tagsJson = jsonEncode(recentTags);
      await _prefs.saveString('recent_tags_${lotData["id"]}', tagsJson);
    } catch (e) {
      debugPrint("Error saving tags to SharedPreferences: $e");
    }
  }

  void _calculateTagDoneAndBalance() {
    setState(() {
      tagDonePcs = lotData["total_tags"] ?? 0;
      tagDoneGross = (lotData["total_gross_weight"] as num?)?.toDouble() ?? 0.0;
      tagDoneNetwt = (lotData["total_net_weight"] as num?)?.toDouble() ?? 0.0;

      balPcs = (lotData["pieces"] ?? 0) - tagDonePcs;
      balGross = ((lotData["gross_weight"] as num?)?.toDouble() ?? 0.0) - tagDoneGross;
      balNetwt = ((lotData["gross_weight"] as num?)?.toDouble() ?? 0.0) -
          ((lotData["less_weight"] as num?)?.toDouble() ?? 0.0) - tagDoneNetwt;

      if (balNetwt < 0) balNetwt = 0.0;
      if (balGross < 0) balGross = 0.0;
      if (balPcs < 0) balPcs = 0;
    });
  }

  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result = await LotFormController().getproduct(context);
    if (result != null && mounted) {
      setState(() {
        productList = result;
        productMap = { for (var item in productList) item["title"].toString(): item["id"] as int };
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching product");
    }
  }

  Future<void> getSubProductList(int productId) async {
    List<Map<String, dynamic>>? result = await LotTagController().getSubProducts(context, productId);

    if (result != null && mounted) {
      setState(() {
        subProductList = result;
        subProductMap = { for (var item in subProductList) item["name"].toString(): item["id"] as int };
        if (!subProductMap.keys.contains(subProductselected)) {
          subProductselected = 'Select Sub Product Name';
        }
        if (subProductselected == 'Select Sub Product Name' && subProductMap.isNotEmpty) {
          subProductselected = subProductMap.keys.first;
        }
      });
      if (subProductselected != 'Select Sub Product Name' && subProductMap.isNotEmpty) {
        _fetchDesignNumbers();
      }
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching sub-products");
      if (mounted) {
        setState(() {
          subProductList = [];
          subProductMap = {};
          subProductselected = 'Select Sub Product Name';
          designNoMap = {};
          designNoSelected = 'Select Design Number';
        });
      }
    }
  }

  Future<void> _fetchDesignNumbers() async {
    final int? selectedProductId = productMap[Productselected];
    final int? selectedSubProductId = subProductMap[subProductselected];

    if (selectedProductId != null && selectedSubProductId != null &&
        Productselected != 'Select Product Name' && subProductselected != 'Select Sub Product Name') {
      List<Map<String, dynamic>>? result = await LotTagController().getDesignMaster(context, selectedProductId, selectedSubProductId);

      if (result != null && result.isNotEmpty && mounted) {
        setState(() {
          designNoMap = { for (var item in result) item["design_number"].toString(): item["id"] as int };
          if (!designNoMap.keys.contains(designNoSelected)) {
            designNoSelected = 'Select Design Number';
          }
        });
      } else {
        if (mounted) {
          setState(() {
            designNoMap = {};
            designNoSelected = 'Select Design Number';
          });
          AppSnackbar.showWarning(context, "No design numbers found for the selected product/sub-product combination.");
        }
      }
    } else {
      if (mounted) {
        setState(() {
          designNoMap = {};
          designNoSelected = 'Select Design Number';
        });
      }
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
    final formattedTitles = lotProductTypes.map((e) => e['product_type']?['title']?.toString() ?? '').join(',');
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

  void _showRecentTagsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: AppSpacing.p24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Recent Tags (Lot No. ${lotData["lot_no"]})", style: AppTypography.h3),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: recentTags.isEmpty
                    ? Center(child: Text("No tags available.", style: AppTypography.subtitle))
                    : AppDataTable(
                        columns: const ["Tag No.", "Gross Wt.", "Less Wt.", "Net Wt."],
                        data: recentTags.reversed.map((tag) => {
                          "Tag No.": tag['tag_number']?.toString() ?? 'N/A',
                          "Gross Wt.": tag['gross_weight']?.toStringAsFixed(3) ?? '0.000',
                          "Less Wt.": tag['less_weight']?.toStringAsFixed(3) ?? '0.000',
                          "Net Wt.": tag['net_weight']?.toStringAsFixed(3) ?? '0.000',
                        }).toList(),
                      ),
              ),
            ],
          ),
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
          karigarController.text.isNotEmpty) {
        
        final gross = double.tryParse(grossWeightController.text) ?? 0.0;
        final less = double.tryParse(lessWeightController.text) ?? 0.0;
        if (less > gross) {
          AppSnackbar.showWarning(context, "Less Weight cannot be greater than Gross Weight");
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
          try {
            List<Map<String, dynamic>> lotList = await LotListController().getLotList();
            final updatedLot = lotList.firstWhere((lot) => lot["id"] == lotData["id"], orElse: () => lotData);
            setState(() {
              lotData = updatedLot;
              recentTags = (response['LotForms']['tags'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? recentTags;
              lastTagNo = recentTags.isNotEmpty ? recentTags.last['tag_number']?.toString() : null;
              grossWeightController.clear();
              lessWeightController.clear();
              netWeightController.clear();
              amountController.clear();
              narrationController.clear();
              selectedImage = null;
              _calculateTagDoneAndBalance();
            });

            await _saveTagsToPrefs();

            WidgetsBinding.instance.addPostFrameCallback((_) {
              FocusScope.of(context).requestFocus(focusNode);
            });

            if (balPcs == 0) {
              if (mounted) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Row(
                      children: [
                        const Icon(Icons.check_circle, color: AppColors.success),
                        const SizedBox(width: AppSpacing.s8),
                        Text("All Tags Done", style: AppTypography.title),
                      ],
                    ),
                    content: Text("Your Lot All Tags Creation Done", style: AppTypography.body),
                    actions: [
                      AppButton(
                        label: "OK",
                        onPressed: () {
                          Navigator.pop(context); 
                          widget.onNavigateBack(); 
                        },
                      ),
                    ],
                  ),
                );
              }
            }
          } catch (e) {
             if (mounted) AppSnackbar.showError(context, "Error updating lot data: $e");
          }
        }
      } else {
        AppSnackbar.showWarning(context, "Please fill all required fields correctly.");
      }
    }
  }

  Widget _buildDetailItem(String label, String value, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MouseRegion(
        cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) { if (onTap != null) setState(() => _isHovering = true); },
        onExit: (_) { setState(() => _isHovering = false); },
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isHovering && onTap != null ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: "$label: ", style: AppTypography.subtitle.copyWith(color: AppColors.primary)),
                  TextSpan(text: value, style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: onTap != null ? TextDecoration.underline : TextDecoration.none,
                  )),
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
        case 'id': return lotData['lot_no']?.toString() ?? 'N/A';
        case 'pieces': return lotData[key]?.toString() ?? 'N/A';
        case 'gross_weight': return (lotData[key] is String ? double.tryParse(lotData[key]) : (lotData[key] as num?)?.toDouble())?.toStringAsFixed(3) ?? 'N/A';
        case 'net_weight': return (lotData[key] is String ? double.tryParse(lotData[key]) : (lotData[key] as num?)?.toDouble())?.toStringAsFixed(3) ?? 'N/A';
        case 'total_tags': return lotData[key]?.toString() ?? 'N/A';
        case 'total_gross_weight': return (lotData[key] is String ? double.tryParse(lotData[key]) : (lotData[key] as num?)?.toDouble())?.toStringAsFixed(3) ?? 'N/A';
        case 'total_net_weight': return (lotData[key] is String ? double.tryParse(lotData[key]) : (lotData[key] as num?)?.toDouble())?.toStringAsFixed(3) ?? 'N/A';
        case 'tagdonepcs': return tagDonePcs.toString();
        case 'tagdonegross': return tagDoneGross.toStringAsFixed(3);
        case 'tagnetwt': return tagDoneNetwt.toStringAsFixed(3);
        case 'balpcs': return balPcs.toString();
        case 'balgross': return balGross.toStringAsFixed(3);
        case 'balnetwt': return balNetwt.toStringAsFixed(3);
        default: return 'N/A';
      }
    }

    return AppCard(
      padding: AppSpacing.p16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lastTagNo != null)
            _buildDetailItem("Last Tag No.", lastTagNo!, onTap: _showRecentTagsBottomSheet),
          if (lastTagNo != null) const SizedBox(height: 8),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total", style: AppTypography.title.copyWith(color: AppColors.success)),
                    const SizedBox(height: 8),
                    ...totalKeys.map((key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Tag Done", style: AppTypography.title.copyWith(color: AppColors.info)),
                    const SizedBox(height: 8),
                    ...pendingKeys.map((key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Balance", style: AppTypography.title.copyWith(color: AppColors.warning)),
                    const SizedBox(height: 8),
                    ...balanceKeys.map((key) => _buildDetailItem(keyLabels[key] ?? key, getValue(key))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveRow(List<Widget> children, bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: child,
        )).toList(),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.map((child) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: child,
          ),
        )).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(child: Text("This UI is optimized for web."));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onNavigateBack,
          icon: const Icon(CupertinoIcons.back),
        ),
        title: Text('Lot Tags Form (Lot No. : ${lotData["lot_no"]})'),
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
        child: Padding(
          padding: AppSpacing.p16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: AppCard(
                  padding: AppSpacing.p24,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tag Information', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.s24),

                        _buildResponsiveRow([
                          AppTextField(
                            label: "Order/Repair No.",
                            controller: orderRepairController,
                            keyboardType: TextInputType.number,
                          ),
                          AppTextField(
                            label: "Karigar*",
                            controller: karigarController,
                            readOnly: true,
                          ),
                          AppTextField(
                            label: "QC By",
                            controller: qcByController,
                            readOnly: true,
                          ),
                        ], false),

                        _buildResponsiveRow([
                          AppDropdown<String>(
                            label: "Product Name*",
                            value: Productselected,
                            items: productMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  Productselected = val;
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
                              }
                            },
                          ),
                          AppDropdown<String>(
                            label: "Sub Product Name*",
                            value: subProductselected,
                            items: subProductMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  subProductselected = val;
                                  _fetchDesignNumbers();
                                });
                              }
                            },
                          ),
                        ], false),

                        _buildResponsiveRow([
                          AppDropdown<String>(
                            label: "Design Number*",
                            value: designNoSelected,
                            items: designNoMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (val) { if (val != null) setState(() => designNoSelected = val); },
                          ),
                          AppTextField(
                            label: "Stock Counter*",
                            controller: selectedStockCounterController,
                            readOnly: true,
                          ),
                        ], false),

                        _buildResponsiveRow([
                          AppTextField(
                            label: "Pieces*",
                            controller: piecesController,
                            readOnly: true,
                          ),
                          AppTextField(
                            label: "HUID",
                            controller: huidController,
                          ),
                          AppTextField(
                            label: "Narration",
                            controller: narrationController,
                          ),
                        ], false),
                        
                        const SizedBox(height: AppSpacing.s16),
                        const Divider(),
                        const SizedBox(height: AppSpacing.s16),

                        Text('Weight Details', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.s24),

                        _buildResponsiveRow([
                          AppTextField(
                            focusNode: focusNode,
                            label: "Gross Weight*",
                            controller: grossWeightController,
                            keyboardType: TextInputType.number,
                          ),
                          AppTextField(
                            label: "Less Weight*",
                            controller: lessWeightController,
                            keyboardType: TextInputType.number,
                          ),
                        ], false),

                        _buildResponsiveRow([
                          AppTextField(
                            label: "Net Weight*",
                            controller: netWeightController,
                            readOnly: true,
                          ),
                          AppTextField(
                            label: "Rate*",
                            controller: rateController,
                            readOnly: true,
                          ),
                        ], false),

                        const SizedBox(height: AppSpacing.s32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AppButton(
                              label: "Save Tag",
                              icon: Icons.save,
                              onPressed: saveLotTag,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    buildLotDetailsSection(),
                    const SizedBox(height: AppSpacing.s16),
                    AppCard(
                      padding: AppSpacing.p16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Tag Item Image", style: AppTypography.title),
                          const SizedBox(height: AppSpacing.s16),
                          if (selectedImage != null)
                            Column(
                              children: [
                                Text("Image Selected", style: AppTypography.subtitle.copyWith(color: AppColors.success)),
                                IconButton(
                                  onPressed: () => setState(() => selectedImage = null),
                                  icon: const Icon(Icons.close, color: AppColors.error),
                                ),
                              ],
                            ),
                          if (selectedImage == null)
                            SizedBox(
                              width: double.infinity,
                              child: AppButton.secondary(
                                label: "Upload Image",
                                icon: Icons.image,
                                onPressed: () async {
                                  final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                                  if (pickedFile != null) {
                                    setState(() => selectedImage = pickedFile);
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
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
}
