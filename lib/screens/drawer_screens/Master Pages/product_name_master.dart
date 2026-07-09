import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:bhagwatiadmin/utils/custom_fields.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/controller/master_pages_controllers/product_name_master_controller.dart';
import '../../../utils/custom_button.dart';

/// Theme Colors used for consistency
const Color buttonscolor = Color(0xFF3B2F2F); // Rich dark brown
const Color accentColor = Color(0xFFF4C07A); // Gold-like color

/// A StatefulWidget that represents the Product Name Master page.
///
/// This widget provides an interface for managing product names and their details
/// in the application. It allows users to add, view, edit, and delete product
/// information including images, descriptions, prices, and other attributes.
class ProductNameMaster extends StatefulWidget {
  /// The route name for navigation purposes.
  static const String routeName = '/product-name-master';

  /// Creates a new instance of [ProductNameMaster].
  ///
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const ProductNameMaster({super.key});

  @override
  _ProductNameMasterState createState() => _ProductNameMasterState();
}

/// The state class for the [ProductNameMaster] widget.
///
/// This class manages the state and business logic for the Product Name Master page,
/// including:
/// - Managing form inputs for product details
/// - Handling image selection and uploads
/// - Managing product data and UI state
/// - Handling form validation and submission
class _ProductNameMasterState extends State<ProductNameMaster> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _makingChargesController = TextEditingController();
  String? _editingId;
  Map<String, dynamic>? _selectedProduct; // For product dropdown
  XFile? selectedImage;
  final ProductNameMasterController _controller = ProductNameMasterController();
  List<Map<String, dynamic>> _products = [];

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
    final products = await _controller.getAllProducts();
    setState(() {
      _products = products;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      selectedImage = pickedFile;
    });
  }

  void _removeImage() {
    setState(() {
      selectedImage = null;
    });
  }

  void _populateForm(Map<String, dynamic> product) async {
    final details =
    await _controller.getProductDetail(product['id'].toString());
    setState(() {
      _editingId = product['id'].toString();
      _titleController.text = details['title'] ?? '';
      _descriptionController.text = details['description'] ?? '';
      _makingChargesController.text = (details['making_charges'] ?? '').toString();
      selectedImage = null; // Image not pre-filled for simplicity
    });
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      final productData = {
        'id': _editingId,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'making_charges': _makingChargesController.text.trim(),
      };

      final res =
      await _controller.saveProduct(context, productData, selectedImage);
      if (res["status"] == 200) {
        const CustomFields().showSnackbar(
          context,
          _editingId != null
              ? 'Product Edited successfully!'
              : 'Product added successfully!',
        );
        _clearForm();
        _fetchProducts(); // Refresh product list for dropdown
      } else {
        const CustomFields().showSnackbar(context,
            'Failed to save product: ${res["message"] ?? "Unknown error"}');
      }
    }
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _titleController.clear();
      _descriptionController.clear();
      _makingChargesController.clear();
      _selectedProduct = null; // Reset product dropdown to initial state
      selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        title: Text(
          'Product Master',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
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
                            if (!isWeb) ...[
                              Text(
                                'Select Product Name to Edit',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.00,
                                  fontWeight: FontWeight.bold,
                                  color: themecolors().accentColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const CustomFields().buildDropdown(
                                'Products Name*',
                                _products
                                    .map((p) => p['title'] as String)
                                    .toList(),
                                _selectedProduct?['title'] ??
                                    'Select Product Name',
                                    (value) {
                                  setState(() {
                                    _selectedProduct = _products.firstWhere(
                                          (product) => product['title'] == value,
                                      orElse: () => _products[0],
                                    );
                                    _populateForm(_selectedProduct!);
                                  });
                                },
                              ),
                              const Divider(thickness: 1, height: 20),
                              const SizedBox(height: 10),
                              const CustomFields().buildTextField(
                                label: 'Product Name*',
                                controller: _titleController,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter a title';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              const CustomFields().buildTextField(
                                label: 'Description*',
                                controller: _descriptionController,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter a description';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              const CustomFields().buildTextField(
                                label: 'Making Charges*',
                                controller: _makingChargesController,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter making charges';
                                  }
                                  if (double.tryParse(value) == null) {
                                    return 'Please enter a valid number';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (isWeb) ...[
                              Text(
                                'Select Product Name to Edit',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.00,
                                  fontWeight: FontWeight.bold,
                                  color: themecolors().accentColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const CustomFields().buildDropdown(
                                'Products Name*',
                                _products
                                    .map((p) => p['title'] as String)
                                    .toList(),
                                _selectedProduct?['title'] ??
                                    'Select Product Name',
                                    (value) {
                                  setState(() {
                                    _selectedProduct = _products.firstWhere(
                                          (product) => product['title'] == value,
                                      orElse: () => _products[0],
                                    );
                                    _populateForm(_selectedProduct!);
                                  });
                                },
                              ),
                              const Divider(thickness: 1, height: 20),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: const CustomFields().buildTextField(
                                      label: 'Product Name*',
                                      controller: _titleController,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter a title';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: const CustomFields().buildTextField(
                                      label: 'Description*',
                                      controller: _descriptionController,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter a description';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: const CustomFields().buildTextField(
                                      label: 'Making Charges*',
                                      controller: _makingChargesController,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Please enter making charges';
                                        }
                                        if (double.tryParse(value) == null) {
                                          return 'Please enter a valid number';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child:CustomButton(
                                      text: selectedImage == null
                                          ? 'Select Image'
                                          : 'Change Image',
                                      onPressed: _pickImage,
                                      fontSize: 16.00,
                                    ),
                                  )
                                ],
                              ),

                              const SizedBox(height: 10),
                            ],

                            if (selectedImage != null)
                              Padding(
                                padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                                child: Chip(
                                  label: Text(
                                    selectedImage!.name,
                                    style: GoogleFonts.poppins(
                                      color: Colors.black,
                                    ),
                                  ),
                                  backgroundColor: themecolors()
                                      .accentColor
                                      .withValues(alpha: 0.2),
                                  deleteIcon: Icon(
                                    Icons.close,
                                    color: themecolors().accentColor,
                                    size: 18,
                                  ),
                                  onDeleted: _removeImage,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                        color: themecolors()
                                            .accentColor
                                            .withValues(alpha: 0.3)),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 16),
                            if (!isWeb) ...[
                              CustomButton(
                                text: _editingId != null ? 'Edit' : 'Save',
                                onPressed: _saveProduct,
                                fontSize: 16.00,
                              ),
                              const SizedBox(height: 10),
                              CustomButton(
                                text: 'Clear',
                                onPressed: _clearForm,
                                fontSize: 16.00
                                ,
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
                                      onPressed: _saveProduct,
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