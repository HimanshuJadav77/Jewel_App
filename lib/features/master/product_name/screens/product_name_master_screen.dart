import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/product_name_master_controller.dart';

class ProductNameMaster extends StatefulWidget {
  static const String routeName = '/product-name-master';

  const ProductNameMaster({super.key});

  @override
  State<ProductNameMaster> createState() => _ProductNameMasterState();
}

class _ProductNameMasterState extends State<ProductNameMaster> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _makingChargesController = TextEditingController();
  String? _editingId;
  Map<String, dynamic>? _selectedProduct;
  XFile? selectedImage;
  final ProductNameMasterController _controller = ProductNameMasterController();
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _makingChargesController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _controller.getAllProducts();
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        selectedImage = pickedFile;
      });
    }
  }

  void _removeImage() {
    setState(() {
      selectedImage = null;
    });
  }

  void _populateForm(Map<String, dynamic> product) async {
    setState(() => _isLoading = true);
    try {
      final details = await _controller.getProductDetail(product['id'].toString());
      if (mounted) {
        setState(() {
          _editingId = product['id'].toString();
          _titleController.text = details['title'] ?? '';
          _descriptionController.text = details['description'] ?? '';
          _makingChargesController.text = (details['making_charges'] ?? '').toString();
          selectedImage = null;
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching product details: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final productData = {
        'id': _editingId,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'making_charges': _makingChargesController.text.trim(),
      };

      final res = await _controller.saveProduct(context, productData, selectedImage);
      if (res["status"] == 200 && mounted) {
        AppSnackbar.showSuccess(context, _editingId != null ? 'Product edited successfully!' : 'Product added successfully!');
        _clearForm();
        await _fetchProducts();
      } else if (mounted) {
        AppSnackbar.showError(context, 'Failed to save product: ${res["message"] ?? "Unknown error"}');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error saving product: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _titleController.clear();
      _descriptionController.clear();
      _makingChargesController.clear();
      _selectedProduct = null;
      selectedImage = null;
    });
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
      appBar: AppBar(title: const Text('Product Name Master')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.p24,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        padding: AppSpacing.p24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Select Product Name to Edit', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Product Name",
                              hintText: 'Select Product Name',
                              value: _selectedProduct?['title'],
                              items: _products.map((p) => DropdownMenuItem(value: p['title'] as String, child: Text(p['title'] as String))).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  final product = _products.firstWhere((p) => p['title'] == value);
                                  setState(() => _selectedProduct = product);
                                  _populateForm(product);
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
                              Text(_editingId == null ? 'Add New Product' : 'Edit Product', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              
                              _buildResponsiveRow([
                                AppTextField(
                                  label: 'Product Name*',
                                  controller: _titleController,
                                  validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
                                ),
                                AppTextField(
                                  label: 'Making Charges*',
                                  controller: _makingChargesController,
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) return 'Required';
                                    if (double.tryParse(value) == null) return 'Must be a number';
                                    return null;
                                  },
                                ),
                              ], isMobile),
                              
                              _buildResponsiveRow([
                                AppTextField(
                                  label: 'Description*',
                                  controller: _descriptionController,
                                  validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
                                ),
                              ], isMobile),

                              const SizedBox(height: AppSpacing.s8),
                              
                              if (selectedImage == null)
                                AppButton.secondary(
                                  label: 'Select Image',
                                  icon: Icons.image_rounded,
                                  isFullWidth: true,
                                  onPressed: _pickImage,
                                )
                              else
                                Container(
                                  padding: AppSpacing.p12,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.divider),
                                    borderRadius: BorderRadius.circular(AppRadius.r8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.image_rounded, color: AppColors.primary),
                                      const SizedBox(width: AppSpacing.s12),
                                      Expanded(
                                        child: Text(
                                          selectedImage!.name,
                                          style: AppTypography.bodySmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      AppIconButton(
                                        icon: Icons.close_rounded,
                                        type: AppIconButtonType.ghost,
                                        onPressed: _removeImage,
                                      ),
                                    ],
                                  ),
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
                                      onPressed: _saveProduct,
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
