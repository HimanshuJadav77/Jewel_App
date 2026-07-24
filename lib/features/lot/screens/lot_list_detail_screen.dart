import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_radius.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_list_controller.dart';
import 'package:bhagwatiadmin/features/lot/screens/tag_on_lot_screen.dart';

class LotListDetail extends StatefulWidget {
  final Function(Widget) onNavigate;
  const LotListDetail({super.key, required this.onNavigate});

  @override
  State<LotListDetail> createState() => _LotListDetailState();
}

class _LotListDetailState extends State<LotListDetail> {
  List<Map<String, dynamic>> lotListMap = [];
  List<Map<String, dynamic>> filteredLotListMap = [];
  bool isLoading = true;

  final TextEditingController lotNumberController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController aacharicoController = TextEditingController();
  final TextEditingController stockCounterController = TextEditingController();
  final TextEditingController productTypeController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  DateTime? startDate;
  DateTime? endDate;

  int? _sortColumnIndex;
  bool _sortAscending = true;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    fetchLotlist();
    lotNumberController.addListener(applyFilters);
    productNameController.addListener(applyFilters);
    aacharicoController.addListener(applyFilters);
    stockCounterController.addListener(applyFilters);
    productTypeController.addListener(applyFilters);
  }

  Future<void> fetchLotlist() async {
    setState(() => isLoading = true);
    try {
      List<Map<String, dynamic>> lotlist = await LotListController().getLotList();
      if (mounted) {
        setState(() {
          lotListMap = lotlist;
          filteredLotListMap = lotlist;
          isLoading = false;
        });
        applyFilters(); 
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          lotListMap = [];
          filteredLotListMap = [];
        });
        AppSnackbar.showError(context, 'Failed to load lot data. Please try again.');
      }
    }
  }

  void applyFilters() {
    setState(() {
      filteredLotListMap = lotListMap.where((item) {
        final balPcs = (item["pieces"] as int? ?? 0) - (item["total_tags"] as int? ?? 0);
        if (balPcs == 0) return false;

        final lotNumberFilter = lotNumberController.text.toLowerCase();
        final lotNumber = item["lot_no"]?.toString().toLowerCase() ?? "";
        if (lotNumberFilter.isNotEmpty && !lotNumber.contains(lotNumberFilter)) return false;

        final productNameFilter = productNameController.text.toLowerCase();
        final productName = item["product"] is Map && item["product"]["title"] != null
            ? item["product"]["title"].toString().toLowerCase()
            : "";
        if (productNameFilter.isNotEmpty && !productName.contains(productNameFilter)) return false;

        final aacharicoFilter = aacharicoController.text.toLowerCase();
        final aacharico = item["karigar"] is Map && item["karigar"] != null && item["karigar"]["customer_name"] is String
            ? item["karigar"]["customer_name"].toString().toLowerCase()
            : "";
        if (aacharicoFilter.isNotEmpty && !aacharico.contains(aacharicoFilter)) return false;

        final stockCounterFilter = stockCounterController.text.toLowerCase();
        final stockCounter = item["stock_counter"] is Map && item["stock_counter"]["title"] != null
            ? item["stock_counter"]["title"].toString().toLowerCase()
            : "";
        if (stockCounterFilter.isNotEmpty && !stockCounter.contains(stockCounterFilter)) return false;

        final productTypeFilter = productTypeController.text.toLowerCase();
        final productType = item["lotproducttypes"] is List && item["lotproducttypes"].isNotEmpty && item["lotproducttypes"][0] is Map && item["lotproducttypes"][0]["product_type"] is Map && item["lotproducttypes"][0]["product_type"]["title"] != null
            ? item["lotproducttypes"][0]["product_type"]["title"].toString().toLowerCase()
            : "";
        if (productTypeFilter.isNotEmpty && !productType.contains(productTypeFilter)) return false;

        if (startDate != null || endDate != null) {
          final itemDate = DateTime.tryParse(item["created_at"]?.toString() ?? "");
          if (itemDate == null) return false;
          if (startDate != null && itemDate.isBefore(startDate!)) return false;
          if (endDate != null && itemDate.isAfter(endDate!.add(const Duration(days: 1)))) return false;
        }
        return true;
      }).toList();

      if (_sortColumnIndex != null) {
        _sort(_getSortField(_sortColumnIndex!), _sortColumnIndex!, _sortAscending);
      }
    });
  }

  void _sort<T>(Comparable<T> Function(Map<String, dynamic> d) getField, int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;

      filteredLotListMap.sort((a, b) {
        final aValue = getField(a);
        final bValue = getField(b);
        if (aValue == null && bValue == null) return 0;
        return ascending ? Comparable.compare(aValue, bValue) : Comparable.compare(bValue, aValue);
      });
    });
  }

  Comparable Function(Map<String, dynamic>) _getSortField(int columnIndex) {
    switch (columnIndex) {
      case 0: return (Map<String, dynamic> d) => d["id"] as int? ?? 0;
      case 1: return (Map<String, dynamic> d) => DateTime.tryParse(d["created_at"]?.toString() ?? "") ?? DateTime(2000);
      case 2: return (Map<String, dynamic> d) => d["product"] is Map ? d["product"]["product_code"] as int? ?? 0 : 0;
      case 3: return (Map<String, dynamic> d) => d["product"] is Map ? d["product"]["title"] as String? ?? "" : "";
      case 4: return (Map<String, dynamic> d) => d["lotproducttypes"] is List && d["lotproducttypes"].isNotEmpty && d["lotproducttypes"][0] is Map && d["lotproducttypes"][0]["product_type"] is Map ? d["lotproducttypes"][0]["product_type"]["title"]?.toString() ?? "N/A" : "N/A";
      case 5: return (Map<String, dynamic> d) => d["pieces"] as int? ?? 0;
      case 6: return (Map<String, dynamic> d) => d["gross_weight"] ?? 0.0;
      case 7: return (Map<String, dynamic> d) => (d["gross_weight"] ?? 0.0) - (d["less_weight"] ?? 0.0);
      case 8: return (Map<String, dynamic> d) => (d["pieces"] as int? ?? 0) - (d["total_tags"] as int? ?? 0);
      case 9: return (Map<String, dynamic> d) => (d["gross_weight"] ?? 0.0) - (d["total_gross_weight"] ?? 0.0);
      case 10: return (Map<String, dynamic> d) => (d["gross_weight"] ?? 0.0) - (d["less_weight"] ?? 0.0) - (d["total_net_weight"] ?? 0.0);
      case 11: return (Map<String, dynamic> d) => d["stock_counter"] is Map ? d["stock_counter"]["title"] as String? ?? "" : "";
      case 12: return (Map<String, dynamic> d) => d["lotproducttypes"] is List && d["lotproducttypes"].isNotEmpty && d["lotproducttypes"][0] is Map && d["lotproducttypes"][0]["product_type"] is Map ? d["lotproducttypes"][0]["product_type"]["title"]?.toString() ?? "N/A" : "N/A";
      case 13: return (Map<String, dynamic> d) => d["karigar"] is Map && d["karigar"]["customer_name"] is String ? d["karigar"]["customer_name"].toString() : "N/A";
      default: return (Map<String, dynamic> d) => "";
    }
  }

  @override
  void dispose() {
    lotNumberController.dispose();
    productNameController.dispose();
    aacharicoController.dispose();
    stockCounterController.dispose();
    productTypeController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }
  
  Future<void> selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (isStartDate ? startDate : endDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          startDate = picked;
          startDateController.text = DateFormat('dd-MM-yyyy').format(picked);
        } else {
          endDate = picked;
          endDateController.text = DateFormat('dd-MM-yyyy').format(picked);
        }
        applyFilters();
      });
    }
  }

  Widget _buildFilterPanel(bool isMobile) {
    final children = [
      AppTextField(label: 'Lot Number', controller: lotNumberController),
      AppTextField(label: 'Product Name', controller: productNameController),
      AppTextField(label: 'Aacharico', controller: aacharicoController),
      AppTextField(label: 'Stock Counter', controller: stockCounterController),
      AppTextField(label: 'Product Type', controller: productTypeController),
      AppTextField(
        label: 'Start Date', 
        controller: startDateController, 
        readOnly: true, 
        onTap: () => selectDate(context, true),
        suffixIcon: const Icon(Icons.calendar_today, size: 20),
      ),
      AppTextField(
        label: 'End Date', 
        controller: endDateController, 
        readOnly: true, 
        onTap: () => selectDate(context, false),
        suffixIcon: const Icon(Icons.calendar_today, size: 20),
      ),
    ];

    if (isMobile) {
      return Column(
        children: children.map((c) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.s16), child: c)).toList(),
      );
    } else {
      return Wrap(
        spacing: AppSpacing.s16,
        runSpacing: AppSpacing.s16,
        children: children.map((c) => SizedBox(width: 200, child: c)).toList(),
      );
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r24)),
          ),
          padding: AppSpacing.p24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filters', style: AppTypography.h3),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  child: _buildFilterPanel(true),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: "Apply Filter",
                  onPressed: () {
                    Navigator.pop(context);
                    applyFilters();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lot List Details'),
        leading: !kIsWeb ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back),
        ) : null,
        actions: [
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterBottomSheet(context),
            ),
          if (!isMobile)
            IconButton(
              icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
              onPressed: () => setState(() => _showFilters = !_showFilters),
              tooltip: 'Toggle Filters',
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (!isMobile && _showFilters)
                  Padding(
                    padding: AppSpacing.p24,
                    child: AppCard(
                      padding: AppSpacing.p24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Filters', style: AppTypography.title),
                              AppButton.text(
                                label: 'Clear All',
                                onPressed: () {
                                  lotNumberController.clear();
                                  productNameController.clear();
                                  aacharicoController.clear();
                                  stockCounterController.clear();
                                  productTypeController.clear();
                                  startDateController.clear();
                                  endDateController.clear();
                                  startDate = null;
                                  endDate = null;
                                  applyFilters();
                                },
                              )
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _buildFilterPanel(false),
                        ],
                      ),
                    ),
                  ),
                
                Expanded(
                  child: filteredLotListMap.isEmpty
                      ? Center(child: Text('No lots with pending pieces available.', style: AppTypography.subtitle))
                      : AppDataTable(
                          columns: const [
                            "Lot Number", "Lot Date", "Product Code", "Product Name", 
                            "Product Type", "Lot Pieces", "Lot Gross Weight", "Lot Net Weight", 
                            "Balance Pieces", "Balance Gross Wt", "Balance Net Wt", 
                            "Stock Counter", "Stock Type", "Aacharico"
                          ],
                          data: filteredLotListMap.map((item) => {
                            "Lot Number": item["lot_no"]?.toString() ?? "N/A",
                            "Lot Date": item["created_at"] != null ? DateFormat("dd-MM-yyyy").format(DateTime.parse(item["created_at"])) : "N/A",
                            "Product Code": item["product"] is Map ? item["product"]["product_code"]?.toString() ?? "N/A" : "N/A",
                            "Product Name": item["product"] is Map ? item["product"]["title"]?.toString() ?? "N/A" : "N/A",
                            "Product Type": item["lotproducttypes"] is List && item["lotproducttypes"].isNotEmpty && item["lotproducttypes"][0] is Map && item["lotproducttypes"][0]["product_type"] is Map ? item["lotproducttypes"][0]["product_type"]["title"]?.toString() ?? "N/A" : "N/A",
                            "Lot Pieces": item["pieces"]?.toString() ?? "0",
                            "Lot Gross Weight": (item["gross_weight"])?.toStringAsFixed(3) ?? "0.000",
                            "Lot Net Weight": ((item["gross_weight"] ?? 0.0) - (item["less_weight"] ?? 0.0)).toStringAsFixed(3),
                            "Balance Pieces": ((item["pieces"] as int? ?? 0) - (item["total_tags"] as int? ?? 0)).toString(),
                            "Balance Gross Wt": ((item["gross_weight"] ?? 0.0) - (item["total_gross_weight"] ?? 0.0)).toStringAsFixed(3),
                            "Balance Net Wt": ((item["gross_weight"] ?? 0.0) - (item["less_weight"] ?? 0.0) - (item["total_net_weight"] ?? 0.0)).toStringAsFixed(3),
                            "Stock Counter": item["stock_counter"] is Map ? item["stock_counter"]["title"]?.toString() ?? "N/A" : "N/A",
                            "Stock Type": item["lotproducttypes"] is List && item["lotproducttypes"].isNotEmpty && item["lotproducttypes"][0] is Map && item["lotproducttypes"][0]["product_type"] is Map ? item["lotproducttypes"][0]["product_type"]["title"]?.toString() ?? "N/A" : "N/A",
                            "Aacharico": item["karigar"] is Map && item["karigar"]["customer_name"] is String ? item["karigar"]["customer_name"].toString() : "N/A",
                          }).toList(),
                          sortColumnIndex: _sortColumnIndex,
                          sortAscending: _sortAscending,
                          onSort: (columnIndex, ascending) {
                             _sort(_getSortField(columnIndex), columnIndex, ascending);
                          },
                          onRowTap: (index) {
                            widget.onNavigate(Lot_Tag_Form(
                              lotData: filteredLotListMap[index],
                              onNavigateBack: () => widget.onNavigate(LotListDetail(onNavigate: widget.onNavigate)),
                            ));
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
