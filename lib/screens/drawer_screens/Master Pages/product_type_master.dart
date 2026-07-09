import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../controller/master_pages_controllers/product_type_master_controller.dart';
import '../../../models/product_type_model.dart';
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/custom_button.dart'; // Added import for CustomButton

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
  Map<String, int> producttypemap = {};
  List<Map<String, dynamic>> producttypelist = [];
  String selectedProductTypeDropdown = 'Select Product Type';

  @override
  void initState() {
    super.initState();
    _loadProductTypes();
  }

  Future<void> _loadProductTypes() async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? dropdownResult =
      await LotFormController().getproducttype(context);
      if (dropdownResult != null) {
        setState(() {
          producttypelist = dropdownResult;
          producttypemap = {
            for (var item in producttypelist)
              item["title"].toString(): item["id"] as int
          };
          _productTypes = dropdownResult.map((item) => ProductType.fromMap(item)).toList();
        });
      } else {
        const CustomFields().showSnackbar(context, "Error fetching product types for dropdown");
      }
    } catch (e) {
      const CustomFields().showSnackbar(context, "Error loading product types");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    setState(() {
      _selectedProductType = null;
      _titleController.clear();
      selectedProductTypeDropdown = 'Select Product Type';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = themecolors();

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Product Type Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              color: colors.primaryColor.withValues(alpha: 0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Product Type',
                      style: GoogleFonts.poppins(
                        color: colors.accentColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const CustomFields().buildDropdown(
                      "Product Type*",
                      ['Select Product Type', ...producttypemap.keys],
                      selectedProductTypeDropdown,
                          (val) {
                        setState(() {
                          selectedProductTypeDropdown = val!;
                          if (val != 'Select Product Type') {
                            final selectedId = producttypemap[val];
                            _selectedProductType = _productTypes.firstWhere(
                                  (element) => element.id == selectedId,
                              orElse: () => _selectedProductType = null as ProductType,
                            );
                            _titleController.text = _selectedProductType?.title ?? '';
                          } else {
                            _clearForm();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              color: colors.primaryColor.withValues(alpha: 0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedProductType == null
                            ? 'Add New Product Type'
                            : 'Edit Product Type',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Product Type Name*',
                          labelStyle: TextStyle(color: colors.accentColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: colors.accentColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: colors.accentColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                              color: colors.accentColor,
                              width: 2.0,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 14.0,
                          ),
                          filled: true,
                          fillColor: colors.backgroundColor.withValues(alpha: 0.5),
                        ),
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 16,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a product type name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Clear',
                              onPressed: _clearForm,
                              fontSize: 16.0,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CustomButton(
                              text: _selectedProductType == null ? 'Add' : 'Edit',
                              onPressed: _selectedProductType == null
                                  ? _addProductType
                                  : _updateProductType,
                              fontSize: 16.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addProductType() async {
    if (!_formKey.currentState!.validate()) return;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a product type name to add.')),
      );
      return;
    }

    final title = _titleController.text.trim();
    bool success = await _controller.addProductType(context, title);

    if (success && mounted) {
      _clearForm();
      await _loadProductTypes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product type added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _updateProductType() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProductType == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product type from the dropdown to update and enter a new name.')),
      );
      return;
    }

    final title = _titleController.text.trim();
    bool success = await _controller.updateProductType(
      context,
      _selectedProductType!.id.toString(),
      title,
    );

    if (success && mounted) {
      _clearForm();
      await _loadProductTypes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product type updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }
}