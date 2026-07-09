import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/custom_button.dart';
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../controller/master_pages_controllers/karat_master_controller.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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
  String selectedKarat = 'Select Karat';
  int? selectedKaratId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchKarats();
  }

  Future<void> fetchKarats() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _controller.getKarats(context);
      if (data != null) {
        setState(() {
          karatList = List<Map<String, dynamic>>.from(data);
        });
        debugPrint("Fetched Karats:");
        for (var k in karatList) {
          debugPrint("Karat ID: ${k['id']} - Title: ${k['title']}");
        }
      }
    } catch (e) {
      if (mounted) {
        const CustomFields().showSnackbar(context, "Error fetching karats: $e");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onKaratSelected(String? karatTitle) {
    setState(() {
      selectedKarat = karatTitle!;
      if (karatTitle != 'Select Karat') {
        final selectedKaratData = karatList.firstWhere(
          (k) => k['title'] == karatTitle,
          orElse: () => {'id': null},
        );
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
      selectedKarat = 'Select Karat';
      selectedKaratId = null;
      _titleController.clear();
    });
  }

  Future<void> _addEditKarat() async {
    if (_formKey.currentState!.validate()) {
      final bool isAdding = selectedKaratId == null;
      setState(() => _isSubmitting = true);

      try {
        bool success = await _controller.addEditKarat(
          context,
          _titleController.text.trim(),
          id: selectedKaratId,
        );
        if (success && mounted) {
          _clearForm();
          await fetchKarats();
          const CustomFields().showSnackbar(
            context,
            isAdding
                ? 'Karat added successfully'
                : 'Karat updated successfully',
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
    final bool isLargeScreen = kIsWeb || screenWidth > 600;
    final verticalSpacing = MediaQuery.of(context).size.height * 0.02;
    final buttonWidth = isLargeScreen ? 200.0 : 150.0;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Karats Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: isLargeScreen ? 24 : 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isLargeScreen ? 24.0 : 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Karat Selection Section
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
                            'Select Karat',
                            style: GoogleFonts.poppins(
                              color: colors.accentColor,
                              fontWeight: FontWeight.w500,
                              fontSize: isLargeScreen ? 20 : 18,
                            ),
                          ),
                          SizedBox(height: verticalSpacing),
                          const CustomFields().buildDropdown(
                            "Karat*",
                            [...karatList.map((e) => e["title"].toString())],
                            selectedKarat,
                            _onKaratSelected,
                          ),
                        ],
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
                              selectedKaratId == null
                                  ? 'Add New Karat'
                                  : 'Edit Karat',
                              style: GoogleFonts.poppins(
                                color: colors.accentColor,
                                fontWeight: FontWeight.w500,
                                fontSize: isLargeScreen ? 20 : 18,
                              ),
                            ),
                            SizedBox(height: verticalSpacing),
                            TextFormField(
                              controller: _titleController,
                              decoration: InputDecoration(
                                labelText: 'Enter Karat*',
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
                                fontSize: isLargeScreen ? 18 : 16,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a karat title';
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
                                    onPressed:
                                        _isSubmitting ? () {} : _clearForm,
                                  ),
                                ),
                                SizedBox(
                                  width: buttonWidth,
                                  child: CustomButton(
                                    text: selectedKaratId == null
                                        ? 'ADD'
                                        : 'EDIT',
                                    onPressed:
                                        _isSubmitting ? () {} : _addEditKarat,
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
}
