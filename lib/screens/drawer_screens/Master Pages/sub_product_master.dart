import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:bhagwatiadmin/utils/custom_fields.dart';
import 'package:bhagwatiadmin/controller/master_pages_controllers/product_name_master_controller.dart';
import 'package:bhagwatiadmin/controller/master_pages_controllers/sub_product_master_controller.dart';
import '../../../utils/custom_button.dart';

/// Theme Colors used for consistency
const Color buttonscolor = Color(0xFF3B2F2F); // Rich dark brown

/// A StatefulWidget that represents the Sub-Product Master page.
/// 
/// This widget provides an interface for managing sub-products in the application.
/// It allows users to create, view, update, and delete sub-products that are
/// associated with main product entries.
class SubProductMaster extends StatefulWidget {
  /// The route name for navigation purposes.
  static const String routeName = '/sub-product-master';

  /// Creates a new instance of [SubProductMaster].
  /// 
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const SubProductMaster({super.key});

  @override
  _SubProductMasterState createState() => _SubProductMasterState();
}

/// The state class for the [SubProductMaster] widget.
/// 
/// This class manages the state and business logic for the Sub-Product Master page,
/// including:
/// - Managing a list of sub-products and their associated main products
/// - Handling form submission for adding/editing sub-products
/// - Managing the UI state and user interactions
class _SubProductMasterState extends State<SubProductMaster> {
  final _formKey = GlobalKey<FormState>();
  final _subProductNameController = TextEditingController();
  final _subProductDisabledController = TextEditingController(text: 'Select Product Name'); // Disabled text box controller
  Map<String, dynamic>? _selectedProduct;
  Map<String, dynamic>? _selectedSubProduct; // For sub product dropdown
  String? _editingId;
  final ProductNameMasterController _productController = ProductNameMasterController();
  final SubProductMasterController _controller = SubProductMasterController();
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _subProducts = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _subProductNameController.dispose();
    _subProductDisabledController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    final products = await _productController.getAllProducts();
    setState(() {
      _products = products;
    });
  }

  Future<void> _fetchSubProducts(String productId) async {
    final subProducts = await _controller.getAllSubProducts(productId);
    setState(() {
      _subProducts = subProducts;
      if (_editingId == null) {
        _selectedSubProduct = null; // Reset only if not editing
      }
    });
  }

  void _saveSubProduct() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProduct == null) {
        const CustomFields().showSnackbar(context, 'Please select a product');
        return;
      }

      final subProductData = {
        'id': _editingId,
        'name': _subProductNameController.text.trim(),
        'product_id': _selectedProduct!['id'].toString(),
      };
      print(subProductData);
      final res = await _controller.saveSubProduct(context, subProductData);
      if (res!["status"] == 200) {
        const CustomFields().showSnackbar(
          context,
          _editingId != null
              ? 'Sub Product Edited successfully!'
              : 'Sub Product added successfully!',
        );
        _clearForm();
        _fetchSubProducts(_selectedProduct!['id'].toString());
      } else {
        const CustomFields().showSnackbar(context,
            'Failed to save sub product: ${res["message"] ?? "Unknown error"}');
      }
    }
  }

  void _editSubProduct(Map<String, dynamic> subProduct) async {
    setState(() {
      _editingId = subProduct['id'].toString();
      _subProductNameController.text = subProduct['name'] ?? '';
      _selectedProduct = _products.firstWhere(
            (product) => product['id'] == subProduct['product_id'],
      );
      _selectedSubProduct = subProduct; // Set selected sub product before fetch
      if (_selectedProduct != null) {
        _fetchSubProducts(_selectedProduct!['id'].toString());
      }
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _subProductNameController.clear();
      _selectedProduct = null; // Reset product dropdown to "Select Product Name"
      _selectedSubProduct = null; // Reset sub product to disabled text box state
      _subProductDisabledController.text = 'Select Product Name'; // Reset disabled text box
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        title: Text(
          'Sub Product Master',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: themecolors().primaryColor,
        iconTheme: IconThemeData(color: themecolors().accentColor),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const isWeb = kIsWeb;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Card(
                    color: themecolors().primaryColor,
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Select Product Name',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: themecolors().accentColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const CustomFields().buildDropdown(
                              'Product*',
                              _products
                                  .map((p) => p['title'] as String)
                                  .toList(),
                              _selectedProduct?['title'] ??
                                  'Select Product Name',
                                  (value) {
                                setState(() {
                                  _subProductNameController.clear();
                                  _selectedProduct = _products.firstWhere(
                                        (product) => product['title'] == value,
                                  );
                                  _fetchSubProducts(
                                      _selectedProduct!['id'].toString());
                                  _selectedSubProduct = null; // Reset sub product on product change
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Select Sub Product Name to Edit',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: themecolors().accentColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_selectedProduct == null)
                              const CustomFields().buildTextField(
                                label: 'Sub Product Name',
                                controller: _subProductDisabledController,
                                enabled: false,
                              )
                            else
                              const CustomFields().buildDropdown(
                                'Sub Products Name',
                                _subProducts
                                    .map((sp) => sp['name'] as String)
                                    .toList(),
                                _selectedSubProduct?['name'] ??
                                    'Select Sub Product Name',
                                    (value) {
                                  setState(() {
                                    _selectedSubProduct = _subProducts.firstWhere(
                                          (sp) => sp['name'] == value,
                                    );
                                    if (_selectedSubProduct != null) {
                                      _editSubProduct(_selectedSubProduct!);
                                    }
                                  });
                                },
                              ),
                            const Divider(thickness: 1, height: 20),
                            const SizedBox(height: 10),
                            const CustomFields().buildTextField(
                              label: 'Sub Product Name*',
                              controller: _subProductNameController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a sub product name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            if (!isWeb) ...[
                              CustomButton(
                                text: _editingId != null ? 'Edit' : 'Save',
                                onPressed: _saveSubProduct,
                                fontSize: 16.00,
                              ),
                              const SizedBox(height: 10),
                              CustomButton(
                                text: 'Clear',
                                onPressed: _clearForm,
                                fontSize: 16.00,
                              ),
                            ],
                            if (isWeb) ...[
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: CustomButton(
                                      text: _editingId != null
                                          ? 'Edit'
                                          : 'Save',
                                      onPressed: _saveSubProduct,
                                      fontSize: 16.00,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Clear',
                                      onPressed: _clearForm,
                                      fontSize: 16.00,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}