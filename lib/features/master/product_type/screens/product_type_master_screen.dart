import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/models/product_type_model.dart';
import '../controllers/product_type_master_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';

class ProductTypePage extends StatefulWidget {
  const ProductTypePage({super.key});

  @override
  State<ProductTypePage> createState() => _ProductTypePageState();
}

class _ProductTypePageState extends State<ProductTypePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final ProductTypeMasterController _controller = ProductTypeMasterController();

  List<ProductType> _productTypes = [];
  ProductType? _selectedProductType;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> producttypemap = {};
  String? selectedProductTypeDropdown;

  @override
  void initState() {
    super.initState();
    _loadProductTypes();
  }

  Future<void> _loadProductTypes() async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? dropdownResult = await LotFormController().getproducttype(context);
      if (dropdownResult != null) {
        setState(() {
          producttypemap = {
            for (var item in dropdownResult)
              item["title"].toString(): item["id"] as int
          };
          _productTypes = dropdownResult.map((item) => ProductType.fromMap(item)).toList();
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error loading product types: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onProductTypeSelected(String? title) {
    setState(() {
      selectedProductTypeDropdown = title;
      if (title != null) {
        final selectedId = producttypemap[title];
        final matches = _productTypes.where((e) => e.id == selectedId);
        _selectedProductType = matches.isNotEmpty ? matches.first : null;
        _titleController.text = _selectedProductType?.title ?? '';
      } else {
        _clearForm();
      }
    });
  }

  void _clearForm() {
    setState(() {
      _selectedProductType = null;
      _titleController.clear();
      selectedProductTypeDropdown = null;
    });
  }

  Future<void> _addProductType() async {
    if (!_formKey.currentState!.validate() || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please enter a product type name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.addProductType(context, _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadProductTypes();
        if (mounted) AppSnackbar.showSuccess(context, 'Product type added successfully');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updateProductType() async {
    if (!_formKey.currentState!.validate() || _selectedProductType == null || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please select a product type and enter a new name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.updateProductType(context, _selectedProductType!.id.toString(), _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadProductTypes();
        if (mounted) AppSnackbar.showSuccess(context, 'Product type updated successfully');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Type Master')),
      body: _isLoading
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
                            Text('Select Product Type', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Product Type",
                              hintText: 'Select Product Type',
                              value: selectedProductTypeDropdown,
                              items: producttypemap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: _onProductTypeSelected,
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
                              Text(_selectedProductType == null ? 'Add New Product Type' : 'Edit Product Type', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Product Type Name*',
                                controller: _titleController,
                                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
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
                                      label: _selectedProductType == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _selectedProductType == null ? _addProductType : _updateProductType,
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
