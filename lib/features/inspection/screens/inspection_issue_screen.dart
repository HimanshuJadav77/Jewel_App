import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_html/html.dart' as html;

import 'package:bhagwatiadmin/features/inspection/controllers/inspection_issue_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';

class Inspection extends StatefulWidget {
  const Inspection({super.key});

  @override
  State<Inspection> createState() => _InspectionState();
}

class _InspectionState extends State<Inspection> {
  final TextEditingController _tagNoInputController = TextEditingController();
  final tagNoController = TextEditingController();
  final selectListNumberController = TextEditingController();
  final inspectionReceiptNoController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FocusNode _focusNode = FocusNode();

  String searchCustomerSelected = 'Select Customer';
  String saveCustomerSelected = 'Select Customer';
  Map<String, int> searchCustomerMap = {};
  Map<String, int> saveCustomerMap = {};
  List<Map<String, dynamic>> searchCustomerList = [];
  List<Map<String, dynamic>> saveCustomerList = [];

  String stockcounterselected = 'Select Stock Counter';
  final Set<int> _selectedInspectionIds = {};
  final List<Map<String, dynamic>> _tagListData = [];
  bool _isLoading = false;
  bool _selectAll = true;
  bool _isCtrlPressed = false;
  Timer? _debounceTimer;

