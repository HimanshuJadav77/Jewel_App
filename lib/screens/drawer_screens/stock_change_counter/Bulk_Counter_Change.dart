import 'dart:async'; // For Timer and debouncing
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For RawKeyboardListener
import 'package:universal_html/html.dart' as html;

import '../../../controller/Bulk_counter_Change_Controller.dart';
import '../../../controller/Counter_change_Entry_Controller.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../controller/lot_tag_controller.dart'; // Added import for LotTagController
import '../../../utils/custom_button.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart';

/// Widget Name: Bulk_Counter_Change
/// Description: Displays a stock table with filtering and selection options for counter changes.
class Bulk_Counter_Change extends StatefulWidget {
  const Bulk_Counter_Change({super.key});

  @override
  _Bulk_Counter_Change_StockTablePageState createState() =>
      _Bulk_Counter_Change_StockTablePageState();
}

class _Bulk_Counter_Change_StockTablePageState
    extends State<Bulk_Counter_Change> {
  // State variables for tracking selections and filters
  List<int> selectedIndexes = []; 
  String? filterOldCounter = "Select Old Counter";
  String? filterNewCounter = "Select New Counter";
  String? filterMetal = "Select Metal"; // Not currently used
  String filterProname = "Select Product Name"; // Initialized to default
  String filterSubProname = "Select Sub Product Name"; // Initialized to default
  List<String> filterProductTypes = ["Select Product Type"];
  String? filterKarigar = "Select Karigar";
  int? newCounterIdSelected;

  // Controllers for weight filters
  final TextEditingController FRMcontroller = TextEditingController();
  final TextEditingController TOWeightcontroller = TextEditingController();
  final FocusNode _focusNode = FocusNode(); // For RawKeyboardListener
  bool _isCtrlPressed = false; // Track Ctrl key state

  // Data structures for API data
  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  Map<String, int> productMap = {};
  List<Map<String, dynamic>> productList = [];
  Map<String, int> producttypemap = {};
  List<Map<String, dynamic>> producttypelist = [];
  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  List<Map<String, dynamic>> tagListMap = [];
  List<Map<String, dynamic>> _displayedFilteredData =
      []; // New list to hold data shown in table
  List<Map<String, dynamic>> subProductList = []; // New list for sub-products
  Map<String, int> subProductMap = {}; // New map for sub-products

  Map<String, int> subproductMap = {
    "Diamond": 1,
    "Stone": 2,
    "Kalkati": 3,
    "Plane": 4,
  };

  // Debouncer and loading state
  Timer? _debounce;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getmethod();
    // Listeners for text fields, but no direct update to table
    FRMcontroller.addListener(_onFilterChanged);
    TOWeightcontroller.addListener(_onFilterChanged);

    // Add JavaScript listener for Ctrl + S in web environment
    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
          handleSave();
          print("Web: Ctrl + S intercepted, calling handleSave");
        }
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    FRMcontroller.removeListener(_onFilterChanged);
    TOWeightcontroller.removeListener(_onFilterChanged);
    FRMcontroller.dispose();
    TOWeightcontroller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Data fetching methods
  Future<void> getmethod() async {
    setState(() {
      isLoading = true;
    });
    await Future.wait([
      getstockcounter(),
      getproduct(),
      getproducttype(),
      getkarigar(),
      fetchLotlist(),
    ]);

    // No initial fetch of sub-products for the first product here,
    // as filterProname starts as "Select Product Name"
    setState(() {
      _initializeAllSelection();
      _showFilteredData(); // Call to display initial data
      isLoading = false;
    });
  }

  Future<void> fetchLotlist() async {
    List<Map<String, dynamic>> taglist =
        await BulkCounterChangeController().getTagList();
    setState(() {
      tagListMap = taglist;
      _initializeAllSelection();
      isLoading = false;
    });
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
        if (!stockcountermap.containsKey(filterOldCounter)) {
          filterOldCounter = "Select Old Counter";
        }
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching stock counter");
    }
  }

  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result =
        await LotFormController().getproduct(context);
    if (result != null) {
      setState(() {
        productList = result;
        productMap = {
          for (var item in productList)
            item["title"].toString(): item["id"] as int
        };
        // Do NOT set filterProname here to keep it "Select Product Name" initially
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching product names");
    }
  }

  Future<void> getSubProductList(int productId) async {
    List<Map<String, dynamic>>? result =
        await LotTagController().getSubProducts(context, productId);

    if (result != null) {
      setState(() {
        subProductList = result;
        subProductMap = {
          for (var item in subProductList)
            item["name"].toString(): item["id"] as int,
        };
        // Reset sub-product filter and set to first sub-product if available
        filterSubProname = 'Select Sub Product Name';
        if (subProductList.isNotEmpty) {
          filterSubProname = subProductList.first['name']?.toString() ??
              'Select Sub Product Name';
        }
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching sub-products");
      setState(() {
        subProductList = [];
        subProductMap = {};
        filterSubProname = 'Select Sub Product Name';
      });
    }
  }

  Future<void> getproducttype() async {
    List<Map<String, dynamic>>? result =
        await LotFormController().getproducttype(context);
    if (result != null) {
      setState(() {
        producttypelist = result;
        producttypemap = {
          for (var item in producttypelist)
            item["title"].toString(): item["id"] as int
        };
        filterProductTypes = ["Select Product Type"];
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching product types");
    }
  }

  Future<void> getkarigar() async {
    List<Map<String, dynamic>>? result =
        await LotFormController().getkarigar(context);
    if (result != null) {
      setState(() {
        karigarList = result;
        karigarMap = {
          for (var item in karigarList)
            item["username"].toString(): item["id"] as int
        };
        if (!karigarMap.containsKey(filterKarigar)) {
          filterKarigar = "Select Karigar";
        }
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching karigar");
    }
  }

  // Helper methods
  void _initializeAllSelection() {
    selectedIndexes = List<int>.generate(tagListMap.length, (index) => index);
  }

  // This method will now be called by the "Show" button
  void _showFilteredData() {
    setState(() {
      _displayedFilteredData = _applyFilters(); // Apply filters to get the data
      selectedIndexes.clear(); // Clear previous selections
      for (int i = 0; i < _displayedFilteredData.length; i++) {
        selectedIndexes.add(i); // Select all visible items
      }
    });
  }

  void _onFilterChanged() {
    // This method will only trigger a rebuild for the filter UI, not the table data
    setState(() {
      // No call to _applyFiltersAndSelectAllVisible() here
    });
  }

  void _clearFilters() {
    setState(() {
      filterOldCounter = "Select Old Counter";
      filterNewCounter = "Select New Counter";
      filterProname = "Select Product Name"; // Corrected to clear the filter
      filterSubProname =
          "Select Sub Product Name"; // Corrected to clear the filter
      // Clear sub-product list and map when product is cleared
      subProductList = [];
      subProductMap = {};
      filterProductTypes = ["Select Product Type"];
      filterKarigar = "Select Karigar";
      FRMcontroller.clear();
      TOWeightcontroller.clear();
      _showFilteredData(); // Apply filters and update table after clearing
    });
  }

  List<Map<String, dynamic>> _applyFilters() {
    List<String> activeProductTypes = filterProductTypes
        .where((type) => type != "Select Product Type")
        .toList();

    int? selectedProductId = productMap[filterProname];
    int? selectedSubProductId = subProductMap[filterSubProname];

    return tagListMap.where((item) {
      bool matchesOldCounter = filterOldCounter == "All Counters" ||
          (stockcountermap[filterOldCounter] != null &&
              item["stock_counter_id"] == stockcountermap[filterOldCounter]);

      bool matchesProname = filterProname == "Select Product Name" ||
          (selectedProductId != null &&
              item["product"] != null &&
              item["product"]["id"] == selectedProductId);

      bool matchesSubProname = filterSubProname == "Select Sub Product Name" ||
          (selectedSubProductId != null &&
              item["subproduct"] != null &&
              item["subproduct"]["id"] == selectedSubProductId);

      bool matchesProductType = activeProductTypes.isEmpty ||
          (item["lotform"] != null &&
              item["lotform"]["lotproducttypes"] != null &&
              (item["lotform"]["lotproducttypes"] as List).any(
                  (lotProductType) =>
                      lotProductType["product_type"] != null &&
                      lotProductType["product_type"]["title"] != null &&
                      activeProductTypes.contains(
                          lotProductType["product_type"]["title"].toString())));
      bool matchesKarigar = filterKarigar == "Select Karigar" ||
          (karigarMap[filterKarigar] != null &&
              item["lotform"] != null &&
              item["lotform"]["karigar"] != null &&
              item["lotform"]["karigar"]["id"] == karigarMap[filterKarigar]);
      final double? frmWeight = double.tryParse(
          FRMcontroller.text.isEmpty ? "0" : FRMcontroller.text);
      final double? toWeight = double.tryParse(
          TOWeightcontroller.text.isEmpty ? "999999" : TOWeightcontroller.text);
      bool matchesWeight = true;
      if (frmWeight != null &&
          (item["gross_weight"] as num?)!.toDouble() < frmWeight) {
        matchesWeight = false;
      }
      if (toWeight != null &&
          (item["gross_weight"] as num?)!.toDouble() > toWeight) {
        matchesWeight = false;
      }
      return matchesOldCounter &&
          matchesProname &&
          matchesSubProname &&
          matchesProductType &&
          matchesKarigar &&
          matchesWeight;
    }).toList();
  }

  // Unique filter options getters
  List<String> get uniqueOldCounters => [
        "All Counters",
        ...{for (var d in stockcounterlist) d["title"].toString()}
            .where((element) => element.isNotEmpty)
            .toSet()
      ];

  List<String> get uniqueNewCounters => [
        ...{for (var d in stockcounterlist) d["title"].toString()}
            .where((element) => element.isNotEmpty)
            .toSet()
      ];

  // Modified getters for product and sub-product names
  List<String> get uniqueProNames => [
        "Select Product Name", // Added default option
        ...{for (var d in productList) d["title"]?.toString() ?? ""}
            .where((element) => element.isNotEmpty)
            .toSet()
      ];

  List<String> get uniqueSubProNames {
    // Return the list of sub-products fetched for the selected product
    return [
      "Select Sub Product Name", // Added default option
      ...{for (var d in subProductList) d["name"]?.toString() ?? ""}
          .where((element) => element.isNotEmpty)
          .toSet()
    ];
  }

  List<String> get uniqueProTypes => [
        ...{for (var d in producttypelist) d["title"]?.toString() ?? ""}
            .where((element) => element.isNotEmpty)
            .toSet()
      ];

  List<String> get uniqueKarigarNames => [
        ...{for (var d in karigarList) d["username"]?.toString() ?? ""}
            .where((element) => element.isNotEmpty)
            .toSet()
      ];

  // Action methods
  Future<void> handleSave() async {
    // Validation: Check if counter is selected
    if (filterNewCounter == "Select New Counter" || filterNewCounter == null) {
      const CustomFields().showSnackbar(context, "Please select a new counter");
      return;
    }

    // Validation: Check if any item is selected
    if (selectedIndexes.isEmpty) {
      const CustomFields()
          .showSnackbar(context, "Please select at least one item");
      return;
    }

    // Validation: Check for same counter
    String newCounter = filterNewCounter!.trim().toLowerCase();
    for (int index in selectedIndexes) {
      if (index < _displayedFilteredData.length) {
        var row = _displayedFilteredData[index];
        String oldCounter = stockcounterlist
                .firstWhere(
                    (counter) => counter["id"] == row["stock_counter_id"],
                    orElse: () => {"title": ""})["title"]
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';
        if (oldCounter == newCounter) {
          const CustomFields().showSnackbar(context,
              "Cannot save: Old and New Counter are the same for selected item(s).");
          return;
        }
      }
    }

    // Collect selected IDs
    List<String> selectedIds = selectedIndexes
        .where((index) => index < _displayedFilteredData.length)
        .map((index) => _displayedFilteredData[index]["id"].toString())
        .toList();

    // Get the new counter ID
    int? newCounterId = stockcountermap[filterNewCounter];
    if (newCounterId == null) {
      const CustomFields()
          .showSnackbar(context, "Invalid new counter selected");
      return;
    }

    // Create data to send
    Map<String, dynamic> newCounterData = {
      "ids": selectedIds,
      "stock_counter_id": newCounterId.toString(),
    };

    // Call controller to save
    final controller = CounterChangeEntryController();
    Map<String, dynamic> response =
        await controller.moveProductsToNewCounter(newCounterData, context);

    // Set loading and handle response
    setState(() {
      isLoading = true;
      if (response["status"] == 200) {
        const CustomFields()
            .showSnackbar(context, "Stock counter updated successfully.");

        // Show popup with bluck_number
        String bulkCounterNumber =
            response["data"]?["bluck_number"]?.toString() ??
                "Not Found"; // Fallback
        showBulkCounterPopup(bulkCounterNumber);

        // Clear selections
        selectedIndexes.clear();
        filterNewCounter = "Select New Counter";
      }
    });
    await fetchLotlist();
    _showFilteredData(); // Refresh table after save
  }

  void showBulkCounterPopup(String counterNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Success",
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text("Bulk Counter Number: $counterNumber"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _handleKeyPress(RawKeyEvent event) {
    print(
        "Key event: ${event.logicalKey.keyLabel}, isCtrlPressed: $_isCtrlPressed");
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = true;
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        print("Ctrl + S detected, calling handleSave");
        if (_focusNode.hasFocus) {
          handleSave();
        } else {
          const CustomFields().showSnackbar(
              context, "Please focus on the form to use Ctrl + S.");
        }
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = false;
      }
    }
  }

  // UI building methods
  @override
  Widget build(BuildContext context) {
    double totalGross = 0, totalNet = 0;
    int totalPcs = 0;
    for (int i = 0; i < selectedIndexes.length; i++) {
      int originalIndex = selectedIndexes[i];
      if (originalIndex < _displayedFilteredData.length) {
        // Use _displayedFilteredData
        var row =
            _displayedFilteredData[originalIndex]; // Use _displayedFilteredData
        totalPcs += 1;
        totalGross += (row["gross_weight"] as num?)?.toDouble() ?? 0.0;
        totalNet += (row["net_weight"] as num?)?.toDouble() ?? 0.0;
      }
    }

    final bool isMobileLayout = MediaQuery.of(context).size.width < 600;
    const cf = CustomFields();
    bool? masterCheckboxTristateValue =
        _displayedFilteredData.isEmpty // Use _displayedFilteredData
            ? false
            : selectedIndexes.length ==
                    _displayedFilteredData.length // Use _displayedFilteredData
                ? true
                : selectedIndexes.isEmpty
                    ? false
                    : null;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      body: SafeArea(
        child: RawKeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          // includeTextInput: true,
          onKey: _handleKeyPress,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          children: [
                            if (kIsWeb) ..._buildFilterFields(context),
                          ],
                        ),
                        if (isMobileLayout) ...[
                          cf.buildDropdown(
                            "New Counter",
                            uniqueNewCounters,
                            filterNewCounter!,
                            (val) {
                              setState(() {
                                filterNewCounter = val;
                                for (var item in tagListMap) {
                                  item['new_stock_counter'] = val;
                                }
                                // No direct table update here
                              });
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 10),
                        Card(
                          color: themecolors().primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    // Button 1: View
                                    SizedBox(
                                      width: 100,
                                      child: CustomButton(
                                        text: "Save",
                                        onPressed: handleSave,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      width: 100,
                                      child: CustomButton(
                                        text: "View",
                                        onPressed: _showFilteredData,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    // Button 2: Clear Filters
                                    SizedBox(
                                      width: 100,
                                      child: CustomButton(
                                        fontSize: 19.7,
                                          text: "Clear",
                                          onPressed: _clearFilters),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.6,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Container(
                                    decoration:
                                        BoxDecoration(border: Border.all()),
                                    child: isLoading
                                        ? const Center(
                                            child: CircularProgressIndicator())
                                        : SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: SingleChildScrollView(
                                              child: Table(
                                                border: TableBorder.all(
                                                    color: Colors.black),
                                                columnWidths: {
                                                  0: const FixedColumnWidth(50),
                                                  for (int i = 1; i <= 10; i++)
                                                    i: const FixedColumnWidth(
                                                        120),
                                                },
                                                children: [
                                                  TableRow(
                                                    decoration: BoxDecoration(
                                                        color: themecolors()
                                                            .backgroundColor),
                                                    children: [
                                                      TableCell(
                                                        child: SizedBox(
                                                          height: 50,
                                                          child: Center(
                                                            child: Checkbox(
                                                              value:
                                                                  masterCheckboxTristateValue,
                                                              tristate: true,
                                                              onChanged: (bool?
                                                                  newValue) {
                                                                setState(() {
                                                                  selectedIndexes
                                                                      .clear();
                                                                  if (newValue ==
                                                                      true) {
                                                                    for (int i =
                                                                            0;
                                                                        i < _displayedFilteredData.length; // Use _displayedFilteredData
                                                                        i++) {
                                                                      selectedIndexes
                                                                          .add(
                                                                              i);
                                                                    }
                                                                  }
                                                                });
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      tableHeaderCell(
                                                          "Old Counter"),
                                                      tableHeaderCell(
                                                          "New Counter"),
                                                      tableHeaderCell(
                                                          "Product"),
                                                      tableHeaderCell(
                                                          "Sub Product"),
                                                      tableHeaderCell("Tag No"),
                                                      tableHeaderCell(
                                                          "Pro Type"),
                                                      tableHeaderCell("PCS"),
                                                      tableHeaderCell(
                                                          "Gross Weight"),
                                                      tableHeaderCell(
                                                          "Less Weight"),
                                                      tableHeaderCell(
                                                          "Net Weight"),
                                                    ],
                                                  ),
                                                  for (int index = 0;
                                                      index <
                                                          _displayedFilteredData
                                                              .length; // Use _displayedFilteredData
                                                      index++)
                                                    buildDataRow(index),
                                                ],
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.brown.shade400,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "TOTAL PCS: $totalPcs | GROSS WT: ${totalGross.toStringAsFixed(3)} | NET WT: ${totalNet.toStringAsFixed(3)}",
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 15),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isMobileLayout)
                Positioned(
                  bottom: 90,
                  right: 35,
                  child: FloatingActionButton(
                    mini: true,
                    backgroundColor: Colors.brown,
                    onPressed: () => showModalBottomSheet(
                      backgroundColor: themecolors().primaryColor,
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => Padding(
                        padding: MediaQuery.of(context).viewInsets,
                        child: filterBottomSheet(),
                      ),
                    ),
                    child: const Icon(Icons.filter_alt, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFilterFields(BuildContext context) {
    const cf = CustomFields();
    const double fourFieldsBreakpoint = 900;

    return [
      Row(
        children: [
          Expanded(
            child: cf.buildDropdown(
              "Old Counter*",
              uniqueOldCounters,
              filterOldCounter!,
              (val) {
                setState(() {
                  filterOldCounter = val;
                  // No direct table update here
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: cf.buildDropdown(
              "New Counter",
              uniqueNewCounters,
              filterNewCounter!,
              (val) {
                setState(() {
                  filterNewCounter = val;
                  for (var item in tagListMap) {
                    item['new_stock_counter'] = val;
                  }
                  // No direct table update here
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          if (MediaQuery.of(context).size.width >= fourFieldsBreakpoint)
            Expanded(
              child: const CustomFields().buildDropdown(
                  "Product Name", uniqueProNames, filterProname, (val) async {
                setState(() {
                  filterProname = val!;
                  filterSubProname =
                      "Select Sub Product Name"; // Reset sub-product
                  subProductList = []; // Clear sub-product list
                  subProductMap = {}; // Clear sub-product map
                });
                if (filterProname != "Select Product Name" &&
                    productMap.containsKey(val)) {
                  await getSubProductList(productMap[val]!);
                }
              }),
            )
          else
            const Expanded(child: SizedBox.shrink()),
          const SizedBox(width: 12),
          if (MediaQuery.of(context).size.width >= fourFieldsBreakpoint)
            Expanded(
              child: const CustomFields().buildDropdown(
                "Sub Product Name",
                uniqueSubProNames,
                filterSubProname,
                (val) {
                  setState(() {
                    filterSubProname = val!;
                  });
                },
                enabled: filterProname != "Select Product Name" &&
                    subProductList.isNotEmpty,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: cf.buildTextField(
                label: "FRM Weight", controller: FRMcontroller),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: cf.buildTextField(
                label: "To Weight", controller: TOWeightcontroller),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: cf.buildMultiSelectDropdown(
              "Product Type",
              uniqueProTypes,
              filterProductTypes,
              (val) {
                setState(() {
                  filterProductTypes =
                      val.isEmpty ? ["Select Product Type"] : val;
                  // No direct table update here
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: cf.buildDropdown(
              "Karigar",
              uniqueKarigarNames,
              filterKarigar!,
              (val) {
                setState(() {
                  filterKarigar = val;
                  // No direct table update here
                });
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
    ];
  }

  Widget tableHeaderCell(String label) {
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

  Widget tableDataCell(String value, {TextAlign align = TextAlign.left}) {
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

  TableRow buildDataRow(int index) {
    var row = _displayedFilteredData[index]; // Use _displayedFilteredData
    bool selected = selectedIndexes.contains(index);

    String getStockCounterTitle(int? id) {
      if (id == null) return '';
      return stockcounterlist
              .firstWhere((element) => element["id"] == id,
                  orElse: () => {"title": ""})["title"]
              ?.toString() ??
          '';
    }

    return TableRow(
      decoration: const BoxDecoration(color: Colors.white),
      children: [
        TableCell(
          child: SizedBox(
            height: 50,
            child: Center(
              child: Checkbox(
                value: selected,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      selectedIndexes.add(index);
                    } else {
                      selectedIndexes.remove(index);
                    }
                  });
                },
              ),
            ),
          ),
        ),
        tableDataCell(getStockCounterTitle(row["stock_counter_id"] as int?)),
        tableDataCell(row['new_stock_counter'] ?? ''),
        tableDataCell(row["product"]?["title"]?.toString() ?? ''),
        tableDataCell(row["subproduct"]?["name"]?.toString() ?? ''),
        // Corrected access to subproduct name
        tableDataCell(row["tag_number"]?.toString() ?? '',
            align: TextAlign.right),
        tableDataCell((row['lotform']['lotproducttypes'] as List)
            .map((e) => e['product_type']?['title'] ?? '')
            .join(', ')),
        tableDataCell("1", align: TextAlign.right),
        tableDataCell(
            (row["gross_weight"] as num?)?.toStringAsFixed(3) ?? '0.000',
            align: TextAlign.right),
        tableDataCell(
            (row["less_weight"] as num?)?.toStringAsFixed(3) ?? '0.000',
            align: TextAlign.right),
        tableDataCell(
            (row["net_weight"] as num?)?.toStringAsFixed(3) ?? '0.000',
            align: TextAlign.right),
      ],
    );
  }

  Widget filterBottomSheet() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Options',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: themecolors().accentColor),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              _buildMobileFilterFields(context),
              // Add the Show button for mobile layout
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: CustomButton(
                  text: "Show Data",
                  onPressed: () {
                    _showFilteredData();
                    Navigator.pop(
                        context); // Close bottom sheet after showing data
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Column _buildMobileFilterFields(BuildContext context) {
    const cf = CustomFields();
    return Column(
      children: [
        cf.buildDropdown(
          "Old Counter",
          uniqueOldCounters,
          filterOldCounter!,
          (val) {
            setState(() {
              filterOldCounter = val;
              // No direct table update here
            });
          },
        ),
        const CustomFields().buildDropdown(
            "Product Name", uniqueProNames, filterProname, (val) async {
          setState(() {
            filterProname = val!;
            filterSubProname = "Select Sub Product Name"; // Reset sub-product
            subProductList = []; // Clear sub-product list
            subProductMap = {}; // Clear sub-product map
          });
          if (filterProname != "Select Product Name" &&
              productMap.containsKey(val)) {
            await getSubProductList(productMap[val]!);
          }
        }),
        const CustomFields().buildDropdown(
          "Sub Product Name",
          uniqueSubProNames,
          filterSubProname,
          (val) {
            setState(() {
              filterSubProname = val!;
            });
          },
          enabled: filterProname != "Select Product Name" &&
              subProductList.isNotEmpty,
        ),
        Row(
          children: [
            Expanded(
              child: cf.buildTextField(
                  label: "FRM Weight", controller: FRMcontroller),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: cf.buildTextField(
                  label: "To Weight", controller: TOWeightcontroller),
            ),
          ],
        ),
        cf.buildMultiSelectDropdown(
          "Product Type",
          uniqueProTypes,
          filterProductTypes,
          (val) {
            setState(() {
              filterProductTypes = val.isEmpty ? ["Select Product Type"] : val;
              // No direct table update here
            });
          },
        ),
        cf.buildDropdown(
          "Karigar",
          uniqueKarigarNames,
          filterKarigar!,
          (val) {
            setState(() {
              filterKarigar = val;
              // No direct table update here
            });
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
