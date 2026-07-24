import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/karat_master_controller.dart';

class KaratMasterPage extends StatefulWidget {
  const KaratMasterPage({super.key});

  @override
  State<KaratMasterPage> createState() => _KaratMasterPageState();
}

class _KaratMasterPageState extends State<KaratMasterPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final KaratMasterController _controller = KaratMasterController();

  List<Map<String, dynamic>> karatList = [];
  String? selectedKarat;
  int? selectedKaratId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchKarats();
  }

  Future<void> fetchKarats() async {
    setState(() => _isLoading = true);
    try {
      final data = await _controller.getKarats(context);
      if (data != null) {
        setState(() {
          karatList = List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching karats: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onKaratSelected(String? karatTitle) {
    setState(() {
      selectedKarat = karatTitle;
      if (karatTitle != null) {
        final selectedKaratData = karatList.firstWhere((k) => k['title'] == karatTitle, orElse: () => {'id': null});
        selectedKaratId = selectedKaratData['id'];
        _titleController.text = selectedKaratData['title'] ?? '';
      } else {
        selectedKaratId = null;
        _titleController.clear();
      }
    });
  }

  void _clearForm() {
    setState(() {
      selectedKarat = null;
      selectedKaratId = null;
      _titleController.clear();
    });
  }

  Future<void> _addEditKarat() async {
    if (!_formKey.currentState!.validate()) return;
    
    final bool isAdding = selectedKaratId == null;
    setState(() => _isSubmitting = true);

    try {
      bool success = await _controller.addEditKarat(context, _titleController.text.trim(), id: selectedKaratId);
      if (success && mounted) {
        _clearForm();
        await fetchKarats();
        if (mounted) AppSnackbar.showSuccess(context, isAdding ? 'Karat added successfully' : 'Karat updated successfully');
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
      appBar: AppBar(title: const Text('Karat Master')),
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
                            Text('Select Karat', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "Karat",
                              hintText: 'Select Karat',
                              value: selectedKarat,
                              items: karatList.map((e) => DropdownMenuItem(value: e["title"].toString(), child: Text(e["title"].toString()))).toList(),
                              onChanged: _onKaratSelected,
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
                              Text(selectedKaratId == null ? 'Add New Karat' : 'Edit Karat', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'Enter Karat*',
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
                                      label: selectedKaratId == null ? 'Add' : 'Update',
                                      isLoading: _isSubmitting,
                                      onPressed: _addEditKarat,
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
