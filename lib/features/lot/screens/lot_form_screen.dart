import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';

class LotForm extends StatefulWidget {
  const LotForm({super.key});

  @override
  State<LotForm> createState() => _LotFormState();
}

class _LotFormState extends State<LotForm> {
  final piecesController = TextEditingController();
  final MetalController = TextEditingController();
  final PersantageController = TextEditingController(text: "%(Persantage)");
  final grossWeightController = TextEditingController();
  final lessWeightController = TextEditingController(text: "0.0");
  final netWeightController = TextEditingController(text: "0.0");
  final perItemRateController = TextEditingController();
  final amountController = TextEditingController();
  final qcByController = TextEditingController();
  final huidController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  
  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  String? karigarselected;

  Map<String, int> QCByMap = {};
  List<Map<String, dynamic>> QCByList = [];
  String? QCByselected;

  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  String? stockcounterselected;

  Map<String, int> producttypemap = {};
  List<Map<String, dynamic>> producttypelist = [];
  String? Productypetselected;

  Map<String, int> productMap = {};
  List<Map<String, dynamic>> productList = [];
  String? Productselected;

  bool isLoading = true;
  bool _isCtrlPressed = false; 
  final FocusNode _focusNode = FocusNode(); 

  void clearFields() {
    setState(() {
      piecesController.clear();
      MetalController.clear();
      PersantageController.text = "%(Persantage)";
      grossWeightController.clear();
      lessWeightController.text = "0.0";
      netWeightController.text = "0.0";
      perItemRateController.clear();
      amountController.clear();
      qcByController.clear();
      huidController.clear();
      karigarselected = null;
      QCByselected = null;
      stockcounterselected = null;
      Productypetselected = null;
      Productselected = null;
    });
  }

  @override
  void initState() {
    super.initState();
    getmethods();
    grossWeightController.addListener(_calculateNetWeight);
    lessWeightController.addListener(_calculateNetWeight);
    piecesController.addListener(_calculateNetWeight);
    perItemRateController.addListener(_calculateNetWeight);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    piecesController.dispose();
    MetalController.dispose();
    PersantageController.dispose();
    grossWeightController.dispose();
    lessWeightController.dispose();
    netWeightController.dispose();
    perItemRateController.dispose();
    amountController.dispose();
    qcByController.dispose();
    huidController.dispose();
    super.dispose();
  }

