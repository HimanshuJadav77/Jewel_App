import 'package:bhagwatiadmin/utils/custom_button.dart' hide accentColor;
import 'package:bhagwatiadmin/utils/custom_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:async';

import '../../../controller/inspection_issue_controller.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../utils/theme.dart';

/// A StatefulWidget for managing and viewing inspection-related data in a Flutter application.
/// This widget provides a UI to filter, view, and save inspection data related to jewelry items.
class Inspection extends StatefulWidget {
  /// Creates an instance of [Inspection].
  const Inspection({super.key});

  @override
  State<Inspection> createState() => _InspectionState();
}

/// The state class for [Inspection], handling the UI and logic for the inspection screen.
/// Manages form inputs, filters, data fetching, and user interactions for inspection data.
class _InspectionState extends State<Inspection> {
  // Controllers and state variables

  /// Controller for the tag number input field used for single entry.
  final TextEditingController _tagNoInputController = TextEditingController();

  /// Controller for the tag number input field used for filtering.
  final tagNoController = TextEditingController();

  /// Controller for the list number input field.
  final selectListNumberController = TextEditingController();

  /// Controller for the inspection receipt number input field.
  final inspectionReceiptNoController = TextEditingController();

  /// Global key to manage the form state for validation.
  final _formKey = GlobalKey<FormState>();

  /// Controller for horizontal scrolling in the data table.
  final ScrollController _horizontalScroll = ScrollController();

  /// Focus node for handling keyboard events.
  final FocusNode _focusNode = FocusNode();

  /// Stores the selected customer name for search, defaults to 'Select Customer'.
  String searchCustomerSelected = 'Select Customer';

  /// Stores the selected customer name for save, defaults to 'Select Customer'.
  String saveCustomerSelected = 'Select Customer';

  /// Maps customer usernames to their IDs for search.
  Map<String, int> searchCustomerMap = {};

  /// Maps customer usernames to their IDs for save.
  Map<String, int> saveCustomerMap = {};

  /// List of customer data fetched from the server for search.
  List<Map<String, dynamic>> searchCustomerList = [];

  /// List of customer data fetched from the server for save.
  List<Map<String, dynamic>> saveCustomerList = [];

  /// Stores the selected stock counter.
  String stockcounterselected = 'Select Stock Counter';

  /// Set of IDs of currently selected inspection items in the table.
  final Set<int> _selectedInspectionIds = {};

  /// List of inspection items after applying filters.
  final List<Map<String, dynamic>> _tagListData = [];

  /// Indicates whether data is currently being loaded.
  bool _isLoading = false;

  /// Tracks whether all items are selected in the table.
  bool _selectAll = true;

  /// Tracks whether the Ctrl key is pressed for keyboard shortcuts.
  bool _isCtrlPressed = false;

  /// Timer for debouncing tag number input.
  Timer? _debounceTimer;

  /// List of inspection items after applying filters.
  List<Map<String, dynamic>> inspectionList = [];

  /// Maps stock counter titles to their IDs.
  Map<String, int> stockcountermap = {};

  /// List of stock counter data fetched from the server.
  List<Map<String, dynamic>> stockcounterlist = [];

  /// Instance of the inspection controller
  final inspectionIssueController _inspectionController =
      inspectionIssueController();

