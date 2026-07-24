import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/size_master_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_tag_controller.dart';

class SizePage extends StatefulWidget {
  const SizePage({super.key});

  @override
  State<SizePage> createState() => _SizePageState();
}

class _SizePageState extends State<SizePage> {
  final _formKey = GlobalKey<FormState>();
  final _sizeController = TextEditingController();
  final _rateController = TextEditingController();
  final SizeMasterApiController _apiController = SizeMasterApiController();

  List<Map<String, dynamic>> productList = [];
  Map<String, int> productMap = {};
  
  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> subProductMap = {};
  
  List<Map<String, dynamic>> sizeList = [];
  Map<String, int> sizeMap = {};
  List<String> _filteredSizes = [];

  String? Productselected;
  String? subProductselected;
  String? _selectedSize;
  int? _selectedSizeId;
  
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }
  
  Future<void> _initializeData() async {
    await Future.wait([
      getproduct(),
      getsize(),
    ]);
  }

  Future<void> getproduct() async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getproduct(context);
      if (result != null && mounted) {
        setState(() {
          productList = result;
          productMap = {
            for (var item in productList)
              item["title"].toString(): item["id"] as int
          };
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching product: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> getSubProductList(int productId) async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? result = await LotTagController().getSubProducts(context, productId);
      if (result != null && mounted) {
        setState(() {
          subProductList = result;
          subProductMap = {
            for (var item in subProductList)
              item["name"].toString(): item["id"] as int,
          };
          subProductselected = null;
          _filterSizes();
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching sub-products: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> getsize() async {
    try {
      List<Map<String, dynamic>>? result = await _apiController.getkarigar(context);
      if (result != null && mounted) {
        setState(() {
          sizeList = result;
          sizeMap = {
            for (var item in sizeList) item["size"].toString(): item["id"] as int
          };
          _filteredSizes = sizeMap.keys.toList();
        });
        _filterSizes();
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching sizes: $e");
    }
  }

  void _filterSizes() {
    if (Productselected != null && productMap.containsKey(Productselected) &&
        subProductselected != null && subProductMap.containsKey(subProductselected)) {
      final productId = productMap[Productselected];
      final subProductId = subProductMap[subProductselected];
      setState(() {
        _filteredSizes = sizeList
            .where((sizeData) => sizeData['product_id'] == productId && sizeData['sub_product_id'] == subProductId)
            .map<String>((sizeData) => sizeData['size'].toString())
            .toList();
        _selectedSize = null;
        _sizeController.clear();
        _rateController.clear();
        _selectedSizeId = null;
      });
    } else if (Productselected != null && productMap.containsKey(Productselected)) {
      final productId = productMap[Productselected];
      setState(() {
        _filteredSizes = sizeList
            .where((sizeData) => sizeData['product_id'] == productId)
            .map<String>((sizeData) => sizeData['size'].toString())
            .toList();
        _selectedSize = null;
        _sizeController.clear();
        _rateController.clear();
        _selectedSizeId = null;
      });
    } else {
      setState(() {
        _filteredSizes = sizeMap.keys.toList();
        _selectedSize = null;
        _sizeController.clear();
        _rateController.clear();
        _selectedSizeId = null;
      });
    }
  }

  void _clearForm() {
    setState(() {
      _sizeController.clear();
      _rateController.clear();
      Productselected = null;
      subProductselected = null;
      _selectedSize = null;
      _selectedSizeId = null;
      _filterSizes();
    });
  }

  Future<void> _saveSize() async {
    if (!_formKey.currentState!.validate()) return;
    
    final int? productId = productMap[Productselected];
    final int? subProductId = subProductMap[subProductselected];

    if (productId == null) {
      AppSnackbar.showError(context, "Please select a valid product");
      return;
    }

    setState(() => _isSubmitting = true);
    
    try {
      final size = _sizeController.text.trim();
      final rate = _rateController.text.trim();

      bool? success = await _apiController.addEditSize(
        context: context,
        id: _selectedSizeId,
        productId: productId,
        subProductId: subProductId,
        size: size,
        rate: rate,
      );

      if (success == true && mounted) {
        AppSnackbar.showSuccess(context, _selectedSizeId == null ? 'Size added successfully' : 'Size updated successfully');
        _clearForm();
        getsize();
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
  
  @override
  void dispose() {
    _sizeController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Size Master')),
      body: _isLoading && productList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.p24,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        padding: AppSpacing.p24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Select Filters', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Product Name",
                              hintText: 'Select Product Name',
                              value: Productselected,
                              items: productMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) {
                                setState(() {
                                  Productselected = val;
                                  if (val != null && productMap.containsKey(val)) {
                                    getSubProductList(productMap[val]!);
                                  } else {
                                    subProductList = [];
                                    subProductMap = {};
                                    subProductselected = null;
                                  }
                                  _filterSizes();
                                });
                              },
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Sub Product Name",
                              hintText: Productselected == null ? 'Select Product First' : 'Select Sub Product',
                              value: subProductselected,
                              items: subProductMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: Productselected == null ? null : (val) {
                                setState(() {
                                  subProductselected = val;
                                  _filterSizes();
                                });
                              },
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Size to Edit",
                              hintText: 'Select Size (Optional)',
                              value: _selectedSize,
                              items: _filteredSizes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedSize = val;
                                  if (val != null) {
                                    _sizeController.text = val;
                                    final selectedSizeData = sizeList.firstWhere(
                                      (item) => item['size'] == val,
                                      orElse: () => {},
                                    );
                                    if (selectedSizeData.isNotEmpty) {
                                      _rateController.text = selectedSizeData['rate'].toString();
                                      _selectedSizeId = selectedSizeData['id'];
                                    } else {
                                      _rateController.clear();
                                      _selectedSizeId = null;
                                    }
                                  } else {
                                    _sizeController.clear();
                                    _rateController.clear();
                                    _selectedSizeId = null;
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      AppCard(
                        padding: AppSpacing.p24,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_selectedSizeId == null ? 'Add New Size' : 'Edit Size', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Size*',
                                controller: _sizeController,
                                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              AppTextField(
                                label: 'Rate',
                                controller: _rateController,
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: AppSpacing.s32),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppButton.secondary(
                                      label: 'Clear',
                                      onPressed: _isSubmitting ? null : _clearForm,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s16),
                                  Expanded(
                                    child: AppButton(
                                      label: _selectedSizeId == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _saveSize,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
