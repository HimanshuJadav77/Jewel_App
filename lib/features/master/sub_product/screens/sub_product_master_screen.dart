import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/sub_product_master_controller.dart';
import '../../product_name/controllers/product_name_master_controller.dart';

class SubProductMaster extends StatefulWidget {
  static const String routeName = '/sub-product-master';

  const SubProductMaster({super.key});

  @override
  State<SubProductMaster> createState() => _SubProductMasterState();
}

class _SubProductMasterState extends State<SubProductMaster> {
  final _formKey = GlobalKey<FormState>();
  final _subProductNameController = TextEditingController();
  Map<String, dynamic>? _selectedProduct;
  Map<String, dynamic>? _selectedSubProduct;
  String? _editingId;
  
  final ProductNameMasterController _productController = ProductNameMasterController();
  final SubProductMasterController _controller = SubProductMasterController();
  
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _subProducts = [];
  
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _subProductNameController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _productController.getAllProducts();
      if (mounted) {
        setState(() {
          _products = products;
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching products: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchSubProducts(String productId) async {
    setState(() => _isLoading = true);
    try {
      final subProducts = await _controller.getAllSubProducts(productId);
      if (mounted) {
        setState(() {
          _subProducts = subProducts;
          if (_editingId == null) {
            _selectedSubProduct = null;
          }
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching sub products: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _saveSubProduct() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedProduct == null) {
      AppSnackbar.showError(context, 'Please select a product');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final subProductData = {
        'id': _editingId,
        'name': _subProductNameController.text.trim(),
        'product_id': _selectedProduct!['id'].toString(),
      };
      
      final res = await _controller.saveSubProduct(context, subProductData);
      if (res!["status"] == 200 && mounted) {
        AppSnackbar.showSuccess(context, _editingId != null ? 'Sub Product edited successfully!' : 'Sub Product added successfully!');
        _clearForm();
        await _fetchSubProducts(_selectedProduct!['id'].toString());
      } else if (mounted) {
        AppSnackbar.showError(context, 'Failed to save sub product: ${res["message"] ?? "Unknown error"}');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error saving sub product: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _editSubProduct(Map<String, dynamic> subProduct) async {
    setState(() {
      _editingId = subProduct['id'].toString();
      _subProductNameController.text = subProduct['name'] ?? '';
      try {
        _selectedProduct = _products.firstWhere((product) => product['id'] == subProduct['product_id']);
      } catch (e) {
        _selectedProduct = null;
      }
      _selectedSubProduct = subProduct;
      
      if (_selectedProduct != null) {
        _fetchSubProducts(_selectedProduct!['id'].toString());
      }
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _subProductNameController.clear();
      _selectedProduct = null;
      _selectedSubProduct = null;
      _subProducts = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sub Product Master')),
      body: _isLoading && _products.isEmpty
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
                            Text('Select Product', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Product",
                              hintText: 'Select Product Name',
                              value: _selectedProduct?['title'],
                              items: _products.map((p) => DropdownMenuItem(value: p['title'] as String, child: Text(p['title'] as String))).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _subProductNameController.clear();
                                    _selectedProduct = _products.firstWhere((p) => p['title'] == value);
                                    _selectedSubProduct = null;
                                  });
                                  _fetchSubProducts(_selectedProduct!['id'].toString());
                                }
                              },
                            ),
                            
                            const SizedBox(height: AppSpacing.s24),
                            Text('Select Sub Product to Edit', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            
                            AppDropdown<String>(
                              label: "Sub Product",
                              hintText: _selectedProduct == null ? 'Select Product First' : 'Select Sub Product',
                              value: _selectedSubProduct?['name'],
                              items: _selectedProduct == null 
                                ? [] 
                                : _subProducts.map((sp) => DropdownMenuItem(value: sp['name'] as String, child: Text(sp['name'] as String))).toList(),
                              onChanged: _selectedProduct == null ? null : (value) {
                                if (value != null) {
                                  final sp = _subProducts.firstWhere((sp) => sp['name'] == value);
                                  _editSubProduct(sp);
                                }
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
                              Text(_editingId == null ? 'Add New Sub Product' : 'Edit Sub Product', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Sub Product Name*',
                                controller: _subProductNameController,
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
                                      label: _editingId == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _saveSubProduct,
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
