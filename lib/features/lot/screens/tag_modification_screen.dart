import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';

class tag_modification extends StatefulWidget {
  const tag_modification({super.key});

  @override
  State<tag_modification> createState() => _LotTagFormState();
}

class _LotTagFormState extends State<tag_modification> {
  String selectedKarigar = '1';
  String selectedMetal = 'SILVER';
  String selectedProname = 'BACK CHAIN';
  String selectedStockCounter = 'SHOWROOM';
  String selectedProductType = '01 NAKAS';
  String selectedSize = '16';
  String selectedWastageType = 'NONE';
  bool isBulkTag = false;

  final nosPiecesController = TextEditingController();
  final RepairController = TextEditingController();
  final qcByController = TextEditingController();
  final piecesController = TextEditingController();
  final grossWeightController = TextEditingController();
  final lessWeightController = TextEditingController(text: '0.0');
  final netWeightController = TextEditingController(text: '0.0');
  final huidController = TextEditingController();
  final rateController = TextEditingController();
  final amountController = TextEditingController();
  final perGramAmountController = TextEditingController();
  final narrationController = TextEditingController();
  final tadController = TextEditingController();
  final touchController = TextEditingController();
  final PurchasebillnoController = TextEditingController();

  bool isUnclearNarration = false;
  final maxWastPercentController = TextEditingController();
  final maxWastFlatController = TextEditingController();
  final maxMcPerGramController = TextEditingController();
  final maxMcFlatController = TextEditingController();
  final minWastePercentController = TextEditingController();
  final minWasteFlatController = TextEditingController();
  final minMcPerGramController = TextEditingController();
  final minMcFlatController = TextEditingController();
  
  bool calcOnPcs = true;
  bool lessStone = true;
  String selectedStoneProname = 'Color';
  String selectedUnit = 'GM';
  final pcsController = TextEditingController();
  final weightController = TextEditingController();
  final rateStoneController = TextEditingController();
  double amount = 0.0;
  List<Map<String, dynamic>> tableData = [];

  void calculateAmount() {
    final weight = double.tryParse(weightController.text) ?? 0;
    final rate = double.tryParse(rateStoneController.text) ?? 0;
    setState(() {
      amount = weight * rate;
    });
  }

