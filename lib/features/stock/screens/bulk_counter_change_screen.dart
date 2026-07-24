import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_html/html.dart' as html;

import 'package:bhagwatiadmin/features/stock/controllers/bulk_counter_change_controller.dart';
import 'package:bhagwatiadmin/features/stock/controllers/counter_change_entry_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_tag_controller.dart';

import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';

class Bulk_Counter_Change extends StatefulWidget {
  const Bulk_Counter_Change({super.key});

  @override
  _Bulk_Counter_Change_StockTablePageState createState() => _Bulk_Counter_Change_StockTablePageState();
}

class _Bulk_Counter_Change_StockTablePageState extends State<Bulk_Counter_Change> {
  List<int> selectedIndexes = []; 
  String? filterOldCounter = "Select Old Counter";
  String? filterNewCounter = "Select New Counter";
  String filterProname = "Select Product Name"; 
  String filterSubProname = "Select Sub Product Name"; 
  List<String> filterProductTypes = ["Select Product Type"];
  String? filterKarigar = "Select Karigar";
  int? newCounterIdSelected;

  final TextEditingController FRMcontroller = TextEditingController();
  final TextEditingController TOWeightcontroller = TextEditingController();
  final FocusNode _focusNode = FocusNode(); 
  bool _isCtrlPressed = false; 

  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  Map<String, int> productMap = {};
  List<Map<String, dynamic>> productList = [];
  Map<String, int> producttypemap = {};
  List<Map<String, dynamic>> producttypelist = [];
  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  List<Map<String, dynamic>> tagListMap = [];
  List<Map<String, dynamic>> _displayedFilteredData = []; 
  List<Map<String, dynamic>> subProductList = []; 
  Map<String, int> subProductMap = {}; 

  Timer? _debounce;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getmethod();
    FRMcontroller.addListener(_onFilterChanged);
    TOWeightcontroller.addListener(_onFilterChanged);

    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
          handleSave();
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

