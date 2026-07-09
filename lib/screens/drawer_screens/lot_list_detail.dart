import 'package:bhagwatiadmin/screens/dashboard/dashboard.dart';
import 'package:bhagwatiadmin/utils/custom_button.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:bhagwatiadmin/controller/lot_list_controller.dart';
import '../../service/network_service.dart';
import 'tag_on_lot.dart';

/// A StatefulWidget that displays detailed information about lots in a tabular format
/// with filters shown in a bottom sheet on mobile and below the table on web.
/// Selecting a row navigates to the Lot_Tag_Form page within the Dash screen's body.
class LotListDetail extends StatefulWidget {
  final Function(Widget) onNavigate; // Callback for navigation
  const LotListDetail({super.key, required this.onNavigate});

  @override
  State<LotListDetail> createState() => _LotListDetailState();
}

class _LotListDetailState extends State<LotListDetail> {
  /// List containing lot data fetched from the API.
  List<Map<String, dynamic>> lotListMap = [];

  /// Filtered list based on user input.
  List<Map<String, dynamic>> filteredLotListMap = [];

  /// Flag indicating whether data is currently being loaded.
  bool isLoading = true;

  /// Controllers for filter text fields.
  final TextEditingController lotNumberController = TextEditingController();
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController aacharicoController = TextEditingController();
  final TextEditingController stockCounterController = TextEditingController();
  final TextEditingController productTypeController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  /// Scroll controllers for the table.
  final ScrollController _scrollBottomController = ScrollController();
  final ScrollController _scrollVerticalController = ScrollController();

  /// Selected date range for filtering by Lot Date.
  DateTime? startDate;
  DateTime? endDate;