  void addToTable() {
    if (pcsController.text.isEmpty ||
        weightController.text.isEmpty ||
        rateStoneController.text.isEmpty) {
      return;
    }
    setState(() {
      tableData.add({
        'proname': selectedStoneProname,
        'pcs': pcsController.text,
        'weight': weightController.text,
        'rate': rateStoneController.text,
      });
      pcsController.clear();
      weightController.clear();
      rateStoneController.clear();
      amount = 0;
    });
  }

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    grossWeightController.addListener(_calculateNetWeight);
    lessWeightController.addListener(_calculateNetWeight);
  }

  @override
  void dispose() {
    grossWeightController.removeListener(_calculateNetWeight);
    lessWeightController.removeListener(_calculateNetWeight);
    grossWeightController.dispose();
    lessWeightController.dispose();
    netWeightController.dispose();
    nosPiecesController.dispose();
    RepairController.dispose();
    qcByController.dispose();
    piecesController.dispose();
    huidController.dispose();
    rateController.dispose();
    amountController.dispose();
    perGramAmountController.dispose();
    narrationController.dispose();
    tadController.dispose();
    touchController.dispose();
    PurchasebillnoController.dispose();
    maxWastPercentController.dispose();
    maxWastFlatController.dispose();
    maxMcPerGramController.dispose();
    maxMcFlatController.dispose();
    minWastePercentController.dispose();
    minWasteFlatController.dispose();
    minMcPerGramController.dispose();
    minMcFlatController.dispose();
    pcsController.dispose();
    weightController.dispose();
    rateStoneController.dispose();
    super.dispose();
  }

  void _calculateNetWeight() {
    final gross = double.tryParse(grossWeightController.text) ?? 0.0;
    final less = double.tryParse(lessWeightController.text) ?? 0.0;
    final net = gross - less;
    setState(() {
      netWeightController.text = net.toStringAsFixed(2);
    });
  }

  XFile? _selectedImage;

  void _showImageSourceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return kIsWeb
            ? AlertDialog(
                title: Text("Select Image", style: AppTypography.h3),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.image),
                      title: const Text("Image"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setState(() => _selectedImage = XFile(pickedFile.path));
                        }
                      },
                    ),
                  ],
                ),
              )
            : AlertDialog(
                title: Text("Choose Option", style: AppTypography.h3),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.camera_alt),
                      title: const Text("Camera"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
                        if (pickedFile != null) {
                          setState(() => _selectedImage = XFile(pickedFile.path));
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo_library),
                      title: const Text("Gallery"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setState(() => _selectedImage = XFile(pickedFile.path));
                        }
                      },
                    ),
                  ],
                ),
              );
      },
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
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tag Modification'),
        leading: !kIsWeb ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back),
        ) : null,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: AppCard(
              padding: AppSpacing.p24,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tag Details', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s24),

                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            icon: Icons.image,
                            label: "Upload Tag Item Image",
                            onPressed: () => _showImageSourceDialog(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s24),

                    _buildResponsiveRow([
                      AppTextField(
                        label: "Tag No.",
                        controller: tadController,
                        keyboardType: TextInputType.number,
                      ),
                      AppDropdown<String>(
                        label: "Product Name",
                        value: selectedProname,
                        items: ["BACK CHAIN", "RING", "PENDANT"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedProname = val); },
                      ),
                      AppDropdown<String>(
                        label: "Sub Product Name",
                        value: selectedProname,
                        items: ["BACK CHAIN", "RING", "PENDANT"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedProname = val); },
                      ),
                    ], isMobile),

                    _buildResponsiveRow([
                      AppDropdown<String>(
                        label: "Stock Counter",
                        value: selectedStockCounter,
                        items: ["SHOWROOM", "WAREHOUSE"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedStockCounter = val); },
                      ),
                      AppDropdown<String>(
                        label: "Product Type",
                        value: selectedProductType,
                        items: ["01 NAKAS", "02 CHAIN", "03 RING"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedProductType = val); },
                      ),
                      AppDropdown<String>(
                        label: "Karigar",
                        value: selectedKarigar,
                        items: List.generate(10, (i) => "${i + 1}").map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedKarigar = val); },
                      ),
                    ], isMobile),

                    _buildResponsiveRow([
                      AppDropdown<String>(
                        label: "Sub Karigar",
                        value: selectedKarigar,
                        items: List.generate(10, (i) => "${i + 1}").map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) { if (val != null) setState(() => selectedKarigar = val); },
                      ),
                      AppTextField(
                        label: "Narration",
                        controller: narrationController,
                      ),
                      AppTextField(
                        label: "Repair No.",
                        controller: RepairController,
                        keyboardType: TextInputType.number,
                      ),
                    ], isMobile),

                    const SizedBox(height: AppSpacing.s24),
                    const Divider(),
                    const SizedBox(height: AppSpacing.s24),
                    
                    Text('Weight Details', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s24),

                    _buildResponsiveRow([
                      AppTextField(
                        label: "Gross Weight",
                        controller: grossWeightController,
                        keyboardType: TextInputType.number,
                      ),
                      AppTextField(
                        label: "Less Weight",
                        controller: lessWeightController,
                        keyboardType: TextInputType.number,
                      ),
                      AppTextField(
                        label: "Net Weight",
                        controller: netWeightController,
                        keyboardType: TextInputType.number,
                        readOnly: true,
                      ),
                    ], isMobile),

                    _buildResponsiveRow([
                      AppTextField(
                        label: "Pieces",
                        controller: piecesController,
                        keyboardType: TextInputType.number,
                      ),
                      AppTextField(
                        label: "Touch",
                        controller: touchController,
                        keyboardType: TextInputType.number,
                      ),
                      AppTextField(
                        label: "Purchase Bill No.",
                        controller: PurchasebillnoController,
                        keyboardType: TextInputType.number,
                      ),
                    ], isMobile),

                     _buildResponsiveRow([
                      AppTextField(
                        label: "HUID",
                        controller: huidController,
                      ),
                      AppTextField(
                        label: "Rate",
                        controller: rateController,
                        keyboardType: TextInputType.number,
                      ),
                      AppTextField(
                        label: "QC By",
                        controller: qcByController,
                      ),
                    ], isMobile),

                    const SizedBox(height: AppSpacing.s32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppButton(
                          label: "Save Tag",
                          icon: Icons.save,
                          onPressed: () {
                            AppSnackbar.showSuccess(context, "Saved Tag successfully");
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
