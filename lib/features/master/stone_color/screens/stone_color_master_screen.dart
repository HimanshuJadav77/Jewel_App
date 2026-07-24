import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/models/stone_color_model.dart';
import '../controllers/stone_color_master_controller.dart';
import '../../design/controllers/design_master_controller.dart';

class StoneColorPage extends StatefulWidget {
  const StoneColorPage({super.key});

  @override
  State<StoneColorPage> createState() => _StoneColorPageState();
}

class _StoneColorPageState extends State<StoneColorPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final StoneColorMasterController _controller = StoneColorMasterController();

  List<StoneColor> _stoneColors = [];
  StoneColor? _selectedStoneColor;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> stoneMap = {};
  String? stoneSelected;

  @override
  void initState() {
    super.initState();
    _loadStoneColors();
  }

  Future<void> _loadStoneColors() async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? result = await DesignMasterController().getStoneColors(context);
      if (result != null && result.isNotEmpty) {
        setState(() {
          stoneMap = {
            for (var item in result)
              if (item['name'] != null && item['id'] is int)
                item['name'].toString(): item['id'] as int
          };
          _stoneColors = result
              .where((item) => item['id'] is int && item['name'] != null)
              .map((item) => StoneColor(
                    id: item['id'] as int,
                    title: item['name'].toString(),
                  ))
              .toList();
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error loading stone colors: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onStoneColorSelected(String? title) {
    setState(() {
      stoneSelected = title;
      if (title != null) {
        final selectedId = stoneMap[title];
        final matches = _stoneColors.where((e) => e.id == selectedId);
        _selectedStoneColor = matches.isNotEmpty ? matches.first : null;
        _titleController.text = _selectedStoneColor?.title ?? '';
      } else {
        _clearForm();
      }
    });
  }

  void _clearForm() {
    setState(() {
      _selectedStoneColor = null;
      _titleController.clear();
      stoneSelected = null;
    });
  }

  Future<void> _addStoneColor() async {
    if (!_formKey.currentState!.validate() || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please enter a stone color name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.addStoneColor(context, _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadStoneColors();
        if (mounted) AppSnackbar.showSuccess(context, 'Stone color added successfully');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updateStoneColor() async {
    if (!_formKey.currentState!.validate() || _selectedStoneColor == null || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please select a stone color and enter a new name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.updateStoneColor(context, _selectedStoneColor!.id.toString(), _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadStoneColors();
        if (mounted) AppSnackbar.showSuccess(context, 'Stone color updated successfully');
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
      appBar: AppBar(title: const Text('Stone Color Master')),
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
                            Text('Select Stone Color', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Stone Color",
                              hintText: 'Select Stone Color',
                              value: stoneSelected,
                              items: stoneMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: _onStoneColorSelected,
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
                              Text(_selectedStoneColor == null ? 'Add New Stone Color' : 'Edit Stone Color', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Stone Color Name*',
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
                                      label: _selectedStoneColor == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _selectedStoneColor == null ? _addStoneColor : _updateStoneColor,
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
