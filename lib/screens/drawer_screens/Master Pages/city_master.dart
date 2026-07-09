import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/custom_button.dart';
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../controller/master_pages_controllers/city_master_controller.dart';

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
  String state = 'Select State';
  int? selectedStateId;
  String selectedCity = 'Select City';
  int? selectedCityId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchStates();
  }

  Future<void> fetchStates() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _controller.getStates(context);
      if (data != null) {
        setState(() {
          stateListMap = List<Map<String, dynamic>>.from(data);
        });
        debugPrint("Fetched States:");
        for (var s in stateListMap) {
          debugPrint("State ID: ${s['id']} - Name: ${s['name']}");
        }
      }
    } catch (e) {
      if (mounted) {
        const CustomFields().showSnackbar(context, "Error fetching states: $e");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _controller.getCitiesByStateId(stateId, context);
      if (data != null) {
        setState(() {
          cityList = List<Map<String, dynamic>>.from(data);
        });
        debugPrint("Cities for State ID $stateId:");
        for (var city in cityList) {
          debugPrint("City ID: ${city['id']} - Name: ${city['name']}");
        }
      }
    } catch (e) {
      if (mounted) {
        const CustomFields().showSnackbar(context, "Error fetching cities: $e");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onStateSelected(String? stateName) {
    setState(() {
      state = stateName!;
      if (stateName != 'Select State') {
        selectedStateId = stateListMap.firstWhere(
              (e) => e['name'] == stateName,
          orElse: () => {'id': null},
        )['id'];
        if (selectedStateId != null) {
          fetchCitiesFromState(selectedStateId!);
        }
        selectedCity = 'Select City';
        selectedCityId = null;
        _titleController.clear();
      } else {
        selectedStateId = null;
        cityList = [];
        selectedCity = 'Select City';
        selectedCityId = null;
        _titleController.clear();
      }
    });
  }

  void _onCitySelected(String? cityName) {
    setState(() {
      selectedCity = cityName!;
      if (cityName != 'Select City' && cityList.isNotEmpty) {
        final selectedCityData = cityList.firstWhere(
              (city) => city['name'] == cityName,
          orElse: () => {},
        );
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
      state = 'Select State';
      selectedStateId = null;
      selectedCity = 'Select City';
      selectedCityId = null;
      cityList = [];
      _titleController.clear();
    });
  }

  Future<void> _addCity() async {
    setState(() => _isSubmitting = true);

    try {
      final tempStateId = selectedStateId; // Store state ID before reset
      bool success = await _controller.addCity(
          context, _titleController.text.trim(), selectedStateId!);
      if (success && mounted) {
        _clearForm();
        if (tempStateId != null) {
          await fetchCitiesFromState(
              tempStateId); // Refresh cities for previous state
        }
        const CustomFields().showSnackbar(
          context,
          'City added successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        const CustomFields().showSnackbar(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _updateCity() async {
    setState(() => _isSubmitting = true);

    try {
      final tempStateId = selectedStateId; // Store state ID before reset
      bool success = await _controller.updateCity(context, selectedCityId!,
          _titleController.text.trim(), selectedStateId!);
      if (success && mounted) {
        _clearForm();
        if (tempStateId != null) {
          await fetchCitiesFromState(
              tempStateId); // Refresh cities for previous state
        }
        const CustomFields().showSnackbar(
          context,
          'City updated successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        const CustomFields().showSnackbar(context, e.toString());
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = themecolors();
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final verticalSpacing = MediaQuery.of(context).size.height * 0.02;
    final buttonWidth = isTablet ? 200.0 : 150.0;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'City Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 24 : 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // State Selection Section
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
                      'Select State',
                      style: GoogleFonts.poppins(
                        color: colors.accentColor,
                        fontWeight: FontWeight.w500,
                        fontSize: isTablet ? 20 : 18,
                      ),
                    ),
                    SizedBox(height: verticalSpacing),
                    const CustomFields().buildDropdown(
                      "State*",
                      [
                        'Select State',
                        ...stateListMap.map((e) => e["name"].toString())
                      ],
                      state,
                      _onStateSelected,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: verticalSpacing * 1.5),
            // City Selection Section (Visible only when state is selected)
            Visibility(
              visible: selectedStateId != null,
              child: Card(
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
                        'Select City',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 20 : 18,
                        ),
                      ),
                      SizedBox(height: verticalSpacing),
                      const CustomFields().buildDropdown(
                        "City*",
                        [
                          'Select City',
                          ...cityList.map((e) => e['name'].toString())
                        ],
                        selectedCity,
                        _onCitySelected,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: verticalSpacing * 1.5),
            // Add/Edit Form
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
                        selectedCityId == null
                            ? 'Add New City'
                            : 'Edit City',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 20 : 18,
                        ),
                      ),
                      SizedBox(height: verticalSpacing),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'City Name*',
                          labelStyle:
                          TextStyle(color: colors.accentColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide:
                            BorderSide(color: colors.accentColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide:
                            BorderSide(color: colors.accentColor),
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
                          fillColor:
                          colors.backgroundColor.withValues(alpha: 0.5),
                        ),
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: isTablet ? 18 : 16,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a city name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: verticalSpacing * 1.5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox(
                            width: buttonWidth,
                            child: CustomButton(
                              text: 'CLEAR',
                              onPressed: _clearForm,
                            ),
                          ),
                          Visibility(
                            visible: selectedStateId != null &&
                                selectedCityId == null,
                            child: SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'ADD',
                                onPressed: () {
                                  if (selectedStateId != null) {
                                    _addCity();
                                  } else {
                                    const CustomFields().showSnackbar(
                                        context, 'Please select a state');
                                  }
                                },
                              ),
                            ),
                          ),
                          Visibility(
                            visible: selectedCityId != null,
                            child: SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                  text: 'EDIT',
                                  onPressed: () {
                                    if (selectedStateId != null ||
                                        selectedCityId != null) {
                                      _updateCity();
                                    } else {
                                      const CustomFields().showSnackbar(context,
                                          'Please select a state and city');
                                    }
                                  }),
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
      ), // Centered Column
    );
  }
}
