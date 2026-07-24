import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_html/html.dart' as html;

import 'package:bhagwatiadmin/features/stock/controllers/counter_change_entry_controller.dart';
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

class CounterChangeEntry extends StatefulWidget {
  const CounterChangeEntry({super.key});

  @override
  _CounterChangeEntryState createState() => _CounterChangeEntryState();
}

class _CounterChangeEntryState extends State<CounterChangeEntry> {
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController tagNoController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isCtrlPressed = false;
  List<Map<String, dynamic>> apiTableData = [];
  int? selectedInspectionId;
  List<String> idsOfTag = [];
  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  String stockcounterselected = 'Select Stock Counter';
  double totalGross = 0;
  double totalNet = 0;
  int totalPcs = 0;
  Timer? _debounce;
  bool selectAll = true;

  @override
  void initState() {
    super.initState();
    getstockcounter();

    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
          _saveForm();
        }
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.dispose();
    remarksController.dispose();
    tagNoController.dispose();
    super.dispose();
  }

  Future<void> getstockcounter() async {
    List<Map<String, dynamic>>? result = await LotFormController().getstockcounter(context);
    if (result != null && mounted) {
      setState(() {
        stockcounterlist = result;
        stockcountermap = {
          for (var item in stockcounterlist) item["title"].toString(): item["id"] as int
        };
      });
    } else {
      if (mounted) AppSnackbar.showError(context, "Error fetching stock counter");
    }
  }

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

  Future<void> _fetchTagData(String tag) async {
    if (tag.isEmpty) return;

    if (stockcounterselected == 'Select Stock Counter') {
      AppSnackbar.showWarning(context, "Please select NEW COUNTER before entering tag.");
      return;
    }

    Map<String, dynamic> response = await inspectionIssueController().getTagList(tag);
    if (response["status"] == 200 && response["data"] != null && mounted) {
      var data = response["data"];
      bool alreadyExists = apiTableData.any((e) => e["tagno"] == tag);

      if (!alreadyExists) {
        final int? newCounterId = stockcountermap[stockcounterselected];
        final int tagId = data["id"];
        String oldCounter = data["stock_counter"]?["title"]?.toString().trim().toLowerCase() ?? '';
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
            AppSnackbar.showWarning(context, "⚠️ Tag not selected: Old and New Counter are the same.");
          }
        });
      } else {
        AppSnackbar.showInfo(context, "Tag already exists in the list.");
      }
    }
  }

  void _onTagNoChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 100), () {
      _fetchTagData(value);
    });
  }

  void _updateNewCounter(String? newValue) {
    setState(() {
      stockcounterselected = newValue ?? 'Select Stock Counter';
      for (var row in apiTableData) {
        row["new_counter"] = stockcounterselected;
        row["new_counter_id"] = stockcountermap[stockcounterselected];
      }
    });
  }

  Future<void> _saveForm() async {
    if (stockcounterselected == 'Select Stock Counter') {
      AppSnackbar.showWarning(context, "Please select a new stock counter.");
      return;
    }

    if (apiTableData.isEmpty || idsOfTag.isEmpty || !apiTableData.any((row) => row["selected"] == true)) {
      AppSnackbar.showWarning(context, "Please select at least one tag to save.");
      return;
    }

    for (var row in apiTableData.where((row) => row["selected"] == true)) {
      String oldCounter = row["old_counter"].toString().trim().toLowerCase();
      String newCounter = stockcounterselected.trim().toLowerCase();
      if (oldCounter == newCounter) {
        AppSnackbar.showError(context, "Cannot save: Old and New Counter are the same for selected tag(s).");
        return;
      }
    }

    Map<String, dynamic> response = await CounterChangeEntryController().moveProductsToNewCounter({
      "ids": idsOfTag.where((id) => apiTableData.firstWhere((row) => row["id"].toString() == id)["selected"] == true).toList(),
      "stock_counter_id": stockcountermap[stockcounterselected]?.toString(),
    }, context);

    if (mounted) {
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

          String bulkCounterNumber = response["data"]?["bluck_number"]?.toString() ?? "Not Found";
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success),
                    const SizedBox(width: AppSpacing.s8),
                    Text("Success!", style: AppTypography.title),
                  ],
                ),
                content: Text("Counter change no: $bulkCounterNumber", style: AppTypography.body),
                actions: <Widget>[
                  AppButton(
                    label: "OK",
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            },
          );
        }
      });
    }
  }

  void _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = true;
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        if (_focusNode.hasFocus && apiTableData.any((row) => row["selected"] == true)) {
          _saveForm();
        } else if (!_focusNode.hasFocus) {
          AppSnackbar.showInfo(context, "Please focus on the form to use Ctrl + S.");
        } else {
          AppSnackbar.showWarning(context, "Please select at least one tag to save.");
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
    final screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _handleKeyPress,
          child: Padding(
            padding: AppSpacing.p16,
            child: AppCard(
              padding: AppSpacing.p16,
              child: Column(
                children: [
                  _buildTopSection(isMobile),
                  const SizedBox(height: AppSpacing.s16),
                  Expanded(child: _buildTableSection()),
                  const SizedBox(height: AppSpacing.s16),
                  if (apiTableData.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: "Save (Ctrl + S)",
                        icon: Icons.save,
                        onPressed: _saveForm,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                  ],
                  _buildTotalsBox(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          AppDropdown<String>(
            label: "NEW COUNTER*",
            value: stockcounterselected,
            items: ['Select Stock Counter', ...stockcountermap.keys].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: _updateNewCounter,
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            label: "TAG-NO*",
            controller: tagNoController,
            onChanged: _onTagNoChanged,
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            label: "Remarks",
            controller: remarksController,
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppDropdown<String>(
            label: "NEW COUNTER*",
            value: stockcounterselected,
            items: ['Select Stock Counter', ...stockcountermap.keys].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: _updateNewCounter,
          ),
        ),
        const SizedBox(width: AppSpacing.s16),
        Expanded(
          child: AppTextField(
            label: "TAG-NO*",
            controller: tagNoController,
            onChanged: _onTagNoChanged,
          ),
        ),
        const SizedBox(width: AppSpacing.s16),
        Expanded(
          child: AppTextField(
            label: "Remarks",
            controller: remarksController,
          ),
        ),
      ],
    );
  }

  Widget _buildTableSection() {
    return AppDataTable(
      columns: const [
        "OLD COUNTER",
        "NEW COUNTER",
        "PRODUCT",
        "TAGNO",
        "PROTYPE",
        "PCS",
        "GROSSWT",
      ],
      rows: apiTableData.reversed.map((row) {
        return DataRow(
          selected: row["selected"] ?? false,
          onSelectChanged: (value) {
            if (value != null) {
              setState(() {
                row["selected"] = value;
                selectAll = apiTableData.every((e) => e["selected"] == true);
                _calculateTotals();
              });
            }
          },
          cells: [
            DataCell(Text(row["old_counter"]?.toString() ?? '')),
            DataCell(Text(row["new_counter"]?.toString() ?? '')),
            DataCell(Text(row["product"]?.toString() ?? '')),
            DataCell(Text(row["tagno"]?.toString() ?? '')),
            DataCell(Text(row["protype"]?.toString() ?? '')),
            DataCell(Text(row["pcs"]?.toString() ?? '0')),
            DataCell(Text((row["grosswt"] as num).toStringAsFixed(3))),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildTotalsBox() {
    return Container(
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
    );
  }
}
