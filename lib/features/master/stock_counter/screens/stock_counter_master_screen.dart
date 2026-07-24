// ignore_for_file: avoid_print, unused_field, unused_local_variable, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/features/master/stock_counter/controllers/stock_counter_master_controller.dart';
import 'package:bhagwatiadmin/models/stock_counter_model.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/theme/app_theme.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/custom_button.dart'; // Added import for CustomButton

/// A StatefulWidget that represents the Stock Counter Master page.
/// 
/// This widget provides an interface for managing stock counters in the application.
/// It allows users to view, add, edit, and delete stock counter entries, which are
/// used to track different stock counting locations or personnel.
class StockCounterPage extends StatefulWidget {
  /// Creates a new instance of [StockCounterPage].
  /// 
  /// The [key] parameter is optional and can be used to control how one widget
  /// replaces another widget in the tree.
  const StockCounterPage({super.key});

  @override
  State<StockCounterPage> createState() => _StockCounterPageState();
}

/// The state class for the [StockCounterPage] widget.
/// 
/// This class manages the state and business logic for the Stock Counter Master page,
/// including:
/// - Managing a list of stock counters
/// - Handling form submission for adding/editing stock counters
/// - Managing the UI state and user interactions
class _StockCounterPageState extends State<StockCounterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _stockCounterController = TextEditingController();
  String? _selectedStockCounterId;
  bool _isLoading = true;
  List<StockCounter> _stockCounters = [];
  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  String stockcounterselected = ''; // Changed default to empty string for "Select Counter"
  int? _selectedStockCounterDisplayId; // To store the ID for terminal output

  @override
  void initState() {
    super.initState();
    getmethods(); // Call getmethods which includes getstockcounter and _loadStockCounters
  }

  void getmethods() {
    getstockcounter();
    _loadStockCounters(); // Ensure this is called
  }

  Future<void> _loadStockCounters() async {
    setState(() => _isLoading = true);
    try {
      final controller = StockCounterMasterController();
      final counters = await controller.getStockCounters(context);
      if (counters != null) {
        setState(() {
          _stockCounters = counters
              .map((e) => StockCounter(
            id: e['id'].toString(),
            name: e['title'].toString(), // Assuming 'title' is the display name
          ))
              .toList();
        });
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> getstockcounter() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getstockcounter(context);
    if (result != null) {
      setState(() {
        stockcounterlist = result;
        stockcountermap = {
          for (var item in stockcounterlist)
            item["title"].toString(): item["id"] as int
        };
        // Print initial selection to terminal
        _printSelectedStockCounter();
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching stock counter");
    }
  }

  void _printSelectedStockCounter() {
    if (stockcounterselected.isNotEmpty &&
        stockcountermap.containsKey(stockcounterselected)) {
      final id = stockcountermap[stockcounterselected];
      print('Selected Stock Counter Title: $stockcounterselected, ID: $id');
    } else if (stockcounterselected.isEmpty) {
      print('No Stock Counter selected (showing "Select Counter")');
    }
  }

  void _clearForm() {
    setState(() {
      _selectedStockCounterId = null;
      _stockCounterController.clear();
      stockcounterselected = 'Select Counter'; // Reset dropdown
      _selectedStockCounterDisplayId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width >= 600;
    final fieldWidth = isWeb ? (size.width / 3) - 32 : size.width * 0.9;
    final colors = themecolors(); // Renamed for consistency

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Stock Counter Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(
          valueColor:
          AlwaysStoppedAnimation<Color>(colors.accentColor),
        ),
      )
          : Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.primaryColor.withValues(alpha: 0.1),
              colors.backgroundColor,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                        'Current Counters',
                        style: GoogleFonts.poppins(
                          color: colors.accentColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const CustomFields().buildDropdown(
                        "Select Counter*",
                        ['Select Counter', ...stockcountermap.keys],
                        stockcounterselected.isEmpty ? 'Select Counter' : stockcounterselected,
                            (val) {
                          setState(() {
                            if (val == 'Select Counter') {
                              stockcounterselected = '';
                              _selectedStockCounterDisplayId = null;
                              _stockCounterController.clear();
                              _selectedStockCounterId = null; // Reset selection
                            } else {
                              stockcounterselected = val!;
                              _selectedStockCounterDisplayId =
                              stockcountermap[stockcounterselected];
                              _stockCounterController.text =
                                  stockcounterselected;
                              _selectedStockCounterId = stockcountermap[stockcounterselected].toString();
                            }
                          });
                          _printSelectedStockCounter();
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
                          _selectedStockCounterId == null
                              ? 'Add New Counter'
                              : 'Edit Counter',
                          style: GoogleFonts.poppins(
                            color: colors.accentColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _stockCounterController,
                          style: GoogleFonts.poppins(
                            color: colors.textColor,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Counter Name*',
                            labelStyle: GoogleFonts.poppins(
                              color: colors.accentColor.withValues(alpha: 0.8),
                            ),
                            hintText: 'Enter counter name',
                            hintStyle: GoogleFonts.poppins(
                              color: colors.textColor.withValues(alpha: 0.5),
                            ),
                            filled: true,
                            fillColor: colors.backgroundColor.withValues(alpha: 0.8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: BorderSide(
                                  color: colors.accentColor.withValues(alpha: 0.3)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: BorderSide(
                                  color: colors.accentColor.withValues(alpha: 0.3)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: BorderSide(
                                  color: colors.accentColor),
                            ),
                          ),
                          onFieldSubmitted: (_) {
                            if (_selectedStockCounterId == null) {
                              _addStockCounter();
                            } else {
                              _updateStockCounter();
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Clear',
                                onPressed: _clearForm,
                                fontSize: 16.0,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomButton(
                                text: _selectedStockCounterId == null ? 'Add' : 'Edit',
                                onPressed: _selectedStockCounterId == null
                                    ? _addStockCounter
                                    : _updateStockCounter,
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
      ),
    );
  }

  Future<void> _addStockCounter() async {
    if (_stockCounterController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a counter name.')),
        );
      }
      return;
    }

    final controller = StockCounterMasterController();
    try {
      await controller.addStockCounter(
        context,
        _stockCounterController.text,
      );
      // Refresh the list after adding
      await _loadStockCounters();
      await getstockcounter(); // Also refresh dropdown list
      // Clear the text field
      _stockCounterController.clear();
      // Reset dropdown selection to default "Select Counter" after adding
      setState(() {
        stockcounterselected = 'Select Counter'; // Reset dropdown display
        _selectedStockCounterDisplayId = null;
        _selectedStockCounterId = null;
      });
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stock counter added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding stock counter: $e')),
        );
      }
    }
  }

  Future<void> _updateStockCounter() async {
    if (_stockCounterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a counter to Edit or enter a new name.')),
      );
      return;
    }

    if (stockcounterselected == 'Select Counter' || stockcounterselected.isEmpty || !stockcountermap.containsKey(stockcounterselected)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No counter selected for Editing.')),
      );
      return;
    }

    final int? idToUpdate = stockcountermap[stockcounterselected];

    if (idToUpdate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not find ID for the selected counter.')),
      );
      return;
    }

    final controller = StockCounterMasterController();
    try {
      await controller.updateStockCounter(
        context,
        idToUpdate.toString(),
        _stockCounterController.text,
      );
      // Refresh the list after updating
      await _loadStockCounters();
      await getstockcounter(); // Also refresh dropdown list
      // Clear the text field
      _stockCounterController.clear();
      // Reset dropdown selection to default "Select Counter" after updating
      setState(() {
        stockcounterselected = 'Select Counter'; // Reset dropdown display
        _selectedStockCounterDisplayId = null;
        _selectedStockCounterId = null;
      });
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stock counter updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating stock counter: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _stockCounterController.dispose();
    super.dispose();
  }
}