  // Sorting state variables
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    fetchLotlist();
    lotNumberController.addListener(applyFilters);
    productNameController.addListener(applyFilters);
    aacharicoController.addListener(applyFilters);
    stockCounterController.addListener(applyFilters);
    productTypeController.addListener(applyFilters);
    // Debug scroll position for horizontal scrollbar
    _scrollBottomController.addListener(() {
      print(
          "Horizontal scroll position: ${_scrollBottomController.position.pixels}");
    });
  }

  /// Fetches the list of lots from the API and updates the UI state.
  Future<void> fetchLotlist() async {
    setState(() => isLoading = true);
    try {
      List<Map<String, dynamic>> lotlist =
          await LotListController().getLotList();
      setState(() {
        lotListMap = lotlist;
        filteredLotListMap = lotlist;
        isLoading = false;
      });
      applyFilters(); // Apply filters initially to exclude balPcs == 0
    } catch (e) {
      print("Error fetching lot list: $e");
      setState(() {
        isLoading = false;
        lotListMap = [];
        filteredLotListMap = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Failed to load lot data. Please try again.')),
      );
    }
  }

  /// Applies filters to lotListMap based on user input.
  void applyFilters() {
    setState(() {
      filteredLotListMap = lotListMap.where((item) {
        // Exclude lots where balance pieces (pieces - total_tags) is 0
        final balPcs =
            (item["pieces"] as int? ?? 0) - (item["total_tags"] as int? ?? 0);
        if (balPcs == 0) {
          return false;
        }

        final lotNumberFilter = lotNumberController.text.toLowerCase();
        final lotNumber = item["lot_no"]?.toString().toLowerCase() ?? "";
        if (lotNumberFilter.isNotEmpty &&
            !lotNumber.contains(lotNumberFilter)) {
          return false;
        }

        final productNameFilter = productNameController.text.toLowerCase();
        final productName =
            item["product"] is Map && item["product"]["title"] != null
                ? item["product"]["title"].toString().toLowerCase()
                : "";
        if (productNameFilter.isNotEmpty &&
            !productName.contains(productNameFilter)) {
          return false;
        }

        final aacharicoFilter = aacharicoController.text.toLowerCase();
        final aacharico = item["karigar"] is Map &&
                item["karigar"] != null &&
                item["karigar"]["customer_name"] is String
            ? item["karigar"]["customer_name"].toString().toLowerCase()
            : "";
        if (aacharicoFilter.isNotEmpty &&
            !aacharico.contains(aacharicoFilter)) {
          return false;
        }

        final stockCounterFilter = stockCounterController.text.toLowerCase();
        final stockCounter = item["stock_counter"] is Map &&
                item["stock_counter"]["title"] != null
            ? item["stock_counter"]["title"].toString().toLowerCase()
            : "";
        if (stockCounterFilter.isNotEmpty &&
            !stockCounter.contains(stockCounterFilter)) {
          return false;
        }

        final productTypeFilter = productTypeController.text.toLowerCase();
        final productType = item["lotproducttypes"] is List &&
                item["lotproducttypes"].isNotEmpty &&
                item["lotproducttypes"][0] is Map &&
                item["lotproducttypes"][0]["product_type"] is Map &&
                item["lotproducttypes"][0]["product_type"]["title"] != null
            ? item["lotproducttypes"][0]["product_type"]["title"]
                .toString()
                .toLowerCase()
            : "";
        if (productTypeFilter.isNotEmpty &&
            !productType.contains(productTypeFilter)) {
          return false;
        }

        if (startDate != null || endDate != null) {
          final itemDate =
              DateTime.tryParse(item["created_at"]?.toString() ?? "");
          if (itemDate == null) return false;
          if (startDate != null && itemDate.isBefore(startDate!)) {
            return false;
          }
          if (endDate != null &&
              itemDate.isAfter(endDate!.add(const Duration(days: 1)))) {
            return false;
          }
        }
        return true;
      }).toList();

      // Re-apply sorting after filtering
      if (_sortColumnIndex != null) {
        _sort(_getSortField(_sortColumnIndex!), _sortColumnIndex!,
            _sortAscending);
      }
    });
  }

  /// Shows a date picker and updates the selected date.
  Future<void> selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: themecolors().accentColor,
              onPrimary: themecolors().primaryColor,
              onSurface: themecolors().primaryColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  foregroundColor: themecolors().accentColor),
            ),
          ),
          child: child!,
        );
      },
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

  // Generic sorting function
  void _sort<T>(
    Comparable<T> Function(Map<String, dynamic> d) getField,
    int columnIndex,
    bool ascending,
  ) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;

      filteredLotListMap.sort((a, b) {
        final aValue = getField(a);
        final bValue = getField(b);

        if (aValue == null && bValue == null) return 0;

        return ascending
            ? Comparable.compare(aValue, bValue)
            : Comparable.compare(bValue, aValue);
      });
    });
  }

  // Helper to get the field extraction function for sorting based on column index
  Comparable Function(Map<String, dynamic>) _getSortField(int columnIndex) {
    switch (columnIndex) {
      case 0: // Lot Number
        return (Map<String, dynamic> d) => d["id"] as int? ?? 0;
      case 1: // Lot Date
        return (Map<String, dynamic> d) =>
            DateTime.tryParse(d["created_at"]?.toString() ?? "") ??
            DateTime(2000);
      case 2: // Product Code
        return (Map<String, dynamic> d) =>
            d["product"] is Map ? d["product"]["product_code"] as int? ?? 0 : 0;
      case 3: // Product Name
        return (Map<String, dynamic> d) =>
            d["product"] is Map ? d["product"]["title"] as String? ?? "" : "";
      case 4: // Product Type
        return (Map<String, dynamic> d) => d["lotproducttypes"] is List &&
                d["lotproducttypes"].isNotEmpty &&
                d["lotproducttypes"][0] is Map &&
                d["lotproducttypes"][0]["product_type"] is Map
            ? d["lotproducttypes"][0]["product_type"]["title"]?.toString() ??
                "N/A"
            : "N/A";
      case 5: // Lot Pieces
        return (Map<String, dynamic> d) => d["pieces"] as int? ?? 0;
      case 6: // Lot Gross Weight
        return (Map<String, dynamic> d) => d["gross_weight"]  ?? 0.0;
      case 7: // Lot Net Weight
        return (Map<String, dynamic> d) =>
            (d["gross_weight"]  ?? 0.0) -
            (d["less_weight"]  ?? 0.0);
      case 8: // Balance Pieces
        return (Map<String, dynamic> d) =>
            (d["pieces"] as int? ?? 0) - (d["total_tags"] as int? ?? 0);
      case 9: // Balance Gross Weight
        return (Map<String, dynamic> d) =>
            (d["gross_weight"]  ?? 0.0) -
            (d["total_gross_weight"]  ?? 0.0);
      case 10: // Balance Net Weight
        return (Map<String, dynamic> d) =>
            (d["gross_weight"]  ?? 0.0) -
            (d["less_weight"]  ?? 0.0) -
            (d["total_net_weight"]  ?? 0.0);
      case 11: // Stock Counter
        return (Map<String, dynamic> d) => d["stock_counter"] is Map
            ? d["stock_counter"]["title"] as String? ?? ""
            : "";
      case 12: // Stock Type
        return (Map<String, dynamic> d) => d["lotproducttypes"] is List &&
                d["lotproducttypes"].isNotEmpty &&
                d["lotproducttypes"][0] is Map &&
                d["lotproducttypes"][0]["product_type"] is Map
            ? d["lotproducttypes"][0]["product_type"]["title"]?.toString() ??
                "N/A"
            : "N/A";
      case 13: // Aacharico
        return (Map<String, dynamic> d) =>
            d["karigar"] is Map && d["karigar"]["customer_name"] is String
                ? d["karigar"]["customer_name"].toString()
                : "N/A";
      default:
        return (Map<String, dynamic> d) => "";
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
    _scrollBottomController.dispose();
    _scrollVerticalController.dispose();
    super.dispose();
  }

  /// Shows filters in a bottom sheet for mobile screens.
  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: themecolors().primaryColor,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filters',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: themecolors().accentColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    buildResponsiveRow([
                      _buildFilterTextField('Lot Number', lotNumberController),
                      _buildFilterTextField(
                          'Product Name', productNameController),
                      _buildFilterTextField('Aacharico', aacharicoController),
                      _buildFilterTextField(
                          'Stock Counter', stockCounterController),
                      _buildFilterTextField(
                          'Product Type', productTypeController),
                    ]),
                    const SizedBox(height: 16),
                    buildResponsiveRow([
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField(
                              'Start Date',
                              startDateController,
                              startDate,
                              (picked) {
                                setState(() {
                                  startDate = picked;
                                  startDateController.text =
                                      DateFormat('dd-MM-yyyy').format(picked);
                                  applyFilters();
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildDateField(
                              'End Date',
                              endDateController,
                              endDate,
                              (picked) {
                                setState(() {
                                  endDate = picked;
                                  endDateController.text =
                                      DateFormat('dd-MM-yyyy').format(picked);
                                  applyFilters();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 16),
                    CustomButton(
                        text: "Apply Filter",
                        onPressed: () {
                          Navigator.pop(context);
                          applyFilters();
                        }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const double maxWebTableWidth = 1600.0;

    return Scaffold(
      backgroundColor: themecolors().primaryColor.withValues(alpha: .6),
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back,
                    color: Colors.white, size: 30),
              )
            : null,
        title: Text(
          'Lot List Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20.0,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
        actions: kIsWeb
            ? null
            : [
                IconButton(
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () => _showFilterBottomSheet(context),
                ),
              ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (kIsWeb) ...[
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filters',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: themecolors().accentColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        buildResponsiveRow([
                          _buildFilterTextField(
                              'Lot Number', lotNumberController),
                          _buildFilterTextField(
                              'Product Name', productNameController),
                          _buildFilterTextField(
                              'Aacharico', aacharicoController),
                          _buildFilterTextField(
                              'Stock Counter', stockCounterController),
                          _buildFilterTextField(
                              'Product Type', productTypeController),
                          _buildDateField(
                            'Start Date',
                            startDateController,
                            startDate,
                            (picked) {
                              setState(() {
                                startDate = picked;
                                startDateController.text =
                                    DateFormat('dd-MM-yyyy').format(picked);
                                applyFilters();
                              });
                            },
                          ),
                          _buildDateField(
                            'End Date',
                            endDateController,
                            endDate,
                            (picked) {
                              setState(() {
                                endDate = picked;
                                endDateController.text =
                                    DateFormat('dd-MM-yyyy').format(picked);
                                applyFilters();
                              });
                            },
                          ),
                        ]),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: filteredLotListMap.isEmpty
                      ? Center(
                          child: Text(
                            'No lots with pending pieces available.',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Card(
                            color: themecolors().primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                    maxWidth: maxWebTableWidth),
                                child: _buildDataTable(context),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  /// Builds a responsive row or column based on platform.
  Widget buildResponsiveRow(List<Widget> children) {
    if (kIsWeb) {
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
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: child,
                ))
            .toList(),
      );
    }
  }

  /// Builds a styled text field for filters.
  Widget _buildFilterTextField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.poppins(color: Colors.white),
      cursorColor: themecolors().accentColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: themecolors().accentColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
      ),
    );
  }

  /// Builds a date input field with a date picker dialog.
  Widget _buildDateField(
    String label,
    TextEditingController controller,
    DateTime? date,
    Function(DateTime) onDatePicked,
  ) {
    return TextFormField(
      readOnly: true,
      controller: controller,
      style: GoogleFonts.poppins(color: Colors.white),
      cursorColor: themecolors().accentColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: themecolors().accentColor),
        suffixIcon:
            Icon(Icons.calendar_today, color: themecolors().accentColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: themecolors().accentColor),
        ),
      ),
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: themecolors().accentColor,
                  onPrimary: themecolors().primaryColor,
                  onSurface: themecolors().primaryColor,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                      foregroundColor: themecolors().accentColor),
                ),
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          onDatePicked(pickedDate);
        }
      },
    );
  }

  /// Builds a responsive data table displaying lot information with scrollbars on right and bottom.
  Widget _buildDataTable(BuildContext context) {
    return Scrollbar(
      controller: _scrollVerticalController,
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        controller: _scrollVerticalController,
        scrollDirection: Axis.vertical,
        child: Scrollbar(
          controller: _scrollBottomController,
          thumbVisibility: true,
          trackVisibility: true,
          scrollbarOrientation: ScrollbarOrientation.bottom,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _scrollBottomController,
            child: DataTable(
              showCheckboxColumn: false,
              sortColumnIndex: _sortColumnIndex,
              sortAscending: _sortAscending,
              headingRowColor:
                  WidgetStateProperty.all(themecolors().primaryColor),
              dataRowColor:
                  WidgetStateProperty.all(Theme.of(context).canvasColor),
              border: TableBorder.all(color: Colors.black),
              columnSpacing: 12.0,
              horizontalMargin: 8.0,
              columns: [
                DataColumn(
                  label: const Text("Lot Number",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["id"] as int? ?? 0, columnIndex, ascending),
                ),
                DataColumn(
                  label: const Text("Lot Date",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                      (d) =>
                          DateTime.tryParse(
                              d["created_at"]?.toString() ?? "") ??
                          DateTime(2000),
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Product Code",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["product"] is Map
                          ? d["product"]["product_code"].toString()
                          : 0,
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Product Name",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["product"] is Map
                          ? d["product"]["title"] as String? ?? ""
                          : "",
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Product Type",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                    (d) => d["lotproducttypes"] is List &&
                            d["lotproducttypes"].isNotEmpty &&
                            d["lotproducttypes"][0] is Map &&
                            d["lotproducttypes"][0]["product_type"] is Map
                        ? d["lotproducttypes"][0]["product_type"]["title"]
                                ?.toString() ??
                            "N/A"
                        : "N/A",
                    columnIndex,
                    ascending,
                  ),
                ),
                DataColumn(
                  label: const Text("Lot Pieces",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["pieces"] as int? ?? 0, columnIndex, ascending),
                ),
                DataColumn(
                  label: const Text("Lot Gross Weight",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["gross_weight"]  ?? 0.0,
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Lot Net Weight",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) =>
                          (d["gross_weight"]  ?? 0.0) -
                          (d["less_weight"]  ?? 0.0),
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Balance Pieces",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) =>
                          (d["pieces"] as int? ?? 0) -
                          (d["total_tags"] as int? ?? 0),
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Balance Gross Weight",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) =>
                          (d["gross_weight"]  ?? 0.0) -
                          (d["total_gross_weight"]  ?? 0.0),
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Balance Net Weight",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  numeric: true,
                  onSort: (columnIndex, ascending) => _sort(
                      (d) =>
                          (d["gross_weight"]  ?? 0.0) -
                          (d["less_weight"]  ?? 0.0) -
                          (d["total_net_weight"]  ?? 0.0),
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Stock Counter",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                      (d) => d["stock_counter"] is Map
                          ? d["stock_counter"]["title"] as String? ?? ""
                          : "",
                      columnIndex,
                      ascending),
                ),
                DataColumn(
                  label: const Text("Stock Type",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                    (d) => d["lotproducttypes"] is List &&
                            d["lotproducttypes"].isNotEmpty &&
                            d["lotproducttypes"][0] is Map &&
                            d["lotproducttypes"][0]["product_type"] is Map
                        ? d["lotproducttypes"][0]["product_type"]["title"]
                                ?.toString() ??
                            "N/A"
                        : "N/A",
                    columnIndex,
                    ascending,
                  ),
                ),
                DataColumn(
                  label: const Text("Aacharico",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      )),
                  onSort: (columnIndex, ascending) => _sort(
                    (d) => d["karigar"] is Map &&
                            d["karigar"]["customer_name"] is String
                        ? d["karigar"]["customer_name"].toString()
                        : "N/A",
                    columnIndex,
                    ascending,
                  ),
                ),
              ],
              rows: filteredLotListMap.map((item) {
                return DataRow(
                    onSelectChanged: (selected) {
                      if (selected == true) {
                        widget.onNavigate(Lot_Tag_Form(
                          lotData: item,
                          onNavigateBack: () => widget.onNavigate(LotListDetail(
                            onNavigate: widget.onNavigate,
                          )),
                        ));
                      }
                    },
                    cells: [
                      DataCell(Text(item["lot_no"]?.toString() ?? "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          item["created_at"] != null
                              ? DateFormat("dd-MM-yyyy")
                                  .format(DateTime.parse(item["created_at"]))
                              : "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          item["product"] is Map
                              ? item["product"]["product_code"]?.toString() ??
                                  "N/A"
                              : "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          item["product"] is Map
                              ? item["product"]["title"]?.toString() ?? "N/A"
                              : "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                        item["lotproducttypes"] is List &&
                                item["lotproducttypes"].isNotEmpty &&
                                item["lotproducttypes"][0] is Map &&
                                item["lotproducttypes"][0]["product_type"]
                                    is Map
                            ? item["lotproducttypes"][0]["product_type"]
                                        ["title"]
                                    ?.toString() ??
                                "N/A"
                            : "N/A",
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14.0,
                        ),
                      )),
                      DataCell(Text(item["pieces"]?.toString() ?? "0",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          (item["gross_weight"])?.toStringAsFixed(3) ?? "0.000",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          ((item["gross_weight"] ?? 0.0) -
                                  (item["less_weight"] ?? 0.0))
                              .toStringAsFixed(3),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          ((item["pieces"] as int? ?? 0) -
                                  (item["total_tags"] as int? ?? 0))
                              .toString(),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          ((item["gross_weight"] ?? 0.0) -
                                  (item["total_gross_weight"] ?? 0.0))
                              .toStringAsFixed(3),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          ((item["gross_weight"]  ?? 0.0) -
                                  (item["less_weight"]  ?? 0.0) -
                                  (item["total_net_weight"]  ?? 0.0))
                              .toStringAsFixed(3),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          item["stock_counter"] is Map
                              ? item["stock_counter"]["title"]?.toString() ??
                                  "N/A"
                              : "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                          item["lotproducttypes"] is List &&
                                  item["lotproducttypes"].isNotEmpty &&
                                  item["lotproducttypes"][0] is Map &&
                                  item["lotproducttypes"][0]["product_type"]
                                      is Map
                              ? item["lotproducttypes"][0]["product_type"]
                                          ["title"]
                                      ?.toString() ??
                                  "N/A"
                              : "N/A",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ))),
                      DataCell(Text(
                        item["karigar"] is Map &&
                                item["karigar"]["customer_name"] is String
                            ? item["karigar"]["customer_name"].toString()
                            : "N/A",
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14.0,
                        ),
                      )),
                    ]);
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
