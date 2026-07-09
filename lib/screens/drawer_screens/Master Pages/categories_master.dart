import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../../controller/master_pages_controllers/categories_master_controller.dart';
import '../../../models/categorise_model.dart';
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/custom_button.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Import to check for web

/// A StatefulWidget that represents the Category Master page.
class CategoryMasterPage extends StatefulWidget {
  const CategoryMasterPage({super.key});

  @override
  State<CategoryMasterPage> createState() => _CategoryMasterPageState();
}

/// The state class for the [CategoryMasterPage] widget.
class _CategoryMasterPageState extends State<CategoryMasterPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final CategoryMasterController _controller = CategoryMasterController();

  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> categoryMap = {};
  String selectedCategoryDropdown = 'Select Category';

  XFile? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      List<Category>? result = await _controller.getCategories(context);
      if (result != null && result.isNotEmpty) {
        setState(() {
          _categories = result;
          categoryMap = {
            for (var item in _categories)
              if (item.title != null && item.id != null)
                item.title!: item.id!
          };
          selectedCategoryDropdown = 'Select Category';
        });
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading categories: $e\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading categories.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onCategorySelected(Category? category) {
    setState(() {
      _selectedCategory = category;
      _titleController.text = category?.title ?? '';
      _descriptionController.text = category?.description ?? '';
      selectedCategoryDropdown = category?.title ?? 'Select Category';
      _imageFile = null;
    });
  }

  void _clearForm() {
    setState(() {
      _selectedCategory = null;
      _titleController.clear();
      _descriptionController.clear();
      selectedCategoryDropdown = 'Select Category';
      _imageFile = null;
    });
  }

  // A helper function to trigger the image picker
  Future<void> _pickImage({bool fromCamera = false}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
  }

  // Your custom dialog for mobile
  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Select Image Source",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text("Camera", style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(fromCamera: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: Text("Files", style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addCategory() async {
    if (!_formKey.currentState!.validate()) return;
    if (_titleController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a category title.')),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();
      bool success = await _controller.addCategory(context, title, description, _imageFile);

      if (success && mounted) {
        _clearForm();
        await _loadCategories();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Category added successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _updateCategory() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null || _titleController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category and enter a title to edit.')),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();
      bool success = await _controller.updateCategory(
        context,
        _selectedCategory!.id.toString(),
        title,
        description,
        _imageFile,
      );

      if (success && mounted) {
        _clearForm();
        await _loadCategories();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Category edited successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = themecolors();
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Category Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: isMobile ? 18.0 : 20.0,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12.0 : 24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  color: colors.primaryColor.withValues(alpha: 0.8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Category',
                          style: GoogleFonts.poppins(
                            color: colors.accentColor,
                            fontWeight: FontWeight.w500,
                            fontSize: isMobile ? 16.00 : 18.00,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const CustomFields().buildDropdown(
                          "Category*",
                          categoryMap.keys.toList(),
                          selectedCategoryDropdown,
                              (val) {
                            setState(() {
                              selectedCategoryDropdown = val!;
                              if (val != 'Select Category') {
                                final selectedId = categoryMap[val];
                                Category? foundCategory;
                                for (var category in _categories) {
                                  if (category.id == selectedId) {
                                    foundCategory = category;
                                    break;
                                  }
                                }
                                _onCategorySelected(foundCategory);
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
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedCategory == null
                                ? 'Add New Category'
                                : 'Edit Category',
                            style: GoogleFonts.poppins(
                              color: colors.accentColor,
                              fontWeight: FontWeight.w500,
                              fontSize: isMobile ? 16.0 : 18.0,
                            ),
                          ),
                          const SizedBox(height: 20),

                          TextFormField(
                            controller: _titleController,
                            decoration: InputDecoration(
                              labelText: 'Category Title*',
                              labelStyle: TextStyle(color: colors.accentColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(color: colors.accentColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(color: colors.accentColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(
                                  color: colors.accentColor,
                                  width: 2.0,
                                ),
                              ),
                              filled: true,
                              fillColor: colors.backgroundColor.withValues(alpha: 0.5),
                            ),
                            style: TextStyle(
                              color: colors.textColor,
                              fontSize: isMobile ? 14.0 : 16.0,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a category title';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: 'Description',
                              labelStyle: TextStyle(color: colors.accentColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(color: colors.accentColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(color: colors.accentColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: BorderSide(
                                  color: colors.accentColor,
                                  width: 2.0,
                                ),
                              ),
                              filled: true,
                              fillColor: colors.backgroundColor.withValues(alpha: 0.5),
                            ),
                            style: TextStyle(
                              color: colors.textColor,
                              fontSize: isMobile ? 14.0 : 16.0,
                            ),
                          ),

                          const SizedBox(height: 5),

                          SizedBox(
                            height: 50,
                            width: double.infinity,
                            child: _imageFile == null
                                ? Center(
                              child: CustomButton(
                                text: 'Browse',
                                onPressed: () {
                                  if (kIsWeb) {
                                    _pickImage();
                                  } else {
                                    _showImageSourceDialog();
                                  }
                                },
                                fontSize: isMobile ? 14.0 : 16.0,
                              ),
                            )
                                : SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Center(
                                                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Image selected: ${_imageFile!.name}',
                                      style: GoogleFonts.poppins(
                                        color: colors.textColor,
                                        fontSize: isMobile ? 14.0 : 16.0,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.cancel, color: Colors.red),
                                      onPressed: () {
                                        setState(() {
                                          _imageFile = null;
                                        });
                                      },
                                    ),
                                  ],
                                                                ),
                                                              ),
                                ),
                          ),
                          const SizedBox(height: 5),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'Clear',
                                  onPressed: _clearForm,
                                  fontSize: isMobile ? 14.0 : 16.0,
                                ),
                              ),
                              const SizedBox(width: 16),
                              if (_selectedCategory == null)
                                Expanded(
                                  child: CustomButton(
                                    text: 'Add',
                                    onPressed: _isSubmitting ? (){} : _addCategory,
                                    fontSize: isMobile ? 14.0 : 16.0,
                                  ),
                                )
                              else
                                Expanded(
                                  child: CustomButton(
                                    text: 'Edit',
                                    onPressed: _isSubmitting ? (){} : _updateCategory,
                                    fontSize: isMobile ? 14.0 : 16.0,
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
        ),
      ),
    );
  }
}