  /// Fetches stock counter data from the server.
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
        stockcountermap['Select Stock Counter'] = 0; // Add default option
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching stock counter");
    }
  }

  // Lifecycle methods

  /// Initializes the widget state and sets up event listeners.
  @override
  void initState() {
    super.initState();
    getMethod();
    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
          _saveInspection();
        }
      });
    }
  }

  /// Disposes of resources when the widget is removed from the tree.
  @override
  void dispose() {
    _horizontalScroll.dispose();
    tagNoController.dispose();
    _tagNoInputController.dispose();
    selectListNumberController.dispose();
    inspectionReceiptNoController.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // Data fetching methods

  /// Initiates data fetching for the widget.
  void getMethod() {
    getSearchCustomer();
    getSaveCustomer();
    getstockcounter();
  }

  /// Fetches customer data from the server for search and updates the state.
  Future<void> getSearchCustomer() async {
    final result = await _inspectionController.getCustome(context);
    if (result != null) {
      setState(() {
        searchCustomerList = result;
        searchCustomerMap = {
          for (var item in searchCustomerList)
            item["customer_name"].toString(): item["id"] as int
        };
        searchCustomerMap['Select Customer'] = 0; // Add default option
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching search customers");
    }
  }

  /// Fetches customer data from the server for save and updates the state.
  Future<void> getSaveCustomer() async {
    final result = await _inspectionController.getCustome(context);
    if (result != null) {
      setState(() {
        saveCustomerList = result;
        saveCustomerMap = {
          for (var item in saveCustomerList)
            item["customer_name"].toString(): item["id"] as int
        };
        saveCustomerMap['Select Customer'] = 0; // Add default option
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching save customers");
    }
  }

  /// Fetches tag list data based on the tag number input using the get-inspection-issues API.
  Future<void> fetchTagByNumber(String tagNumber) async {
    if (saveCustomerSelected == 'Select Customer') {
      const CustomFields()
          .showSnackbar(context, "Please select a customer first.");
      _tagNoInputController.clear();
      return;
    }

    if (_tagListData.any((element) => element['tag_number'] == tagNumber)) {
      const CustomFields().showSnackbar(context, "Tag already added.");
      setState(() {
        _isLoading = false;
        _tagNoInputController.clear();
      });
      return;
    }

    setState(() => _isLoading = true);

    final response = await _inspectionController.fetchFilteredInspections(
      context,
      tagNumber: tagNumber,
    );

    setState(() {
      _isLoading = false;
      if (response != null &&
          response['status'] == 200 &&
          response['data'] is List) {
        final List<dynamic> dataList = response['data'];
        for (var tagData in dataList) {
          if (tagData is Map<String, dynamic> && tagData.isNotEmpty) {
            final Map<String, dynamic> formattedTagData = {
              'id': tagData['id'],
              'product': {
                'title': tagData['product']?['title'] ?? '',
                'description': tagData['product']?['description'] ?? '',
                'product_code': tagData['product']?['product_code'] ?? ''
              },
              'tag_number': tagData['tag_number'] ?? '',
              'gross_weight': tagData['gross_weight'] ?? 0.0,
              'less_weight': tagData['less_weight'] ?? 0.0,
              'net_weight': tagData['net_weight'] ?? 0.0,
              'mc_per_gram': tagData['mc_per_gram'] ?? 0.0,
              'mc_flat': tagData['mc_flat'] ?? 0.0,
              'narration': tagData['narration'] ?? '',
              'lotform': {
                'karigar': {
                  'username': tagData['lotform']?['karigar']?['username'] ?? ''
                }
              },
              'stock_counter': {
                'title': tagData['stock_counter']?['title'] ?? ''
              },
            };
            if (!_tagListData.any((element) =>
                element['tag_number'] == formattedTagData['tag_number'])) {
              _tagListData.add(formattedTagData);
              if (formattedTagData['id'] != null) {
                _selectedInspectionIds.add(formattedTagData['id']);
              }
            }
          }
        }
        if (_tagListData.isEmpty) {
          const CustomFields()
              .showSnackbar(context, "No tag found with this number.");
        }
      } else {
        const CustomFields()
            .showSnackbar(context, "No tag found with this number.");
      }
      _tagNoInputController.clear();
    });
  }

  // Filter-related methods

  /// Applies filters to fetch inspection issues using the get-inspection-issues API.
  Future<void> applyFilters() async {
    setState(() => _isLoading = true);
    final enteredTag = tagNoController.text.trim();
    final enteredListNumber = selectListNumberController.text.trim();
    final enteredInspectionReceiptNo =
        inspectionReceiptNoController.text.trim();
    final customerId = searchCustomerSelected != 'Select Customer'
        ? searchCustomerMap[searchCustomerSelected]?.toString()
        : null;
    final stockCounterId = stockcounterselected != 'Select Stock Counter'
        ? stockcountermap[stockcounterselected]?.toString()
        : null;

    try {
      final response = await _inspectionController.fetchFilteredInspections(
        context,
        customerId: customerId,
        tagNumber: enteredTag.isNotEmpty ? enteredTag : null,
        listNumber: enteredListNumber.isNotEmpty ? enteredListNumber : null,
        inspectionReceiptNumber: enteredInspectionReceiptNo.isNotEmpty
            ? enteredInspectionReceiptNo
            : null,
        stockCounterId: stockCounterId,
      );

      setState(() {
        _tagListData.clear();
        _selectedInspectionIds.clear();
        _selectAll = true;

        if (response != null &&
            response['status'] == 200 &&
            response['data'] is List) {
          inspectionList = List<Map<String, dynamic>>.from(response['data']);
          for (var tagData in inspectionList) {
            if (tagData.isNotEmpty) {
              final Map<String, dynamic> formattedTagData = {
                'id': tagData['id'],
                'product': {
                  'title': tagData['product']?['title'] ?? '',
                  'description': tagData['product']?['description'] ?? '',
                  'product_code': tagData['product']?['product_code'] ?? ''
                },
                'tag_number': tagData['tag_number'] ?? '',
                'gross_weight': tagData['gross_weight'] ?? 0.0,
                'less_weight': tagData['less_weight'] ?? 0.0,
                'net_weight': tagData['net_weight'] ?? 0.0,
                'mc_per_gram': tagData['mc_per_gram'] ?? 0.0,
                'mc_flat': tagData['mc_flat'] ?? 0.0,
                'narration': tagData['narration'] ?? '',
                'lotform': {
                  'karigar': {
                    'username':
                        tagData['lotform']?['karigar']?['username'] ?? ''
                  }
                },
                'stock_counter': {
                  'title': tagData['stock_counter']?['title'] ?? ''
                },
              };
              if (!_tagListData.any((element) =>
                  element['tag_number'] == formattedTagData['tag_number'])) {
                _tagListData.add(formattedTagData);
                if (formattedTagData['id'] != null) {
                  _selectedInspectionIds.add(formattedTagData['id']);
                }
              }
            }
          }
        } else {
          inspectionList = [];
          const CustomFields().showSnackbar(context, "No records found.");
        }
        setState(() => _isLoading = false);
      });

      if (Navigator.of(context).canPop() &&
          ModalRoute.of(context)?.isCurrent != true) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      const CustomFields().showSnackbar(context, "Error applying filters: $e");
    }
  }

  /// Clears all filter criteria and refreshes the inspection list.
  void clearAllFilters() {
    setState(() {
      searchCustomerSelected = 'Select Customer';
      saveCustomerSelected = 'Select Customer';
      stockcounterselected = 'Select Stock Counter';
      tagNoController.clear();
      selectListNumberController.clear();
      inspectionReceiptNoController.clear();
      _tagNoInputController.clear();
      _clearTableData();
    });
  }

  /// Checks if any filter criteria are active.
  bool get areFiltersActive {
    return searchCustomerSelected != 'Select Customer' ||
        saveCustomerSelected != 'Select Customer' ||
        stockcounterselected != 'Select Stock Gegenwart' ||
        tagNoController.text.isNotEmpty ||
        selectListNumberController.text.isNotEmpty ||
        inspectionReceiptNoController.text.isNotEmpty;
  }

  /// Displays a modal bottom sheet with filter options for the user to select.
  void _showFilterBottomSheet() {
    String tempStockCounterSelected = stockcounterselected;
    String tempSearchCustomerSelected = searchCustomerSelected;
    String tempSaveCustomerSelected = saveCustomerSelected;
    final tempTagNoController =
        TextEditingController(text: tagNoController.text);
    final tempSelectListNumberController =
        TextEditingController(text: selectListNumberController.text);
    final tempInspectionReceiptNoController =
        TextEditingController(text: inspectionReceiptNoController.text);

    showModalBottomSheet(
      backgroundColor: themecolors().primaryColor,
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 16,
                  right: 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Options',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: themecolors().accentColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const CustomFields().buildDropdown(
                      "Search Customer Name",
                      [...searchCustomerMap.keys],
                      tempSearchCustomerSelected,
                      (val) => setModalState(
                          () => tempSearchCustomerSelected = val!),
                    ),
                    const CustomFields().buildDropdown(
                      "Stock Counter",
                      [
                        ...stockcountermap.keys
                      ],
                      tempStockCounterSelected,
                      (val) =>
                          setModalState(() => tempStockCounterSelected = val!),
                    ),
                    const SizedBox(height: 10),
                    const CustomFields().buildTextField(
                      label: "SELECT LIST NUMBER",
                      controller: tempSelectListNumberController,
                      onChanged: null,
                    ),
                    const SizedBox(height: 10),
                    const CustomFields().buildTextField(
                      label: "INSPECTION RECEIPT NO",
                      controller: tempInspectionReceiptNoController,
                      onChanged: null,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Apply Filters',
                            onPressed: () {
                              setState(() {
                                searchCustomerSelected =
                                    tempSearchCustomerSelected;
                                saveCustomerSelected = tempSaveCustomerSelected;
                                stockcounterselected = tempStockCounterSelected;
                                tagNoController.text = tempTagNoController.text;
                                selectListNumberController.text =
                                    tempSelectListNumberController.text;
                                inspectionReceiptNoController.text =
                                    tempInspectionReceiptNoController.text;
                              });
                              applyFilters();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomButton(
                            text: 'Clear Filters',
                            onPressed: () {
                              setModalState(() {
                                tempSearchCustomerSelected = 'Select Customer';
                                tempSaveCustomerSelected = 'Select Customer';
                                tempStockCounterSelected =
                                    'Select Stock Counter';
                                tempTagNoController.clear();
                                tempSelectListNumberController.clear();
                                tempInspectionReceiptNoController.clear();
                              });
                              clearAllFilters();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Clears all data from the inspection table.
  void _clearTableData() {
    setState(() {
      _tagListData.clear();
      _selectedInspectionIds.clear();
      _selectAll = true;
    });
  }

  /// Saves the inspection issue data to the server.
  Future<void> _saveInspection() async {
    if (_selectedInspectionIds.isNotEmpty &&
        saveCustomerSelected != 'Select Customer') {
      final List<String> selectedTagNumbers = _tagListData
          .where((item) => _selectedInspectionIds.contains(item['id']))
          .map((item) => item['tag_number'].toString())
          .toList();

      final Map<String, dynamic>? response =
          await _inspectionController.saveInspectionIssue(
        saveCustomerMap[saveCustomerSelected].toString(),
        selectedTagNumbers,
        context,
      );

      if (response != null && response['status'] == 200) {
        final String inspectionIssueId =
            response['data']['inspection_issue_id'];
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Inspection Issue'),
            content: Text('Inspection Issue Number: $inspectionIssueId'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ).then((_) {
          setState(() {
            _tagListData.clear();
            tagNoController.clear();
            _selectedInspectionIds.clear();
            _tagNoInputController.clear();
            saveCustomerSelected = 'Select Customer';
          });
        });
      } else {
        const CustomFields()
            .showSnackbar(context, "Failed to save inspection issue.");
      }
    } else {
      if (saveCustomerSelected == 'Select Customer') {
        const CustomFields()
            .showSnackbar(context, "Please select a customer first.");
      } else {
        const CustomFields()
            .showSnackbar(context, "Select Entry From Inspection List");
      }
    }
  }

  /// Handles keyboard events for Ctrl + S to trigger the save action.
  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = true);
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        _saveInspection();
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = false);
      }
    }
  }

  /// Builds a responsive row or column based on screen size.
  Widget buildResponsiveRow(List<Widget> children) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: child,
                ))
            .toList(),
      );
    } else {
      return Row(
        children: children
            .map((child) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: child,
                  ),
                ))
            .toList(),
      );
    }
  }

  // UI building methods

  /// Builds the main UI for the inspection screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back,
                    color: Colors.white, size: 30),
              )
            : null,
        title: Text(
          'Inspection Issue',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
        actions: [
          if (areFiltersActive && !kIsWeb)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: clearAllFilters,
            ),
          if (!kIsWeb)
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              onPressed: _showFilterBottomSheet,
            ),
        ],
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _handleKeyPress,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: themecolors().primaryColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (kIsWeb)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 16, right: 16, top: 16),
                            child: Text(
                              'Filter Options',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: themecolors().accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          buildResponsiveRow([
                            const CustomFields().buildDropdown(
                              "Search Customer Name",
                              [...searchCustomerMap.keys],
                              searchCustomerSelected,
                              (val) =>
                                  setState(() => searchCustomerSelected = val!),
                            ),
                            const CustomFields().buildDropdown(
                              "Stock Counter",
                              [
                                ...stockcountermap.keys
                              ],
                              stockcounterselected,
                              (val) =>
                                  setState(() => stockcounterselected = val!),
                            ),
                            const CustomFields().buildTextField(
                              label: "SELECT LIST NUMBER",
                              controller: selectListNumberController,
                              onChanged: null,
                            ),
                            const CustomFields().buildTextField(
                              label: "INSPECTION RECEIPT NO",
                              controller: inspectionReceiptNoController,
                              onChanged: null,
                            ),
                            SizedBox(
                              width: 150,
                              child: CustomButton(
                                text: 'Search',
                                onPressed: applyFilters,
                              ),
                            ),
                            SizedBox(
                              width: 150,
                              child: CustomButton(
                                text: 'Clear',
                                onPressed: clearAllFilters,
                              ),
                            ),
                          ]),
                        ],
                      ),
                    const Divider(),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 600;
                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: const CustomFields().buildDropdown(
                                    "Save Customer Name",
                                    [...saveCustomerMap.keys],
                                    saveCustomerSelected,
                                    (val) => setState(() {
                                      saveCustomerSelected = val!;
                                      _tagNoInputController.clear();
                                      // _clearTableData();
                                    }),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: const CustomFields().buildTextField(
                                  label: "TAG NO.",
                                  controller: _tagNoInputController,
                                  onChanged: (value) {
                                    if (_debounceTimer?.isActive ?? false) {
                                      _debounceTimer!.cancel();
                                    }
                                    _debounceTimer = Timer(
                                        const Duration(milliseconds: 500), () {
                                      final tagToSearch = value.trim();
                                      if (tagToSearch.isNotEmpty) {
                                        fetchTagByNumber(tagToSearch);
                                      } else {
                                        _clearTableData();
                                      }
                                    });
                                  },
                                  enabled:
                                      saveCustomerSelected != 'Select Customer',
                                ),
                              ),
                              const SizedBox(width: 400),
                              // Expanded(
                              //   flex: 2,
                              //   child: CustomButton(
                              //     text: "Clear Table Data",
                              //     onPressed: _clearTableData,
                              //   ),
                              // ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: CustomButton(
                                  text: "Save",
                                  onPressed: _saveInspection,
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              SizedBox(
                                width: constraints.maxWidth,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: const CustomFields().buildDropdown(
                                    "Save Customer Name",
                                    [...saveCustomerMap.keys],
                                    saveCustomerSelected,
                                    (val) => setState(() {
                                      saveCustomerSelected = val!;
                                      _tagNoInputController.clear();
                                      // _clearTableData();
                                    }),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  child: const CustomFields().buildTextField(
                                    label: "TAG NO.",
                                    controller: _tagNoInputController,
                                    onChanged: (value) {
                                      if (_debounceTimer?.isActive ?? false) {
                                        _debounceTimer!.cancel();
                                      }
                                      _debounceTimer = Timer(
                                          const Duration(milliseconds: 500),
                                          () {
                                        final tagToSearch = value.trim();
                                        if (tagToSearch.isNotEmpty) {
                                          fetchTagByNumber(tagToSearch);
                                        } else {
                                          _clearTableData();
                                        }
                                      });
                                    },
                                    enabled: saveCustomerSelected !=
                                        'Select Customer',
                                  ),
                                ),
                              ),
                              CustomButton(
                                text: "Save",
                                onPressed: _saveInspection,
                              ),
                              // CustomButton(
                              //   text: "Clear Table Data",
                              //   onPressed: _clearTableData,
                              // ),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    if (_tagListData.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Inspection List",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: themecolors().accentColor,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : Center(
                                  child: Container(
                                    decoration: BoxDecoration(
                                        border:
                                            Border.all(color: Colors.black)),
                                    child: kIsWeb
                                        ? Scrollbar(
                                            thumbVisibility: true,
                                            trackVisibility: true,
                                            controller: _horizontalScroll,
                                            child: SingleChildScrollView(
                                              controller: _horizontalScroll,
                                              scrollDirection: Axis.horizontal,
                                              child: SizedBox(
                                                  height: 250,
                                                  child: SingleChildScrollView(
                                                      child:
                                                          _buildDataTable())),
                                            ),
                                          )
                                        : SingleChildScrollView(
                                            controller: _horizontalScroll,
                                            scrollDirection: Axis.horizontal,
                                            child: _buildDataTable(),
                                          ),
                                  ),
                                ),
                          const SizedBox(height: 10),
                        ],
                      )
                    else
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text(
                            'No records found. Enter a Tag No. after selecting a customer or apply filters.',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: themecolors().accentColor,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a DataTable widget to display inspection data.
  Widget _buildDataTable() {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : DataTable(
            showCheckboxColumn: true,
            headingRowColor:
                WidgetStateProperty.all(themecolors().backgroundColor),
            horizontalMargin: kIsWeb ? 20 : 5,
            columnSpacing: kIsWeb ? 14 : 25,
            dataRowColor: WidgetStateProperty.all(Colors.white),
            border: TableBorder.all(color: Colors.black),
            columns: [
              DataColumn(
                label: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('PRO_NAME',
                        style: TextStyle(color: Colors.white))),
                onSort: (columnIndex, ascending) {},
              ),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('SUB_PRONAME',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('TAG/NONTAG',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child:
                          Text('PCS', style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child: Text('GROSSWT',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child: Text('LESSWT',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child: Text('NETWT',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child: Text('MCPERGF',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child: Text('MCFLATE',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('REMARKS',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerRight,
                      child:
                          Text('SNO', style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('SALESP',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('BOARDF',
                          style: TextStyle(color: Colors.white)))),
              const DataColumn(
                  label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('PROTY',
                          style: TextStyle(color: Colors.white)))),
            ],
            rows: _tagListData.map((tagListMap) {
              final int? itemId = tagListMap['id'];
              return DataRow(
                selected: _selectedInspectionIds.contains(itemId),
                onSelectChanged: (isSelected) {
                  setState(() {
                    if (isSelected ?? false) {
                      if (itemId != null) {
                        _selectedInspectionIds.add(itemId);
                      }
                    } else {
                      if (itemId != null) {
                        _selectedInspectionIds.remove(itemId);
                      }
                    }
                    _selectAll =
                        _selectedInspectionIds.length == _tagListData.length;
                  });
                },
                cells: [
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child: Text(tagListMap['product']?['title'] ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child:
                          Text(tagListMap['product']?['description'] ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child: Text(tagListMap['tag_number'] ?? ''))),
                  const DataCell(Align(
                      alignment: Alignment.centerRight, child: Text("1"))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                          tagListMap['gross_weight']?.toStringAsFixed(3) ??
                              ''))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                          tagListMap['less_weight']?.toStringAsFixed(3) ??
                              ''))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                          tagListMap['net_weight']?.toStringAsFixed(3) ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child:
                          Text(tagListMap['mc_per_gram']?.toString() ?? '-'))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child: Text(tagListMap['mc_flat']?.toString() ?? '-'))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child: Text(tagListMap['narration'] ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerRight,
                      child: Text(tagListMap['id']?.toString() ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child: Text(tagListMap['lotform']?['karigar']
                              ?['username'] ??
                          ''))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child:
                          Text(tagListMap['stock_counter']?['title'] ?? ''))),
                  DataCell(Align(
                      alignment: Alignment.centerLeft,
                      child:
                          Text(tagListMap['product']?['product_code'] ?? ''))),
                ],
              );
            }).toList(),
          );
  }
}
