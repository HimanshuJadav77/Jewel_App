import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart'; // Ensure brownColor is defined here

/// Main widget for updating counter change data.
/// * fun: UpdateCounterChange
/// * description: A StatefulWidget that provides UI for filtering and updating counter change data using dates and counter number.
/// * args/parameter: none
/// * return type: StatefulWidget

class UpdateCounterChange extends StatefulWidget {
  const UpdateCounterChange({super.key});

  /// * fun: createState
  /// * description: Creates the mutable state for the UpdateCounterChange widget.
  /// * args/parameter: none
  /// * return type: State<UpdateCounterChange>
  @override
  State<UpdateCounterChange> createState() => _CounterChangePageState();
}

/// State class for UpdateCounterChange widget.
/// * fun: _CounterChangePageState
/// * description: Manages form inputs, date pickers, layout responsiveness, and view/update actions.
/// * args/parameter: none
/// * return type: State
class _CounterChangePageState extends State<UpdateCounterChange> {

  /// * var: counterChangeNoController
  /// * description: Controller for the counter change number input field.
  final TextEditingController counterChangeNoController = TextEditingController();

  /// * var: fromDateController
  /// * description: Controller for the "From Date" input field.
  final TextEditingController fromDateController = TextEditingController();

  /// * var: toDateController
  /// * description: Controller for the "To Date" input field.
  final TextEditingController toDateController = TextEditingController();

  /// * var: fromDate
  /// * description: Holds the selected start date for filtering.
  DateTime? fromDate = DateTime.now();

  /// * var: toDate
  /// * description: Holds the selected end date for filtering.
  DateTime? toDate = DateTime.now();

  /// * fun: _updateFromDate
  /// * description: Updates the fromDate state and text field when user selects a new date.
  /// * args/parameter: DateTime pickedDate - the date selected by the user.
  /// * return type: void
  void _updateFromDate(DateTime pickedDate) {
    setState(() {
      fromDate = pickedDate;
      fromDateController.text = DateFormat('dd-MMM-yyyy').format(pickedDate);
    });
  }

  /// * fun: _updateToDate
  /// * description: Updates the toDate state and text field when user selects a new date.
  /// * args/parameter: DateTime pickedDate - the date selected by the user.
  /// * return type: void
  void _updateToDate(DateTime pickedDate) {
    setState(() {
      toDate = pickedDate;
      toDateController.text = DateFormat('dd-MMM-yyyy').format(pickedDate);
    });
  }

  /// * fun: initState
  /// * description: Initializes default text field values for fromDate and toDate.
  /// * args/parameter: none
  /// * return type: void
  @override
  void initState() {
    super.initState();
    fromDateController.text = DateFormat('dd-MMM-yyyy').format(fromDate!);
    toDateController.text = DateFormat('dd-MMM-yyyy').format(toDate!);
  }

  /// * fun: dispose
  /// * description: Disposes all text editing controllers to prevent memory leaks.
  /// * args/parameter: none
  /// * return type: void
  @override
  void dispose() {
    counterChangeNoController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  /// * fun: build
  /// * description: Builds the UI layout with responsive form fields and buttons for view and update.
  /// Displays report area at the bottom.
  /// * args/parameter: BuildContext context - context in which the widget is built.
  /// * return type: Widget
  @override
  Widget build(BuildContext context) {
    const primaryColor = brownColor; // Ensure this color is defined in your custom_fields.dart
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: themecolors().primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Responsive form layout for wide and narrow screens
                isWideScreen
                    ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Counter Change Number Input Field
                    Expanded(
                      child: const CustomFields().buildTextField(
                        label: "Counter Change No",
                        controller: counterChangeNoController,
                      ),
                    ),
                    const SizedBox(width: 16),
                    /// From Date Picker
                    Expanded(
                      child: const CustomFields().buildDateField(
                        "From Date",
                        fromDateController,
                        fromDate,
                        _updateFromDate,
                        context,
                      ),
                    ),
                    const SizedBox(width: 16),
                    /// To Date Picker
                    Expanded(
                      child: const CustomFields().buildDateField(
                        "To Date",
                        toDateController,
                        toDate,
                        _updateToDate,
                        context,
                      ),
                    ),
                    const SizedBox(width: 16),

                    /// View Button
                    ElevatedButton.icon(
                      onPressed: () {
                        // View logic here
                      },
                      label: const Text("View"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(width: 10),

                    /// Update Button
                    ElevatedButton.icon(
                      onPressed: () {
                        // Update logic here
                      },
                      label: const Text("Update"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                )

                /// Layout for small screen devices
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Counter Change Number Input
                    const CustomFields().buildTextField(
                      label: "Counter Change No",
                      controller: counterChangeNoController,
                    ),
                    const SizedBox(height: 12),

                    /// From and To Dates in Row
                    Row(
                      children: [
                        Expanded(
                          child: const CustomFields().buildDateField(
                            "From Date",
                            fromDateController,
                            fromDate,
                            _updateFromDate,
                            context,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: const CustomFields().buildDateField(
                            "To Date",
                            toDateController,
                            toDate,
                            _updateToDate,
                            context,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    /// Action Buttons (Update + View)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            // Update logic
                          },
                          label: const Text("Update"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            // View logic
                          },
                          label: const Text("View"),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// Report Area
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color:themecolors().primaryColor,
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        "Report Preview Area",
                        style: TextStyle(color:themecolors().accentColor),
                      ),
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
