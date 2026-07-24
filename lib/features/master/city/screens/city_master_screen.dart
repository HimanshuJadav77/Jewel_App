import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/forms/app_dropdown.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/city_master_controller.dart';

class CityMasterPage extends StatefulWidget {
  const CityMasterPage({super.key});

  @override
  State<CityMasterPage> createState() => _CityMasterPageState();
}

class _CityMasterPageState extends State<CityMasterPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final CityMasterController _controller = CityMasterController();

  List<Map<String, dynamic>> stateListMap = [];
  List<Map<String, dynamic>> cityList = [];
  String? state;
  int? selectedStateId;
  String? selectedCity;
  int? selectedCityId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchStates();
  }

  Future<void> fetchStates() async {
    setState(() => _isLoading = true);
    try {
      final data = await _controller.getStates(context);
      if (data != null) {
        setState(() => stateListMap = List<Map<String, dynamic>>.from(data));
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching states: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    setState(() => _isLoading = true);
    try {
      final data = await _controller.getCitiesByStateId(stateId, context);
      if (data != null) {
        setState(() => cityList = List<Map<String, dynamic>>.from(data));
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching cities: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onStateSelected(String? stateName) {
    setState(() {
      state = stateName;
      if (stateName != null) {
        selectedStateId = stateListMap.firstWhere((e) => e['name'] == stateName, orElse: () => {'id': null})['id'];
        if (selectedStateId != null) {
          fetchCitiesFromState(selectedStateId!);
        }
        selectedCity = null;
        selectedCityId = null;
        _titleController.clear();
      } else {
        selectedStateId = null;
        cityList = [];
        selectedCity = null;
        selectedCityId = null;
        _titleController.clear();
      }
    });
  }

  void _onCitySelected(String? cityName) {
    setState(() {
      selectedCity = cityName;
      if (cityName != null && cityList.isNotEmpty) {
        final selectedCityData = cityList.firstWhere((city) => city['name'] == cityName, orElse: () => {});
        if (selectedCityData.isNotEmpty) {
          selectedCityId = selectedCityData['id'];
          _titleController.text = selectedCityData['name'] ?? '';
        }
      } else {
        selectedCityId = null;
        _titleController.clear();
      }
    });
  }

  void _clearForm() {
    setState(() {
      state = null;
      selectedStateId = null;
      selectedCity = null;
      selectedCityId = null;
      cityList = [];
      _titleController.clear();
    });
  }

  Future<void> _addCity() async {
    if (!_formKey.currentState!.validate() || selectedStateId == null) {
      AppSnackbar.showError(context, 'Please select a state and enter city name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final tempStateId = selectedStateId;
      bool success = await _controller.addCity(context, _titleController.text.trim(), selectedStateId!);
      if (success && mounted) {
        _clearForm();
        if (tempStateId != null) await fetchCitiesFromState(tempStateId);
        if (mounted) AppSnackbar.showSuccess(context, 'City added successfully');
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updateCity() async {
    if (!_formKey.currentState!.validate() || selectedStateId == null || selectedCityId == null) {
      AppSnackbar.showError(context, 'Please select a state, city, and enter city name.');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final tempStateId = selectedStateId;
      bool success = await _controller.updateCity(context, selectedCityId!, _titleController.text.trim(), selectedStateId!);
      if (success && mounted) {
        _clearForm();
        if (tempStateId != null) await fetchCitiesFromState(tempStateId);
        if (mounted) AppSnackbar.showSuccess(context, 'City updated successfully');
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
      appBar: AppBar(title: const Text('City Master')),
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
                            Text('Select State', style: AppTypography.title),
                            const SizedBox(height: AppSpacing.s16),
                            AppDropdown<String>(
                              label: "State",
                              hintText: 'Select State',
                              value: state,
                              items: stateListMap.map((e) => DropdownMenuItem(value: e["name"].toString(), child: Text(e["name"].toString()))).toList(),
                              onChanged: _onStateSelected,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),

                      if (selectedStateId != null) ...[
                        AppCard(
                          padding: AppSpacing.p24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Select City', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s16),
                              AppDropdown<String>(
                                label: "City",
                                hintText: 'Select City',
                                value: selectedCity,
                                items: cityList.map((e) => DropdownMenuItem(value: e['name'].toString(), child: Text(e['name'].toString()))).toList(),
                                onChanged: _onCitySelected,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s24),
                      ],

                      AppCard(
                        padding: AppSpacing.p24,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(selectedCityId == null ? 'Add New City' : 'Edit City', style: AppTypography.title),
                              const SizedBox(height: AppSpacing.s24),
                              AppTextField(
                                label: 'City Name*',
                                controller: _titleController,
                                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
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
                                  if (selectedStateId != null && selectedCityId == null)
                                    Expanded(
                                      child: AppButton(
                                        label: 'Add',
                                        isLoading: _isSubmitting,
                                        onPressed: _addCity,
                                      ),
                                    )
                                  else if (selectedCityId != null)
                                    Expanded(
                                      child: AppButton(
                                        label: 'Update',
                                        isLoading: _isSubmitting,
                                        onPressed: _updateCity,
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
