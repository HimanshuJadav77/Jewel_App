import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// Assuming LotFormController has getpolishcolor
import '../../../controller/master_pages_controllers/polish_color_master_controller.dart';
import '../../../models/polish_color_model.dart'; // Make sure this path is correct
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/custom_button.dart'; // Add this import for CustomButton
// Add this import for DesignMasterController if it's explicitly used for getPolishColors
import '../../../controller/Design_Master_Controller.dart';

/// A StatefulWidget that represents the Polish Color Master page.
///
/// This widget provides an interface for managing polish colors in the application.
/// It allows users to view, add, edit, and delete polish color entries.
class PolishColorPage extends StatefulWidget {
  /// Creates a new instance of [PolishColorPage].
  ///
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const PolishColorPage({super.key});

  @override
  State<PolishColorPage> createState() => _PolishColorPageState();
}

/// The state class for the [PolishColorPage] widget.
///
/// This class manages the state and business logic for the Polish Color Master page,
/// including:
/// - Fetching and displaying polish colors
/// - Handling form submission for adding/editing polish colors
/// - Managing the UI state and user interactions
class _PolishColorPageState extends State<PolishColorPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final PolishColorMasterController _controller = PolishColorMasterController();

  List<PolishColor> _polishColors = [];
  PolishColor? _selectedPolishColor;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> polishcolormap = {}; // To store title to ID mapping for dropdown
  List<Map<String, dynamic>> polishcolorlist = []; // Raw list from API for dropdown
  String selectedPolishColorDropdown = 'Select Polish Color';

  @override
  void initState() {
    super.initState();
    _loadPolishColors(); // Call the loading method to handle state
  }

  Future<void> _loadPolishColors() async {
    setState(() => _isLoading = true);
    try {
      // Fetch polish colors from DesignMasterController
      List<Map<String, dynamic>>? result = await DesignMasterController().getPolishColors(context);
      if (result != null && result.isNotEmpty) {
        setState(() {
          polishcolorlist = result;
          polishcolormap = {
            for (var item in polishcolorlist)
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

          // Initialize dropdown to 'Select Polish Color'
          selectedPolishColorDropdown = 'Select Polish Color';
        });
      } else {
        debugPrint('API returned null or empty result for polish colors');
        const CustomFields().showSnackbar(context, "No polish colors found");
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading polish colors: $e\n$stackTrace');
      const CustomFields().showSnackbar(context, "Error loading polish colors: $e");
    } finally {
      setState(() => _isLoading = false); // Crucial: Set isLoading to false
    }
  }

  void _onPolishColorSelected(PolishColor? polishColor) {
    setState(() {
      _selectedPolishColor = polishColor;
      _titleController.text = polishColor?.title ?? '';
      selectedPolishColorDropdown = polishColor?.title ?? 'Select Polish Color';
    });
  }

  void _clearForm() {
    setState(() {
      _selectedPolishColor = null;
      _titleController.clear();
      selectedPolishColorDropdown = 'Select Polish Color';
    });
  }

  Future<void> _addPolishColor() async {
    if (!_formKey.currentState!.validate()) return;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a polish color name to add.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final name = _titleController.text.trim(); // Use 'name' for API
      bool success = await _controller.addPolishColor(context, name);

      if (success && mounted) {
        _clearForm();
        await _loadPolishColors(); // Reload data and refresh dropdown
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Polish color added successfully'),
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

  Future<void> _updatePolishColor() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPolishColor == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a polish color from the dropdown to Edit and enter a new name.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final name = _titleController.text.trim(); // Use 'name' for API
      bool success = await _controller.updatePolishColor(
        context,
        _selectedPolishColor!.id.toString(), // Convert int ID to String for API
        name,
      );

      if (success && mounted) {
        _clearForm();
        await _loadPolishColors(); // Reload data and refresh dropdown
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Polish color Edited successfully'),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = themecolors();

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Polish Color Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Polish Color Selection Section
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
                      'Select Polish Color',
                      style: GoogleFonts.poppins(
                        color: colors.accentColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const CustomFields().buildDropdown(
                      "Polish Color*",
                      polishcolormap.keys.toList(),
                      selectedPolishColorDropdown,
                          (val) {
                        setState(() {
                          selectedPolishColorDropdown = val!;
                          if (val != 'Select Polish Color') {
                            final selectedId = polishcolormap[val];
                            _selectedPolishColor = _polishColors.firstWhere(
                                  (element) => element.id == selectedId,
                              orElse: () => _selectedPolishColor = null as PolishColor,
                            );
                            _titleController.text = _selectedPolishColor?.title ?? '';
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
                        _selectedPolishColor == null
                            ? 'Add New Polish Color'
                            : 'Edit Polish Color',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title Field (Polish Color Name)
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Polish Color Name*',
                          labelStyle: TextStyle(color: colors.accentColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: colors.accentColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: colors.accentColor),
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
                          fillColor: colors.backgroundColor.withValues(alpha: 0.5),
                        ),
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 16,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a polish color name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      // Buttons Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Clear Button
                          Expanded(
                            child: CustomButton(
                              text: 'Clear',
                              onPressed: _clearForm,
                              fontSize: 16.0,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Add or Edit Button
                          if (_selectedPolishColor == null)
                            Expanded(
                              child: CustomButton(
                                text: 'Add',
                                onPressed: _isSubmitting ? (){} : _addPolishColor,
                                fontSize: 16.0,
                              ),
                            )
                          else
                            Expanded(
                              child: CustomButton(
                                text: 'Edit',
                                onPressed: _isSubmitting ? (){} : _updatePolishColor,
                                fontSize: 16.0,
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