  Future<void> getmethods() async {
    await Future.wait([
      getkarigar(),
      getstockcounter(),
      getproducttype(),
      getproduct(),
      getQCBy(),
    ]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> getQCBy() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getQCById(context);
      if (result != null && mounted) {
        setState(() {
          QCByList = result;
          QCByMap = {for (var item in QCByList) item["username"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching QC By: $e");
    }
  }

  Future<void> getkarigar() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getkarigarSuppier(context);
      if (result != null && mounted) {
        setState(() {
          karigarList = result;
          karigarMap = {for (var item in karigarList) item["customer_name"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching karigar: $e");
    }
  }

  Future<void> getstockcounter() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getstockcounter(context);
      if (result != null && mounted) {
        setState(() {
          stockcounterlist = result;
          stockcountermap = {for (var item in stockcounterlist) item["title"].toString(): item["id"] as int};

          if (stockcountermap.containsKey('Showroom')) {
            stockcounterselected = 'Showroom';
          } else if (stockcounterlist.isNotEmpty) {
            stockcounterselected = stockcounterlist.first["title"].toString();
          }
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching stock counter: $e");
    }
  }

  Future<void> getproducttype() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getproducttype(context);
      if (result != null && mounted) {
        setState(() {
          producttypelist = result;
          producttypemap = {for (var item in producttypelist) item["title"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching product type: $e");
    }
  }

  Future<void> getproduct() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getproduct(context);
      if (result != null && mounted) {
        setState(() {
          productList = result;
          productMap = {for (var item in productList) item["title"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching product: $e");
    }
  }

  void _calculateNetWeight() {
    final gross = double.tryParse(grossWeightController.text) ?? 0.0;
    final less = double.tryParse(lessWeightController.text) ?? 0.0;
    final net = gross - less;
    final pices = double.tryParse(piecesController.text) ?? 0.0;
    final peritemrat = double.tryParse(perItemRateController.text) ?? 0.0;
    final amount = pices * peritemrat;

    setState(() {
      netWeightController.text = net.toStringAsFixed(2);
      amountController.text = amount.toStringAsFixed(2);
    });
  }

  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft || event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = true;
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        HardwareKeyboard.instance.addHandler((KeyEvent keyEvent) {
          if (keyEvent is KeyDownEvent && keyEvent.logicalKey == LogicalKeyboardKey.keyS && event.isControlPressed) {
            return true;
          }
          return false;
        });
        _saveForm(); 
      }
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        _saveForm();
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft || event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = false;
      }
    }
  }

  void clearForm() {
    setState(() {
      Productselected = null;
      Productypetselected = null;
      karigarselected = null;
      QCByselected = null;
      MetalController.clear();
      PersantageController.text = "%(Persantage)";
      grossWeightController.clear();
      lessWeightController.clear();
      netWeightController.text = "0.0";
      piecesController.clear();
      perItemRateController.clear();
      amountController.clear();
      qcByController.clear();
      huidController.clear();

      if (stockcountermap.containsKey('Showroom')) {
        stockcounterselected = 'Showroom';
      }
    });
  }

  Future<void> _saveForm() async {
    final int? stockCounterId = stockcountermap[stockcounterselected];

    if (_formKey.currentState!.validate() &&
        karigarselected != null &&
        Productselected != null &&
        stockCounterId != null &&
        Productypetselected != null &&
        grossWeightController.text.isNotEmpty &&
        lessWeightController.text.isNotEmpty &&
        netWeightController.text.isNotEmpty &&
        piecesController.text.isNotEmpty &&
        perItemRateController.text.isNotEmpty) {
          
      setState(() => isLoading = true);
      
      try {
        final lotFormData = {
          "account_id": karigarMap.keys.firstWhere((k) => karigarMap[k].toString() == karigarselected).toString(),
          "product_id": productMap[Productselected].toString(),
          "stock_counter_id": stockCounterId.toString(),
          "gross_weight": grossWeightController.text.trim(),
          "less_weight": lessWeightController.text.trim(),
          "net_weight": netWeightController.text.trim(),
          "pieces": piecesController.text.trim(),
          "qc_by_id": QCByMap[QCByselected]?.toString(),
          "per_item_rate": perItemRateController.text.trim(),
          "amount": amountController.text.trim(),
          "product_type_id": producttypemap[Productypetselected],
          "qc_by": qcByController.text.trim(),
          "huid": huidController.text.trim(),
        };

        final responseData = await LotFormController().saveLotForm(lotFormData, context);

        if (responseData != null && responseData["lot_no"] != null) {
          clearForm();
          final lotNumber = responseData["lot_no"].toString();
          if (mounted) _showLotNumberPopup(lotNumber); 
        } else {
          if (mounted) AppSnackbar.showError(context, "Failed to save Lot Form.");
        }
      } catch (e) {
        if (mounted) AppSnackbar.showError(context, "Error saving form: $e");
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    } else {
      AppSnackbar.showWarning(context, "Please fill all required fields correctly.");
    }
  }

  void _showLotNumberPopup(String lotNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(CupertinoIcons.check_mark_circled_solid, color: AppColors.success),
              const SizedBox(width: AppSpacing.s8),
              Text("Lot Form Saved", style: AppTypography.title),
            ],
          ),
          content: Text("Your Lot Number is: $lotNumber", style: AppTypography.body),
          actions: [
            AppButton(
              label: "OK",
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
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
        title: const Text('Lot Form'),
        leading: !kIsWeb ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back),
        ) : null,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RawKeyboardListener(
              focusNode: _focusNode,
              autofocus: true,
              onKey: _handleKeyPress,
              child: SingleChildScrollView(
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
                            Text('Lot Details', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s24),

                            _buildResponsiveRow([
                              AppDropdown<String>(
                                label: "Karigar/Supplier*",
                                hintText: 'Select Karigar',
                                value: karigarselected,
                                items: karigarMap.values.map((e) => DropdownMenuItem(value: e.toString(), child: Text(karigarMap.keys.firstWhere((k) => karigarMap[k] == e)))).toList(),
                                onChanged: (val) => setState(() => karigarselected = val),
                              ),
                              AppDropdown<String>(
                                label: "Product Name*",
                                hintText: 'Select Product',
                                value: Productselected,
                                items: productMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (val) => setState(() => Productselected = val),
                              ),
                              AppDropdown<String>(
                                label: "Stock Counter*",
                                hintText: 'Select Counter',
                                value: stockcounterselected,
                                items: stockcountermap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (val) => setState(() => stockcounterselected = val),
                              ),
                            ], isMobile),

                            _buildResponsiveRow([
                              AppDropdown<String>(
                                label: "Product Type*",
                                hintText: 'Select Type',
                                value: Productypetselected,
                                items: producttypemap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (val) => setState(() => Productypetselected = val),
                              ),
                              AppTextField(
                                label: "Pieces*",
                                controller: piecesController,
                                keyboardType: TextInputType.number,
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                              AppTextField(
                                label: "Per Item Rate*",
                                controller: perItemRateController,
                                keyboardType: TextInputType.number,
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                            ], isMobile),

                            _buildResponsiveRow([
                              AppDropdown<String>(
                                label: "QC By*",
                                hintText: 'Select QC',
                                value: QCByselected,
                                items: QCByMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (val) => setState(() => QCByselected = val),
                              ),
                              AppTextField(
                                label: "HUID",
                                controller: huidController,
                              ),
                              if (!isMobile) const SizedBox(), // Placeholder for grid alignment
                            ], isMobile),

                            const SizedBox(height: AppSpacing.s24),
                            const Divider(),
                            const SizedBox(height: AppSpacing.s24),
                            
                            Text('Weight Details', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s24),

                            _buildResponsiveRow([
                              AppTextField(
                                label: "Gross Weight*",
                                controller: grossWeightController,
                                keyboardType: TextInputType.number,
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                              AppTextField(
                                label: "Less Weight*",
                                controller: lessWeightController,
                                keyboardType: TextInputType.number,
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                              AppTextField(
                                label: "Net Weight",
                                controller: netWeightController,
                                keyboardType: TextInputType.number,
                                readOnly: true,
                              ),
                            ], isMobile),

                            const SizedBox(height: AppSpacing.s32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AppButton.secondary(
                                  label: 'Clear',
                                  onPressed: clearFields,
                                ),
                                const SizedBox(width: AppSpacing.s16),
                                AppButton(
                                  label: 'Save Lot Form',
                                  icon: Icons.save,
                                  onPressed: _saveForm,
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
            ),
    );
  }
}
