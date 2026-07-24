import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/models/polish_color_model.dart';
import '../controllers/polish_color_master_controller.dart';
import '../../design/controllers/design_master_controller.dart';

class PolishColorPage extends StatefulWidget {
  const PolishColorPage({super.key});

  @override
  State<PolishColorPage> createState() => _PolishColorPageState();
}

class _PolishColorPageState extends State<PolishColorPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final PolishColorMasterController _controller = PolishColorMasterController();

  List<PolishColor> _polishColors = [];
  PolishColor? _selectedPolishColor;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> polishcolormap = {};
  String? selectedPolishColorDropdown;

  @override
  void initState() {
    super.initState();
    _loadPolishColors();
  }

  Future<void> _loadPolishColors() async {
    setState(() => _isLoading = true);
    try {
      List<Map<String, dynamic>>? result = await DesignMasterController().getPolishColors(context);
      if (result != null && result.isNotEmpty) {
        setState(() {
          polishcolormap = {
            for (var item in result)
              if (item['name'] != null && item['id'] is int)
                item['name'].toString(): item['id'] as int
          };
          _polishColors = result
              .where((item) => item['id'] is int && item['name'] != null)
              .map((item) => PolishColor(
                    id: item['id'] as int,
                    title: item['name'].toString(),
                  ))
              .toList();
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error loading polish colors: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onPolishColorSelected(String? title) {
    setState(() {
      selectedPolishColorDropdown = title;
      if (title != null) {
        final selectedId = polishcolormap[title];
        final matches = _polishColors.where((e) => e.id == selectedId);
        _selectedPolishColor = matches.isNotEmpty ? matches.first : null;
        _titleController.text = _selectedPolishColor?.title ?? '';
      } else {
        _clearForm();
      }
    });
  }

  void _clearForm() {
    setState(() {
      _selectedPolishColor = null;
      _titleController.clear();
      selectedPolishColorDropdown = null;
    });
  }

  Future<void> _addPolishColor() async {
    if (!_formKey.currentState!.validate() || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please enter a polish color name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.addPolishColor(context, _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadPolishColors();
        if (mounted) AppSnackbar.showSuccess(context, 'Polish color added successfully');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updatePolishColor() async {
    if (!_formKey.currentState!.validate() || _selectedPolishColor == null || _titleController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please select a polish color and enter a new name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      bool success = await _controller.updatePolishColor(context, _selectedPolishColor!.id.toString(), _titleController.text.trim());
      if (success && mounted) {
        _clearForm();
        await _loadPolishColors();
        if (mounted) AppSnackbar.showSuccess(context, 'Polish color updated successfully');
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
      appBar: AppBar(title: const Text('Polish Color Master')),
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
                            Text('Select Polish Color', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Polish Color",
                              hintText: 'Select Polish Color',
                              value: selectedPolishColorDropdown,
                              items: polishcolormap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: _onPolishColorSelected,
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
                              Text(_selectedPolishColor == null ? 'Add New Polish Color' : 'Edit Polish Color', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Polish Color Name*',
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
                                      label: _selectedPolishColor == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _selectedPolishColor == null ? _addPolishColor : _updatePolishColor,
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
