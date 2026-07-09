import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_html/html.dart' as html;

import '../../../controller/Counter_change_Entry_Controller.dart';
import '../../../controller/inspection_issue_controller.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../utils/custom_button.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart';

/// A StatefulWidget that provides an interface for managing stock counter changes.
/// Allows users to select a new stock counter, input tag numbers, and save changes with a summary table.
class CounterChangeEntry extends StatefulWidget {
  /// Creates an instance of [CounterChangeEntry].
  const CounterChangeEntry({super.key});

  @override
  _CounterChangeEntryState createState() => _CounterChangeEntryState();
}

/// The state class for [CounterChangeEntry], managing the UI and logic for the counter change entry screen.
/// Handles fetching stock counters, tag data, and saving changes, with support for keyboard shortcuts.
class _CounterChangeEntryState extends State<CounterChangeEntry> {
  /// Controller for the remarks input field.
  final TextEditingController remarksController = TextEditingController();

  /// Controller for the tag number input field.
  final TextEditingController tagNoController = TextEditingController();

  /// Instance of CustomFields for reusable UI components.
  final CustomFields cf = const CustomFields();

  /// Focus node for handling keyboard input events.
  final FocusNode _focusNode = FocusNode();

  /// Tracks whether the Ctrl key is pressed for keyboard shortcuts.
  bool _isCtrlPressed = false;

  /// List of table data fetched from the API for display.
  List<Map<String, dynamic>> apiTableData = [];

  /// ID of the currently selected inspection, if any.
  int? selectedInspectionId;

  /// List of tag IDs selected for saving.
  List<String> idsOfTag = [];

  /// Map of stock counter titles to their IDs.
  Map<String, int> stockcountermap = {};

  /// List of stock counter data fetched from the API.
  List<Map<String, dynamic>> stockcounterlist = [];

  /// Currently selected stock counter title, defaults to 'Select Stock Counter'.
  String stockcounterselected = 'Select Stock Counter';

  /// Total gross weight of selected tags.
  double totalGross = 0;

  /// Total net weight of selected tags.
  double totalNet = 0;

  /// Total number of pieces (tags) selected.
  int totalPcs = 0;

  /// Timer for debouncing tag number input to prevent excessive API calls.
  Timer? _debounce;

  /// Indicates whether all table rows are selected.
  bool selectAll = true;

  /// Initializes the widget state and fetches stock counter data.
  /// Function Name: initState
  /// Function Use: Initializes the widget state, fetches stock counter data, and sets up a JavaScript listener for Ctrl + S on web.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void initState() {
    super.initState();
    getstockcounter();