  List<Map<String, dynamic>> inspectionList = [];
  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];

  final inspectionIssueController _inspectionController = inspectionIssueController();

  Future<void> getstockcounter() async {
    List<Map<String, dynamic>>? result = await LotFormController().getstockcounter(context);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        stockcounterlist = result;
        stockcountermap = {
          for (var item in stockcounterlist) item["title"].toString(): item["id"] as int
        };
        stockcountermap['Select Stock Counter'] = 0;
      });
    } else {
      AppSnackbar.showError(context, "Error fetching stock counter");
    }
  }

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

  @override
  void dispose() {
    tagNoController.dispose();
    _tagNoInputController.dispose();
    selectListNumberController.dispose();
    inspectionReceiptNoController.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void getMethod() {
    getSearchCustomer();
    getSaveCustomer();
    getstockcounter();
  }

  Future<void> getSearchCustomer() async {
    final result = await _inspectionController.getCustome(context);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        searchCustomerList = result;
        searchCustomerMap = {
          for (var item in searchCustomerList) item["customer_name"].toString(): item["id"] as int
        };
        searchCustomerMap['Select Customer'] = 0;
      });
    } else {
      AppSnackbar.showError(context, "Error fetching search customers");
    }
  }

  Future<void> getSaveCustomer() async {
    final result = await _inspectionController.getCustome(context);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        saveCustomerList = result;
        saveCustomerMap = {
          for (var item in saveCustomerList) item["customer_name"].toString(): item["id"] as int
        };
        saveCustomerMap['Select Customer'] = 0;
      });
    } else {
      AppSnackbar.showError(context, "Error fetching save customers");
    }
  }

  Future<void> fetchTagByNumber(String tagNumber) async {
    if (saveCustomerSelected == 'Select Customer') {
      AppSnackbar.showWarning(context, "Please select a customer first.");
      _tagNoInputController.clear();
      return;
    }

    if (_tagListData.any((element) => element['tag_number'] == tagNumber)) {
      AppSnackbar.showWarning(context, "Tag already added.");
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
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (response != null && response['status'] == 200 && response['data'] is List) {
        final List<dynamic> dataList = response['data'];
        for (var tagData in dataList) {
          if (tagData is Map<String, dynamic> && tagData.isNotEmpty) {
            final Map<String, dynamic> formattedTagData = _formatTagData(tagData);
            if (!_tagListData.any((element) => element['tag_number'] == formattedTagData['tag_number'])) {
              _tagListData.add(formattedTagData);
              if (formattedTagData['id'] != null) {
                _selectedInspectionIds.add(formattedTagData['id']);
              }
            }
          }
        }
        if (_tagListData.isEmpty) {
          AppSnackbar.showWarning(context, "No tag found with this number.");
        }
      } else {
        AppSnackbar.showWarning(context, "No tag found with this number.");
      }
      _tagNoInputController.clear();
    });
  }

  Map<String, dynamic> _formatTagData(Map<String, dynamic> tagData) {
    return {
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
        'karigar': {'username': tagData['lotform']?['karigar']?['username'] ?? ''}
      },
      'stock_counter': {'title': tagData['stock_counter']?['title'] ?? ''},
    };
  }

  Future<void> applyFilters() async {
    setState(() => _isLoading = true);
    final enteredTag = tagNoController.text.trim();
    final enteredListNumber = selectListNumberController.text.trim();
    final enteredInspectionReceiptNo = inspectionReceiptNoController.text.trim();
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
        inspectionReceiptNumber: enteredInspectionReceiptNo.isNotEmpty ? enteredInspectionReceiptNo : null,
        stockCounterId: stockCounterId,
      );

      setState(() {
        _clearTableData();

        if (response != null && response['status'] == 200 && response['data'] is List) {
          inspectionList = List<Map<String, dynamic>>.from(response['data']);
          for (var tagData in inspectionList) {
            if (tagData.isNotEmpty) {
              final Map<String, dynamic> formattedTagData = _formatTagData(tagData);
              if (!_tagListData.any((element) => element['tag_number'] == formattedTagData['tag_number'])) {
                _tagListData.add(formattedTagData);
                if (formattedTagData['id'] != null) {
                  _selectedInspectionIds.add(formattedTagData['id']);
                }
              }
            }
          }
        } else {
          inspectionList = [];
          AppSnackbar.showInfo(context, "No records found.");
        }
        _isLoading = false;
      });

      if (!mounted) return;
      if (Navigator.of(context).canPop() && ModalRoute.of(context)?.isCurrent != true) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackbar.showError(context, "Error applying filters: $e");
    }
  }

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

  bool get areFiltersActive {
    return searchCustomerSelected != 'Select Customer' ||
        saveCustomerSelected != 'Select Customer' ||
        stockcounterselected != 'Select Stock Counter' ||
        tagNoController.text.isNotEmpty ||
        selectListNumberController.text.isNotEmpty ||
        inspectionReceiptNoController.text.isNotEmpty;
  }

  void _showFilterBottomSheet() {
    String tempStockCounterSelected = stockcounterselected;
    String tempSearchCustomerSelected = searchCustomerSelected;
    String tempSaveCustomerSelected = saveCustomerSelected;
    final tempTagNoController = TextEditingController(text: tagNoController.text);
    final tempSelectListNumberController = TextEditingController(text: selectListNumberController.text);
    final tempInspectionReceiptNoController = TextEditingController(text: inspectionReceiptNoController.text);

    showModalBottomSheet(
      backgroundColor: AppColors.surface,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: AppSpacing.s16,
                  right: AppSpacing.s16,
                  top: AppSpacing.s16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Options',
                      style: AppTypography.h3,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppDropdown(
                      label: "Search Customer Name",
                      items: [...searchCustomerMap.keys],
                      value: tempSearchCustomerSelected,
                      onChanged: (val) => setModalState(() => tempSearchCustomerSelected = val!),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppDropdown(
                      label: "Stock Counter",
                      items: [...stockcountermap.keys],
                      value: tempStockCounterSelected,
                      onChanged: (val) => setModalState(() => tempStockCounterSelected = val!),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppTextField(
                      label: "SELECT LIST NUMBER",
                      controller: tempSelectListNumberController,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppTextField(
                      label: "INSPECTION RECEIPT NO",
                      controller: tempInspectionReceiptNoController,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Apply Filters',
                            onPressed: () {
                              setState(() {
                                searchCustomerSelected = tempSearchCustomerSelected;
                                saveCustomerSelected = tempSaveCustomerSelected;
                                stockcounterselected = tempStockCounterSelected;
                                tagNoController.text = tempTagNoController.text;
                                selectListNumberController.text = tempSelectListNumberController.text;
                                inspectionReceiptNoController.text = tempInspectionReceiptNoController.text;
                              });
                              applyFilters();
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        Expanded(
                          child: AppButton.outlined(
                            label: 'Clear Filters',
                            onPressed: () {
                              setModalState(() {
                                tempSearchCustomerSelected = 'Select Customer';
                                tempSaveCustomerSelected = 'Select Customer';
                                tempStockCounterSelected = 'Select Stock Counter';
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
                    const SizedBox(height: AppSpacing.s24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _clearTableData() {
    setState(() {
      _tagListData.clear();
      _selectedInspectionIds.clear();
      _selectAll = true;
    });
  }

  Future<void> _saveInspection() async {
    if (_selectedInspectionIds.isNotEmpty && saveCustomerSelected != 'Select Customer') {
      final List<String> selectedTagNumbers = _tagListData
          .where((item) => _selectedInspectionIds.contains(item['id']))
          .map((item) => item['tag_number'].toString())
          .toList();

      final Map<String, dynamic>? response = await _inspectionController.saveInspectionIssue(
        saveCustomerMap[saveCustomerSelected].toString(),
        selectedTagNumbers,
        context,
      );
      if (!mounted) return;

      if (response != null && response['status'] == 200) {
        final String inspectionIssueId = response['data']['inspection_issue_id'].toString();
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text('Inspection Issue', style: AppTypography.h3),
            content: Text('Inspection Issue Number: $inspectionIssueId', style: AppTypography.body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close', style: AppTypography.body.copyWith(color: AppColors.primary)),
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
        AppSnackbar.showError(context, "Failed to save inspection issue.");
      }
    } else {
      if (saveCustomerSelected == 'Select Customer') {
        AppSnackbar.showWarning(context, "Please select a customer first.");
      } else {
        AppSnackbar.showWarning(context, "Select Entry From Inspection List");
      }
    }
  }

  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft || event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = true);
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        _saveInspection();
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft || event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back, color: AppColors.textLight, size: 24),
              )
            : null,
        title: Text(
          'Inspection Issue',
          style: AppTypography.h3.copyWith(color: AppColors.textLight),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          if (areFiltersActive && !kIsWeb)
            IconButton(
              icon: const Icon(Icons.clear, color: AppColors.textLight),
              onPressed: clearAllFilters,
            ),
          if (!kIsWeb)
            IconButton(
              icon: const Icon(Icons.filter_list, color: AppColors.textLight),
              onPressed: _showFilterBottomSheet,
            ),
        ],
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _handleKeyPress,
        child: Padding(
          padding: AppSpacing.p16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (kIsWeb) ...[
                AppCard(
                  padding: AppSpacing.p16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Filter Options', style: AppTypography.h3),
                      const SizedBox(height: AppSpacing.s16),
                      if (isWide)
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown(
                                label: "Search Customer",
                                items: [...searchCustomerMap.keys],
                                value: searchCustomerSelected,
                                onChanged: (val) => setState(() => searchCustomerSelected = val!),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: AppDropdown(
                                label: "Stock Counter",
                                items: [...stockcountermap.keys],
                                value: stockcounterselected,
                                onChanged: (val) => setState(() => stockcounterselected = val!),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: AppTextField(
                                label: "List Number",
                                controller: selectListNumberController,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: AppTextField(
                                label: "Receipt No",
                                controller: inspectionReceiptNoController,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            AppButton(label: 'Search', onPressed: applyFilters),
                            const SizedBox(width: AppSpacing.s12),
                            AppButton.outlined(label: 'Clear', onPressed: clearAllFilters),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppDropdown(
                              label: "Search Customer Name",
                              items: [...searchCustomerMap.keys],
                              value: searchCustomerSelected,
                              onChanged: (val) => setState(() => searchCustomerSelected = val!),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            AppDropdown(
                              label: "Stock Counter",
                              items: [...stockcountermap.keys],
                              value: stockcounterselected,
                              onChanged: (val) => setState(() => stockcounterselected = val!),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            AppTextField(
                              label: "SELECT LIST NUMBER",
                              controller: selectListNumberController,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            AppTextField(
                              label: "INSPECTION RECEIPT NO",
                              controller: inspectionReceiptNoController,
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AppButton.outlined(label: 'Clear', onPressed: clearAllFilters),
                                const SizedBox(width: AppSpacing.s12),
                                AppButton(label: 'Search', onPressed: applyFilters),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
              AppCard(
                padding: AppSpacing.p16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 3,
                            child: AppDropdown(
                              label: "Save Customer Name",
                              items: [...saveCustomerMap.keys],
                              value: saveCustomerSelected,
                              onChanged: (val) => setState(() {
                                saveCustomerSelected = val!;
                                _tagNoInputController.clear();
                              }),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            flex: 3,
                            child: AppTextField(
                              label: "TAG NO.",
                              controller: _tagNoInputController,
                              enabled: saveCustomerSelected != 'Select Customer',
                              onChanged: (value) {
                                if (_debounceTimer?.isActive ?? false) {
                                  _debounceTimer!.cancel();
                                }
                                _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                                  final tagToSearch = value.trim();
                                  if (tagToSearch.isNotEmpty) {
                                    fetchTagByNumber(tagToSearch);
                                  } else {
                                    _clearTableData();
                                  }
                                });
                              },
                            ),
                          ),
                          const Spacer(flex: 4),
                          AppButton(
                            label: "Save",
                            icon: Icons.save,
                            onPressed: _saveInspection,
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppDropdown(
                            label: "Save Customer Name",
                            items: [...saveCustomerMap.keys],
                            value: saveCustomerSelected,
                            onChanged: (val) => setState(() {
                              saveCustomerSelected = val!;
                              _tagNoInputController.clear();
                            }),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          AppTextField(
                            label: "TAG NO.",
                            controller: _tagNoInputController,
                            enabled: saveCustomerSelected != 'Select Customer',
                            onChanged: (value) {
                              if (_debounceTimer?.isActive ?? false) {
                                _debounceTimer!.cancel();
                              }
                              _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                                final tagToSearch = value.trim();
                                if (tagToSearch.isNotEmpty) {
                                  fetchTagByNumber(tagToSearch);
                                } else {
                                  _clearTableData();
                                }
                              });
                            },
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppButton(
                              label: "Save",
                              icon: Icons.save,
                              onPressed: _saveInspection,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: AppCard(
                  padding: AppSpacing.p0,
                  child: _tagListData.isNotEmpty
                      ? _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : AppDataTable(
                              columns: const [
                                "PRO_NAME",
                                "SUB_PRONAME",
                                "TAG/NONTAG",
                                "PCS",
                                "GROSSWT",
                                "LESSWT",
                                "NETWT",
                                "MCPERGF",
                                "MCFLATE",
                                "REMARKS",
                                "SNO",
                                "SALESP",
                                "BOARDF",
                                "PROTY",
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
                                      _selectAll = _selectedInspectionIds.length == _tagListData.length;
                                    });
                                  },
                                  cells: [
                                    DataCell(Text(tagListMap['product']?['title'] ?? '')),
                                    DataCell(Text(tagListMap['product']?['description'] ?? '')),
                                    DataCell(Text(tagListMap['tag_number'] ?? '')),
                                    const DataCell(Text("1")),
                                    DataCell(Text(tagListMap['gross_weight']?.toStringAsFixed(3) ?? '')),
                                    DataCell(Text(tagListMap['less_weight']?.toStringAsFixed(3) ?? '')),
                                    DataCell(Text(tagListMap['net_weight']?.toStringAsFixed(3) ?? '')),
                                    DataCell(Text(tagListMap['mc_per_gram']?.toString() ?? '-')),
                                    DataCell(Text(tagListMap['mc_flat']?.toString() ?? '-')),
                                    DataCell(Text(tagListMap['narration'] ?? '')),
                                    DataCell(Text(tagListMap['id']?.toString() ?? '')),
                                    DataCell(Text(tagListMap['lotform']?['karigar']?['username'] ?? '')),
                                    DataCell(Text(tagListMap['stock_counter']?['title'] ?? '')),
                                    DataCell(Text(tagListMap['product']?['product_code'] ?? '')),
                                  ],
                                );
                              }).toList(),
                            )
                      : Center(
                          child: Text(
                            'No records found. Enter a Tag No. after selecting a customer or apply filters.',
                            style: AppTypography.subtitle,
                            textAlign: TextAlign.center,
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
}
