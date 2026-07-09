import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controller/Design_Master_Controller.dart'; // Ensure this is for general Design Master operations
import '../../../controller/master_pages_controllers/stone_color_master_controller.dart'; // New controller
import '../../../models/stone_color_model.dart'; // New model
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/custom_button.dart'; // Add this import for CustomButton

/// A StatefulWidget that represents the Stone Color Master page.
///
/// This widget provides an interface for managing stone colors in the application.
/// It allows users to view, add, edit, and delete stone color entries, which are
/// used to categorize different types of stone colors in the system.
class StoneColorPage extends StatefulWidget {
  /// Creates a new instance of [StoneColorPage].
  ///
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const StoneColorPage({super.key});

  @override
  State<StoneColorPage> createState() => _StoneColorPageState();
}

/// The state class for the [StoneColorPage] widget.
///
/// This class manages the state and business logic for the Stone Color Master page,
/// including:
/// - Fetching and displaying stone colors
/// - Handling form submission for adding/editing stone colors
/// - Managing the UI state and user interactions
class _StoneColorPageState extends State<StoneColorPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final StoneColorMasterController _controller = StoneColorMasterController(); // Use new controller

  List<StoneColor> _stoneColors = [];
  StoneColor? _selectedStoneColor;
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, int> stoneMap = {}; // To store title to ID mapping for dropdown
  List<Map<String, dynamic>> stoneList = []; // Raw list from API for dropdown
  String stoneSelected = 'Select Stone Color'; // Changed default to "Select Stone Color" for clarity

  @override
  void initState() {
    super.initState();
    _loadStoneColors(); // Call the loading method to handle state
  }

  Future<void> _loadStoneColors() async {
    setState(() => _isLoading = true); // Set loading to true at the start
    try {
      List<Map<String, dynamic>>? result = await DesignMasterController().getStoneColors(context);
      if (result != null && result.isNotEmpty) {
        setState(() {
          stoneList = result;
          stoneMap = {
            for (var item in stoneList)
              if (item['name'] != null && item['id'] is int)
                item['name'].toString(): item['id'] as int
          };
          // Populate _stoneColors from the fetched data
          _stoneColors = result
              .where((item) => item['id'] is int && item['name'] != null)
              .map((item) => StoneColor(
            id: item['id'] as int,
            title: item['name'].toString(),
          ))
              .toList();

          // Reset dropdown to 'Select Stone Color'
          stoneSelected = 'Select Stone Color';
        });
      } else {
        debugPrint('API returned null or empty result for stone colors');
        const CustomFields().showSnackbar(context, "No stone colors found");
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading stone colors: $e\n$stackTrace');
      const CustomFields().showSnackbar(context, "Error loading stone colors: $e");
    } finally {
      setState(() => _isLoading = false); // Crucial: Set loading to false when done
    }
  }

  void _onStoneColorSelected(StoneColor? stoneColor) {
    setState(() {
      _selectedStoneColor = stoneColor;
      _titleController.text = stoneColor?.title ?? '';
      stoneSelected = stoneColor?.title ?? 'Select Stone Color';
    });
  }

  void _clearForm() {
    setState(() {
      _selectedStoneColor = null;
      _titleController.clear();
      stoneSelected = 'Select Stone Color'; // Reset dropdown selection
    });
  }

  Future<void> _addStoneColor() async {
    if (!_formKey.currentState!.validate()) return;
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a stone color name to add.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final name = _titleController.text.trim(); // Use 'name' for API
      bool success = await _controller.addStoneColor(context, name);

      if (success && mounted) {
        _clearForm();
        await _loadStoneColors(); // Reload data and refresh dropdown
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Stone color added successfully'),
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

  Future<void> _updateStoneColor() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedStoneColor == null || _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a stone color from the dropdown to Edit and enter a new name.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final name = _titleController.text.trim(); // Use 'name' for API
      bool success = await _controller.updateStoneColor(
        context,
        _selectedStoneColor!.id.toString(), // Convert int ID to String for API
        name,
      );

      if (success && mounted) {
        _clearForm();
        await _loadStoneColors(); // Reload data and refresh dropdown
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Stone color Edited successfully'),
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
          'Stone Color Master',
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
            // Stone Color Selection Section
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
                      'Select Stone Color',
                      style: GoogleFonts.poppins(
                        color: colors.accentColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const CustomFields().buildDropdown(
                      "Stone Color*",
                      ['Select Stone Color', ...stoneMap.keys],
                      stoneSelected,
                          (val) {
                        setState(() {
                          stoneSelected = val!;
                          if (val != 'Select Stone Color') {
                            final selectedId = stoneMap[val];
                            _selectedStoneColor = _stoneColors.firstWhere(
                                  (element) => element.id == selectedId,
                              orElse: () => _selectedStoneColor = null as StoneColor,
                            );
                            _titleController.text = _selectedStoneColor?.title ?? '';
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
                        _selectedStoneColor == null
                            ? 'Add New Stone Color'
                            : 'Edit Stone Color',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title Field (Stone Stone Name)
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Stone Color Name*',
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
                            return 'Please enter a stone color name';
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
                          if (_selectedStoneColor == null)
                            Expanded(
                              child: CustomButton(
                                text: 'Add',
                                onPressed: _isSubmitting ? (){} : _addStoneColor,
                                fontSize: 16.0,
                              ),
                            )
                          else
                            Expanded(
                              child: CustomButton(
                                text: 'Edit',
                                onPressed: _isSubmitting ? (){} : _updateStoneColor,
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