    if (mounted) {
      setState(() {
        _initializeAllSelection();
        _showFilteredData();
        isLoading = false;
      });
    }
  }

  Future<void> fetchLotlist() async {
    List<Map<String, dynamic>> taglist = await BulkCounterChangeController().getTagList();
    if (mounted) {
      setState(() {
        tagListMap = taglist;
        _initializeAllSelection();
        isLoading = false;
      });
    }
  }

  Future<void> getstockcounter() async {
    List<Map<String, dynamic>>? result = await LotFormController().getstockcounter(context);
    if (result != null && mounted) {
      setState(() {
        stockcounterlist = result;
        stockcountermap = { for (var item in stockcounterlist) item["title"].toString(): item["id"] as int };
        if (!stockcountermap.containsKey(filterOldCounter)) {
          filterOldCounter = "Select Old Counter";
        }
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching stock counter");
    }
  }

  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result = await LotFormController().getproduct(context);
    if (result != null && mounted) {
      setState(() {
        productList = result;
        productMap = { for (var item in productList) item["title"].toString(): item["id"] as int };
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching product names");
    }
  }

  Future<void> getSubProductList(int productId) async {
    List<Map<String, dynamic>>? result = await LotTagController().getSubProducts(context, productId);

    if (result != null && mounted) {
      setState(() {
        subProductList = result;
        subProductMap = { for (var item in subProductList) item["name"].toString(): item["id"] as int };
        filterSubProname = 'Select Sub Product Name';
        if (subProductList.isNotEmpty) {
          filterSubProname = subProductList.first['name']?.toString() ?? 'Select Sub Product Name';
        }
      });
    } else {
      if (mounted) {
        AppSnackbar.showError(context, "Error fetching sub-products");
        setState(() {
          subProductList = [];
          subProductMap = {};
          filterSubProname = 'Select Sub Product Name';
        });
      }
    }
  }

  Future<void> getproducttype() async {
    List<Map<String, dynamic>>? result = await LotFormController().getproducttype(context);
    if (result != null && mounted) {
      setState(() {
        producttypelist = result;
        producttypemap = { for (var item in producttypelist) item["title"].toString(): item["id"] as int };
        filterProductTypes = ["Select Product Type"];
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching product types");
    }
  }

  Future<void> getkarigar() async {
    List<Map<String, dynamic>>? result = await LotFormController().getkarigar(context);
    if (result != null && mounted) {
      setState(() {
        karigarList = result;
        karigarMap = { for (var item in karigarList) item["username"].toString(): item["id"] as int };
        if (!karigarMap.containsKey(filterKarigar)) {
          filterKarigar = "Select Karigar";
        }
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching karigar");
    }
  }

  void _initializeAllSelection() {
    selectedIndexes = List<int>.generate(tagListMap.length, (index) => index);
  }

  void _showFilteredData() {
    setState(() {
      _displayedFilteredData = _applyFilters();
      selectedIndexes.clear();
      for (int i = 0; i < _displayedFilteredData.length; i++) {
        selectedIndexes.add(i); 
      }
    });
  }

  void _onFilterChanged() {
    setState(() {});
  }

  void _clearFilters() {
    setState(() {
      filterOldCounter = "Select Old Counter";
      filterNewCounter = "Select New Counter";
      filterProname = "Select Product Name"; 
      filterSubProname = "Select Sub Product Name"; 
      subProductList = [];
      subProductMap = {};
      filterProductTypes = ["Select Product Type"];
      filterKarigar = "Select Karigar";
      FRMcontroller.clear();
      TOWeightcontroller.clear();
      _showFilteredData(); 
    });
  }

  List<Map<String, dynamic>> _applyFilters() {
    List<String> activeProductTypes = filterProductTypes.where((type) => type != "Select Product Type").toList();

    int? selectedProductId = productMap[filterProname];
    int? selectedSubProductId = subProductMap[filterSubProname];

    return tagListMap.where((item) {
      bool matchesOldCounter = filterOldCounter == "Select Old Counter" || filterOldCounter == "All Counters" ||
          (stockcountermap[filterOldCounter] != null && item["stock_counter_id"] == stockcountermap[filterOldCounter]);

      bool matchesProname = filterProname == "Select Product Name" ||
          (selectedProductId != null && item["product"] != null && item["product"]["id"] == selectedProductId);

      bool matchesSubProname = filterSubProname == "Select Sub Product Name" ||
          (selectedSubProductId != null && item["subproduct"] != null && item["subproduct"]["id"] == selectedSubProductId);

      bool matchesProductType = activeProductTypes.isEmpty ||
          (item["lotform"] != null && item["lotform"]["lotproducttypes"] != null &&
              (item["lotform"]["lotproducttypes"] as List).any((lotProductType) =>
                  lotProductType["product_type"] != null && lotProductType["product_type"]["title"] != null &&
                  activeProductTypes.contains(lotProductType["product_type"]["title"].toString())));

      bool matchesKarigar = filterKarigar == "Select Karigar" ||
          (karigarMap[filterKarigar] != null && item["lotform"] != null && item["lotform"]["karigar"] != null &&
              item["lotform"]["karigar"]["id"] == karigarMap[filterKarigar]);

      final double? frmWeight = double.tryParse(FRMcontroller.text.isEmpty ? "0" : FRMcontroller.text);
      final double? toWeight = double.tryParse(TOWeightcontroller.text.isEmpty ? "999999" : TOWeightcontroller.text);
      bool matchesWeight = true;
      if (frmWeight != null && (item["gross_weight"] as num?)!.toDouble() < frmWeight) {
        matchesWeight = false;
      }
      if (toWeight != null && (item["gross_weight"] as num?)!.toDouble() > toWeight) {
        matchesWeight = false;
      }
      return matchesOldCounter && matchesProname && matchesSubProname && matchesProductType && matchesKarigar && matchesWeight;
    }).toList();
  }

  List<String> get uniqueOldCounters => [
    "Select Old Counter",
    "All Counters",
    ...{for (var d in stockcounterlist) d["title"].toString()}.where((element) => element.isNotEmpty).toSet()
  ];

  List<String> get uniqueNewCounters => [
    "Select New Counter",
    ...{for (var d in stockcounterlist) d["title"].toString()}.where((element) => element.isNotEmpty).toSet()
  ];

  List<String> get uniqueProNames => [
    "Select Product Name",
    ...{for (var d in productList) d["title"]?.toString() ?? ""}.where((element) => element.isNotEmpty).toSet()
  ];

  List<String> get uniqueSubProNames {
    return [
      "Select Sub Product Name",
      ...{for (var d in subProductList) d["name"]?.toString() ?? ""}.where((element) => element.isNotEmpty).toSet()
    ];
  }

  List<String> get uniqueProTypes => [
    ...{for (var d in producttypelist) d["title"]?.toString() ?? ""}.where((element) => element.isNotEmpty).toSet()
  ];

  List<String> get uniqueKarigarNames => [
    ...{for (var d in karigarList) d["username"]?.toString() ?? ""}.where((element) => element.isNotEmpty).toSet()
  ];

  Future<void> handleSave() async {
    if (filterNewCounter == "Select New Counter" || filterNewCounter == null) {
      AppSnackbar.showWarning(context, "Please select a new counter");
      return;
    }

    if (selectedIndexes.isEmpty) {
      AppSnackbar.showWarning(context, "Please select at least one item");
      return;
    }

    String newCounter = filterNewCounter!.trim().toLowerCase();
    for (int index in selectedIndexes) {
      if (index < _displayedFilteredData.length) {
        var row = _displayedFilteredData[index];
        String oldCounter = stockcounterlist.firstWhere(
                (counter) => counter["id"] == row["stock_counter_id"],
            orElse: () => {"title": ""})["title"]?.toString().trim().toLowerCase() ?? '';
        if (oldCounter == newCounter) {
          AppSnackbar.showError(context, "Cannot save: Old and New Counter are the same for selected item(s).");
          return;
        }
      }
    }

    List<String> selectedIds = selectedIndexes
        .where((index) => index < _displayedFilteredData.length)
        .map((index) => _displayedFilteredData[index]["id"].toString())
        .toList();

    int? newCounterId = stockcountermap[filterNewCounter];
    if (newCounterId == null) {
      AppSnackbar.showError(context, "Invalid new counter selected");
      return;
    }

    Map<String, dynamic> newCounterData = {
      "ids": selectedIds,
      "stock_counter_id": newCounterId.toString(),
    };

    final controller = CounterChangeEntryController();
    Map<String, dynamic> response = await controller.moveProductsToNewCounter(newCounterData, context);

    if (mounted) {
      setState(() {
        isLoading = true;
        if (response["status"] == 200) {
          AppSnackbar.showSuccess(context, "Stock counter updated successfully.");

          String bulkCounterNumber = response["data"]?["bluck_number"]?.toString() ?? "Not Found";
          showBulkCounterPopup(bulkCounterNumber);

          selectedIndexes.clear();
          filterNewCounter = "Select New Counter";
        }
      });
      await fetchLotlist();
      _showFilteredData();
    }
  }

  void showBulkCounterPopup(String counterNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: AppSpacing.s8),
              Text("Success", style: AppTypography.title),
            ],
          ),
          content: Text("Bulk Counter Number: $counterNumber", style: AppTypography.body),
          actions: [
            AppButton(
              label: "OK",
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  void _handleKeyPress(KeyEvent event) {
      if (event is KeyDownEvent) {
        if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
            event.logicalKey == LogicalKeyboardKey.controlRight) {
          _isCtrlPressed = true;
        }
        if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
          if (_focusNode.hasFocus) {
            handleSave();
          } else {
            AppSnackbar.showInfo(context, "Please focus on the form to use Ctrl + S.");
          }
        }
      } else if (event is KeyUpEvent) {
        if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
            event.logicalKey == LogicalKeyboardKey.controlRight) {
          _isCtrlPressed = false;
        }
      }
    }

    @override
    Widget build(BuildContext context) {
      int totalPcs = 0;
      double totalGross = 0.0;
      double totalNet = 0.0;

      for (int originalIndex in selectedIndexes) {
        if (originalIndex < _displayedFilteredData.length) {
          var row = _displayedFilteredData[originalIndex];
          totalPcs += 1;
          totalGross += (row["gross_weight"] as num?)?.toDouble() ?? 0.0;
          totalNet += (row["net_weight"] as num?)?.toDouble() ?? 0.0;
        }
      }

      final bool isMobileLayout = MediaQuery.of(context).size.width < 600;

      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: KeyboardListener(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _handleKeyPress,
          child: Stack(
            children: [
              Padding(
                padding: AppSpacing.p16,
                child: Column(
                  children: [
                    if (kIsWeb) ..._buildFilterFields(context),
                    if (isMobileLayout) ...[
                      AppDropdown<String>(
                        label: "New Counter",
                        value: filterNewCounter,
                        items: uniqueNewCounters.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (val) {
                          if(val != null) {
                            setState(() {
                              filterNewCounter = val;
                              for (var item in tagListMap) {
                                item['new_stock_counter'] = val;
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                    Expanded(
                      child: AppCard(
                        padding: AppSpacing.p16,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AppButton(
                                  label: "Save (Ctrl+S)",
                                  icon: Icons.save,
                                  onPressed: handleSave,
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                AppButton.secondary(
                                  label: "Show Data",
                                  icon: Icons.search,
                                  onPressed: _showFilteredData,
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                AppButton.outlined(
                                  label: "Clear",
                                  icon: Icons.clear,
                                  onPressed: _clearFilters,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Expanded(
                              child: isLoading
                                  ? const Center(child: CircularProgressIndicator())
                                  : AppDataTable(
                                      columns: const [
                                        "OLD COUNTER",
                                        "NEW COUNTER",
                                        "PRODUCT",
                                        "SUB PRODUCT",
                                        "TAG NO",
                                        "PRO TYPE",
                                        "PCS",
                                        "GROSS WT",
                                        "LESS WT",
                                        "NET WT",
                                      ],
                                      rows: _displayedFilteredData.asMap().entries.map((entry) {
                                        int index = entry.key;
                                        var row = entry.value;
                                        bool selected = selectedIndexes.contains(index);

                                        String getStockCounterTitle(int? id) {
                                          if (id == null) return '';
                                          return stockcounterlist.firstWhere((element) => element["id"] == id, orElse: () => {"title": ""})["title"]?.toString() ?? '';
                                        }

                                        return DataRow(
                                          selected: selected,
                                          onSelectChanged: (val) {
                                            if (val != null) {
                                              setState(() {
                                                if (val) {
                                                  selectedIndexes.add(index);
                                                } else {
                                                  selectedIndexes.remove(index);
                                                }
                                              });
                                            }
                                          },
                                          cells: [
                                            DataCell(Text(getStockCounterTitle(row["stock_counter_id"] as int?))),
                                            DataCell(Text(row['new_stock_counter'] ?? '')),
                                            DataCell(Text(row["product"]?["title"]?.toString() ?? '')),
                                            DataCell(Text(row["subproduct"]?["name"]?.toString() ?? '')),
                                            DataCell(Text(row["tag_number"]?.toString() ?? '')),
                                            DataCell(Text((row['lotform']['lotproducttypes'] as List).map((e) => e['product_type']?['title'] ?? '').join(', '))),
                                            DataCell(Text("1")),
                                            DataCell(Text((row["gross_weight"] as num?)?.toStringAsFixed(3) ?? '0.000')),
                                            DataCell(Text((row["less_weight"] as num?)?.toStringAsFixed(3) ?? '0.000')),
                                            DataCell(Text((row["net_weight"] as num?)?.toStringAsFixed(3) ?? '0.000')),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Container(
                              padding: AppSpacing.p16,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Text("TOTAL PCS: $totalPcs", style: AppTypography.subtitle.copyWith(color: AppColors.textLight)),
                                  Text("GROSS WT: ${totalGross.toStringAsFixed(3)}", style: AppTypography.subtitle.copyWith(color: AppColors.textLight)),
                                  Text("NET WT: ${totalNet.toStringAsFixed(3)}", style: AppTypography.subtitle.copyWith(color: AppColors.textLight)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isMobileLayout)
                Positioned(
                  bottom: 90,
                  right: 35,
                  child: FloatingActionButton(
                    mini: true,
                    backgroundColor: AppColors.primary,
                    onPressed: () => showModalBottomSheet(
                      backgroundColor: AppColors.background,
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
    const double fourFieldsBreakpoint = 900;

    return [
      Row(
        children: [
          Expanded(
            child: AppDropdown<String>(
              label: "Old Counter*",
              value: filterOldCounter,
              items: uniqueOldCounters.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if(val != null) setState(() => filterOldCounter = val);
              },
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: AppDropdown<String>(
              label: "New Counter",
              value: filterNewCounter,
              items: uniqueNewCounters.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    filterNewCounter = val;
                    for (var item in tagListMap) {
                      item['new_stock_counter'] = val;
                    }
                  });
                }
              },
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          if (MediaQuery.of(context).size.width >= fourFieldsBreakpoint)
            Expanded(
              child: AppDropdown<String>(
                label: "Product Name",
                value: filterProname,
                items: uniqueProNames.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) async {
                  if (val != null) {
                    setState(() {
                      filterProname = val;
                      filterSubProname = "Select Sub Product Name"; 
                      subProductList = []; 
                      subProductMap = {}; 
                    });
                    if (filterProname != "Select Product Name" && productMap.containsKey(val)) {
                      await getSubProductList(productMap[val]!);
                    }
                  }
                },
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
          const SizedBox(width: AppSpacing.s12),
          if (MediaQuery.of(context).size.width >= fourFieldsBreakpoint)
            Expanded(
              child: AppDropdown<String>(
                label: "Sub Product Name",
                value: filterSubProname,
                items: uniqueSubProNames.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => filterSubProname = val);
                },
                // disabled if product is not selected or subproducts empty
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
      const SizedBox(height: AppSpacing.s12),
      Row(
        children: [
          Expanded(
            child: AppTextField(
              label: "FRM Weight",
              controller: FRMcontroller,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: AppTextField(
              label: "To Weight",
              controller: TOWeightcontroller,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            // AppDropdown currently doesn't natively support multiselect out of the box in the simplified version, but if needed, we keep it as a standard dropdown or adapt it.
            // Using a single select dropdown for now, or you could implement multi-select logic.
            // We'll fallback to a regular dropdown for Product Type in this refactor, or you can build a custom MultiSelect if AppDropdown allows it.
            child: AppDropdown<String>(
              label: "Product Type",
              value: filterProductTypes.isNotEmpty ? filterProductTypes.first : "Select Product Type",
              items: ["Select Product Type", ...uniqueProTypes].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => filterProductTypes = [val]);
              },
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: AppDropdown<String>(
              label: "Karigar",
              value: filterKarigar,
              items: ["Select Karigar", ...uniqueKarigarNames].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => filterKarigar = val);
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s16),
    ];
  }

  Widget filterBottomSheet() {
    return Padding(
      padding: AppSpacing.p16,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filter Options', style: AppTypography.h3),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            ..._buildMobileFilterFields(context),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: "Show Data",
                  onPressed: () {
                    _showFilteredData();
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMobileFilterFields(BuildContext context) {
    return [
      AppDropdown<String>(
        label: "Old Counter",
        value: filterOldCounter,
        items: uniqueOldCounters.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) {
          if (val != null) setState(() => filterOldCounter = val);
        },
      ),
      const SizedBox(height: AppSpacing.s12),
      AppDropdown<String>(
        label: "Product Name",
        value: filterProname,
        items: uniqueProNames.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) async {
          if (val != null) {
            setState(() {
              filterProname = val;
              filterSubProname = "Select Sub Product Name";
              subProductList = [];
              subProductMap = {};
            });
            if (filterProname != "Select Product Name" && productMap.containsKey(val)) {
              await getSubProductList(productMap[val]!);
            }
          }
        },
      ),
      const SizedBox(height: AppSpacing.s12),
      AppDropdown<String>(
        label: "Sub Product Name",
        value: filterSubProname,
        items: uniqueSubProNames.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) {
          if (val != null) setState(() => filterSubProname = val);
        },
      ),
      const SizedBox(height: AppSpacing.s12),
      Row(
        children: [
          Expanded(
            child: AppTextField(
              label: "FRM Weight",
              controller: FRMcontroller,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: AppTextField(
              label: "To Weight",
              controller: TOWeightcontroller,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s12),
      AppDropdown<String>(
        label: "Product Type",
        value: filterProductTypes.isNotEmpty ? filterProductTypes.first : "Select Product Type",
        items: ["Select Product Type", ...uniqueProTypes].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) {
          if (val != null) setState(() => filterProductTypes = [val]);
        },
      ),
      const SizedBox(height: AppSpacing.s12),
      AppDropdown<String>(
        label: "Karigar",
        value: filterKarigar,
        items: ["Select Karigar", ...uniqueKarigarNames].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) {
          if (val != null) setState(() => filterKarigar = val);
        },
      ),
      const SizedBox(height: AppSpacing.s16),
    ];
  }
}
