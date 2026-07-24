import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../../../../core/widgets/dialogs/app_dialog.dart';
import 'package:bhagwatiadmin/models/categorise_model.dart';
import '../controllers/category_master_controller.dart';

class CategoryMasterPage extends StatefulWidget {
  const CategoryMasterPage({super.key});

  @override
  State<CategoryMasterPage> createState() => _CategoryMasterPageState();
}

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
  String? selectedCategoryDropdown;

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
              if (item.title != null && item.id != null) item.title!: item.id!
          };
          selectedCategoryDropdown = null;
        });
      }
    } catch (e) {
      debugPrint('Error loading categories: $e');
      if (mounted) AppSnackbar.showError(context, 'Error loading categories.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onCategorySelected(Category? category) {
    setState(() {
      _selectedCategory = category;
      _titleController.text = category?.title ?? '';
      _descriptionController.text = category?.description ?? '';
      selectedCategoryDropdown = category?.title;
      _imageFile = null;
    });
  }

  void _clearForm() {
    setState(() {
      _selectedCategory = null;
      _titleController.clear();
      _descriptionController.clear();
      selectedCategoryDropdown = null;
      _imageFile = null;
    });
  }

  Future<void> _pickImage({bool fromCamera = false}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (pickedFile != null) setState(() => _imageFile = pickedFile);
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Select Image Source", style: AppTypography.title),
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: Text("Camera", style: AppTypography.body),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(fromCamera: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder_rounded),
                title: Text("Files", style: AppTypography.body),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addCategory() async {
    if (!_formKey.currentState!.validate() || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please enter a category title.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.addCategory(context, _titleController.text.trim(), _descriptionController.text.trim(), _imageFile);
      if (success && mounted) {
        _clearForm();
        await _loadCategories();
        if (mounted) AppSnackbar.showSuccess(context, 'Category added successfully');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updateCategory() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please select a category and enter a title to edit.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.updateCategory(context, _selectedCategory!.id.toString(), _titleController.text.trim(), _descriptionController.text.trim(), _imageFile);
      if (success && mounted) {
        _clearForm();
        await _loadCategories();
        if (mounted) AppSnackbar.showSuccess(context, 'Category updated successfully');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Category Master')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.p24,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      AppCard(
                        padding: AppSpacing.p24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Select Category', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Category",
                              hintText: 'Select Category',
                              value: selectedCategoryDropdown,
                              items: categoryMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedCategoryDropdown = val;
                                  if (val != null) {
                                    final selectedId = categoryMap[val];
                                    final foundCategory = _categories.firstWhere((cat) => cat.id == selectedId);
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
                      const SizedBox(height: AppSpacing.s24),
                      AppCard(
                        padding: AppSpacing.p24,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_selectedCategory == null ? 'Add New Category' : 'Edit Category', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Category Title*',
                                controller: _titleController,
                                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              AppTextField(
                                label: 'Description',
                                controller: _descriptionController,
                                maxLines: 3,
                              ),
                              const SizedBox(height: AppSpacing.s24),
                              
                              if (_imageFile == null)
                                AppButton.secondary(
                                  label: 'Select Image',
                                  icon: Icons.image_rounded,
                                  isFullWidth: true,
                                  onPressed: kIsWeb ? _pickImage : _showImageSourceDialog,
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
                                          _imageFile!.name,
                                          style: AppTypography.bodySmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      AppIconButton(
                                        icon: Icons.close_rounded,
                                        type: AppIconButtonType.ghost,
                                        onPressed: () => setState(() => _imageFile = null),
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
                                      onPressed: _clearForm,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s16),
                                  Expanded(
                                    child: AppButton(
                                      label: _selectedCategory == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _selectedCategory == null ? _addCategory : _updateCategory,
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