    // Add JavaScript listener for Ctrl + S in web environment
    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
          _saveForm();
        }
      });
    }
  }

  /// Disposes of controllers and resources.
  /// Function Name: dispose
  /// Function Use: Disposes of the text controllers, focus node, and debounce timer when the widget is removed from the tree.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.dispose();
    remarksController.dispose();
    tagNoController.dispose();
    super.dispose();
  }

  /// Fetches stock counter data from the API.
  /// Function Name: getstockcounter
  /// Function Use: Fetches stock counter data from the server and updates the stock counter map and list.
  /// Function Parameters: None
  /// Return Type: Future<void>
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
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching stock counter");
    }
  }

  /// Calculates the total pieces, gross weight, and net weight for selected tags.
  /// Function Name: _calculateTotals
  /// Function Use: Calculates the total pieces, gross weight, and net weight for selected tags in the table.
  /// Function Parameters: None
  /// Return Type: void
  void _calculateTotals() {
    totalGross = 0;
    totalPcs = 0;
    totalNet = 0;
    for (var row in apiTableData) {
      if (row["selected"] == true) {
        totalPcs += 1;
        totalGross += (row["grosswt"] as num).toDouble();
        totalNet += (row["grosswt"] as num).toDouble();
      }
    }
  }

  /// Fetches tag data from the API based on the provided tag number.
  /// Function Name: _fetchTagData
  /// Function Use: Fetches tag data from the server for a given tag number and updates the table if valid.
  /// Function Parameters:
  ///   - String tag: The tag number to fetch data for.
  /// Return Type: Future<void>
  Future<void> _fetchTagData(String tag) async {
    if (tag.isEmpty) return;

    if (stockcounterselected == 'Select Stock Counter') {
      cf.showSnackbar(
          context, "Please select NEW COUNTER before entering tag.");
      return;
    }

    Map<String, dynamic> response =
        await inspectionIssueController().getTagList(tag);
    if (response["status"] == 200 && response["data"] != null) {
      var data = response["data"];
      bool alreadyExists = apiTableData.any((e) => e["tagno"] == tag);

      if (!alreadyExists) {
        final int? newCounterId = stockcountermap[stockcounterselected];
        final int tagId = data["id"];
        String oldCounter =
            data["stock_counter"]?["title"]?.toString().trim().toLowerCase() ??
                '';
        String newCounter = stockcounterselected.trim().toLowerCase();
        bool isSameCounter = oldCounter == newCounter;

        setState(() {
          idsOfTag.add(tagId.toString());
          apiTableData.add({
            "id": tagId,
            "old_counter": data["stock_counter"]?["title"] ?? '',
            "new_counter": stockcounterselected,
            "product": data["product"]?["title"] ?? '',
            "tagno": tag,
            "protype": data["product"]?["description"] ?? "N/A",
            "pcs": data["lotform"]?["pieces"] ?? 0,
            "grosswt": data["gross_weight"] ?? 0.0,
            "selected": !isSameCounter,
            "new_counter_id": newCounterId,
          });
          _calculateTotals();
          tagNoController.clear();

          if (isSameCounter) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  "⚠️ Tag not selected: Old and New Counter are the same.",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                backgroundColor: Colors.white,
                duration: const Duration(seconds: 5),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                margin: const EdgeInsets.all(16),
              ),
            );
          }
        });
      } else {
        cf.showSnackbar(context, "Tag already exists in the list.");
      }
    }
  }

  /// Handles changes to the tag number input field with debouncing.
  /// Function Name: _onTagNoChanged
  /// Function Use: Handles changes to the tag number input field, debouncing the input to prevent excessive API calls.
  /// Function Parameters:
  ///   - String value: The new value of the tag number input field.
  /// Return Type: void
  void _onTagNoChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 100), () {
      _fetchTagData(value);
    });
  }

  /// Updates the new counter value across all table rows when the dropdown changes.
  /// Function Name: _updateNewCounter
  /// Function Use: Updates the "new_counter" field in all apiTableData rows when a new counter is selected.
  /// Function Parameters:
  ///   - String? newValue: The newly selected counter value.
  /// Return Type: void
  void _updateNewCounter(String? newValue) {
    setState(() {
      stockcounterselected = newValue ?? 'Select Stock Counter';
      for (var row in apiTableData) {
        row["new_counter"] = stockcounterselected;
        row["new_counter_id"] = stockcountermap[stockcounterselected];
      }
    });
  }

  /// Saves the selected tags to a new stock counter.
  /// Function Name: _saveForm
  /// Function Use: Validates input and saves the selected tags to a new stock counter via an API call only if at least one row is selected and counters are valid.
  /// Function Parameters: None
  /// Return Type: Future<void>
  Future<void> _saveForm() async {
    // Validate new counter selection
    if (stockcounterselected == 'Select Stock Counter') {
      cf.showSnackbar(context, "Please select a new stock counter.");
      return;
    }

    // Check if there are tags to save and at least one is selected
    if (apiTableData.isEmpty ||
        idsOfTag.isEmpty ||
        !apiTableData.any((row) => row["selected"] == true)) {
      cf.showSnackbar(context, "Please select at least one tag to save.");
      return;
    }

    // Check for same counter validation
    for (var row in apiTableData.where((row) => row["selected"] == true)) {
      String oldCounter = row["old_counter"].toString().trim().toLowerCase();
      String newCounter = stockcounterselected.trim().toLowerCase();
      if (oldCounter == newCounter) {
        cf.showSnackbar(context,
            "Cannot save: Old and New Counter are the same for selected tag(s).");
        return;
      }
    }

    // Make API call with only selected tag IDs
    Map<String, dynamic> response =
        await CounterChangeEntryController().moveProductsToNewCounter({
      "ids": idsOfTag
          .where((id) =>
              apiTableData.firstWhere(
                  (row) => row["id"].toString() == id)["selected"] ==
              true)
          .toList(),
      "stock_counter_id": stockcountermap[stockcounterselected]?.toString(),
    }, context);

    setState(() {
      if (response["status"] == 200) {
        apiTableData.clear();
        idsOfTag.clear();
        totalGross = 0;
        totalNet = 0;
        totalPcs = 0;
        tagNoController.clear();
        remarksController.clear();
        stockcounterselected = 'Select Stock Counter';
        selectAll = true;

        // Show success pop-up with bluck_number
        String bulkCounterNumber =
            response["data"]?["bluck_number"]?.toString() ?? "Not Found";
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Success!"),
              content: Text("Counter change no: $bulkCounterNumber"),
              actions: <Widget>[
                TextButton(
                  child: const Text("OK"),
                  onPressed: () {
                    Navigator.of(context).pop(); // Dismiss the dialog
                  },
                ),
              ],
            );
          },
        );
      }
    });
  }

  /// Handles keyboard events for Ctrl + S shortcut.
  /// Function Name: _handleKeyPress
  /// Function Use: Handles keyboard events to detect Ctrl + S for saving the form only if at least one row is selected.
  /// Function Parameters:
  ///   - RawKeyEvent event: The keyboard event to process.
  /// Return Type: void
  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = true;
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        print("Ctrl + S detected, checking selection before calling _saveForm");
        if (_focusNode.hasFocus &&
            apiTableData.any((row) => row["selected"] == true)) {
          _saveForm();
        } else if (!_focusNode.hasFocus) {
          cf.showSnackbar(context, "Please focus on the form to use Ctrl + S.");
        } else {
          cf.showSnackbar(context, "Please select at least one tag to save.");
        }
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = false;
      }
    }
  }

  /// Builds the main UI of the counter change entry screen.
  /// Function Name: build
  /// Function Use: Builds the main UI for the counter change entry screen, including input fields, a data table, and totals.
  /// Function Parameters:
  ///   - BuildContext context: The build context for rendering the widget.
  /// Return Type: Widget
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      body: SafeArea(
        child: RawKeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKey: _handleKeyPress,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Card(
                    color: themecolors().primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          _buildTopSection(screenWidth),
                          const SizedBox(height: 16),
                          _buildTableSection(),
                          const SizedBox(height: 16),
                          if (apiTableData.isNotEmpty)
                            CustomButton(
                              text: "Save",
                              onPressed: _saveForm,
                            ),
                          const SizedBox(height: 16),
                          _buildTotalsBox(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the top section of the UI with input fields.
  /// Function Name: _buildTopSection
  /// Function Use: Builds the top section of the UI, containing dropdown and text fields for input, responsive to screen width.
  /// Function Parameters:
  ///   - double screenWidth: The width of the screen for responsive layout.
  /// Return Type: Widget
  Widget _buildTopSection(double screenWidth) {
    bool isMobile = screenWidth < 600;

    return Column(
      children: [
        isMobile
            ? Column(
                children: [
                  cf.buildDropdown(
                    "NEW COUNTER*",
                    stockcountermap.keys.toList(),
                    stockcounterselected,
                    _updateNewCounter,
                  ),
                  cf.buildTextField(
                    label: "TAG-NO*",
                    controller: tagNoController,
                    onChanged: _onTagNoChanged,
                  ),
                  const SizedBox(height: 12),
                  cf.buildTextField(
                    label: "Remarks",
                    controller: remarksController,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _formFields()
                    .map((widget) => Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 6.0),
                            child: widget,
                          ),
                        ))
                    .toList(),
              ),
        const SizedBox(height: 12),
      ],
    );
  }

  /// Builds the list of form fields for the top section.
  /// Function Name: _formFields
  /// Function Use: Creates a list of form fields (dropdown and text fields) for the top section of the UI.
  /// Function Parameters: None
  /// Return Type: List<Widget>
  List<Widget> _formFields() {
    return [
      cf.buildDropdown(
        "NEW COUNTER*",
        stockcountermap.keys.toList(),
        stockcounterselected,
        _updateNewCounter,
      ),
      cf.buildTextField(
        label: "TAG-NO*",
        controller: tagNoController,
        onChanged: _onTagNoChanged,
      ),
      cf.buildTextField(
        label: "Remarks",
        controller: remarksController,
      ),
    ];
  }

  /// Builds the table section displaying tag data.
  /// Function Name: _buildTableSection
  /// Function Use: Builds a scrollable table section displaying tag data with checkboxes for selection.
  /// Function Parameters: None
  /// Return Type: Widget
  Widget _buildTableSection() {
    return Container(
      decoration: BoxDecoration(border: Border.all()),
      height: 300,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: Table(
            border: TableBorder.all(color: Colors.black),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FixedColumnWidth(50),
              1: FixedColumnWidth(120),
              2: FixedColumnWidth(120),
              3: FixedColumnWidth(120),
              4: FixedColumnWidth(100),
              5: FixedColumnWidth(120),
              6: FixedColumnWidth(80),
              7: FixedColumnWidth(120),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: themecolors().backgroundColor),
                children: [
                  TableCell(
                    child: Checkbox(
                      value: selectAll,
                      onChanged: (value) {
                        setState(() {
                          selectAll = value!;
                          for (var row in apiTableData) {
                            row["selected"] = selectAll;
                          }
                          _calculateTotals();
                        });
                      },
                    ),
                  ),
                  _tableHeaderCell("OLD COUNTER"),
                  _tableHeaderCell("NEW COUNTER"),
                  _tableHeaderCell("PRODUCT"),
                  _tableHeaderCell("TAGNO"),
                  _tableHeaderCell("PROTYPE"),
                  _tableHeaderCell("PCS"),
                  _tableHeaderCell("GROSSWT"),
                ],
              ),
              for (var row in apiTableData.reversed) _buildDataRow(row),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a single data row for the table.
  /// Function Name: _buildDataRow
  /// Function Use: Builds a single data row for the table with checkbox and tag data, highlighting selected rows.
  /// Function Parameters:
  ///   - Map<String, dynamic> rowData: The data for the row.
  /// Return Type: TableRow
  TableRow _buildDataRow(Map<String, dynamic> rowData) {
    bool isSelected = selectedInspectionId == rowData["id"];
    return TableRow(
      decoration: BoxDecoration(
        color: isSelected ? Colors.amber.shade200 : Colors.white,
      ),
      children: [
        TableCell(
          child: Center(
            child: Checkbox(
                value: rowData["selected"] ?? false,
                onChanged: (value) {
                  setState(() {
                    rowData["selected"] = value!;
                    selectAll =
                        apiTableData.every((e) => e["selected"] == true);
                    _calculateTotals();
                    final selectedIds = apiTableData
                        .where((row) => row["selected"] == true)
                        .map((row) => row["id"])
                        .toList();
                    print("✅ Selected Tag IDs: $selectedIds");
                  });
                }),
          ),
        ),
        _tableDataCell(rowData["old_counter"]?.toString() ?? ''),
        _tableDataCell(rowData["new_counter"]?.toString() ?? ''),
        _tableDataCell(rowData["product"]?.toString() ?? ''),
        _tableDataCell(rowData["tagno"]?.toString() ?? '',
            align: TextAlign.right),
        _tableDataCell(rowData["protype"]?.toString() ?? ''),
        _tableDataCell("1".toString(), align: TextAlign.right),
        _tableDataCell((rowData["grosswt"] as num).toStringAsFixed(3),
            align: TextAlign.right),
      ],
    );
  }

  /// Creates a styled header cell for the table.
  /// Function Name: _tableHeaderCell
  /// Function Use: Creates a styled header cell for the table with a specified label.
  /// Function Parameters:
  ///   - String label: The text to display in the header cell.
  /// Return Type: Widget
  Widget _tableHeaderCell(String label) {
    return SizedBox(
      height: 50,
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  /// Creates a styled data cell for the table.
  /// Function Name: _tableDataCell
  /// Function Use: Creates a styled data cell for the table with configurable text and alignment.
  /// Function Parameters:
  ///   - String value: The text content to display in the cell.
  ///   - TextAlign align: The text alignment (defaults to left).
  /// Return Type: Widget
  Widget _tableDataCell(String value, {TextAlign align = TextAlign.left}) {
    return TableCell(
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: align == TextAlign.right
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 15),
              textAlign: align,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the totals box displaying summary statistics.
  /// Function Name: _buildTotalsBox
  /// Function Use: Builds a box displaying the total pieces, gross weight, and net weight of selected tags.
  /// Function Parameters: None
  /// Return Type: Widget
  Widget _buildTotalsBox() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.brown.shade400,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Text(
            "TOTAL  PCS: $totalPcs   |   GROSS WT: ${totalGross.toStringAsFixed(3)}   |   NET WT: ${totalNet.toStringAsFixed(3)}",
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
