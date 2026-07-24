import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide TextSpan;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:universal_html/html.dart' as html;
import 'dart:io';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/forms/app_dropdown.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../../../core/widgets/snackbar/app_snackbar.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/theme/app_radius.dart';

import '../controllers/client_data_controller.dart';
import '../controllers/client_entry_controller.dart';
import 'update_client_screen.dart';

class ViewCustomersPage extends StatefulWidget {
  const ViewCustomersPage({super.key});

  @override
  State<ViewCustomersPage> createState() => _ViewCustomersPageState();
}

class _ViewCustomersPageState extends State<ViewCustomersPage> {
  final ClientDataController controller = ClientDataController();
  final ClientEntryController clientEntryController = ClientEntryController();
  List<dynamic> allCustomers = [];
  List<dynamic> displayedCustomers = [];
  bool isLoading = true;

  final TextEditingController _customerNameFilterController =
      TextEditingController();
  final TextEditingController _mobileNumberFilterController =
      TextEditingController();
  String? _selectedCityFilter;
  String? _selectedStateFilter;
  String? _selectedGroupFilter;
  int? _selectedStateIdFilter;

  List<Map<String, dynamic>> stateListMap = [];
  List<Map<String, dynamic>> cityListMap = [];
  List<Map<String, dynamic>> accountGroupsListMap = [];
  Map<String, int> accountGroupsMap = {};

  @override
  void initState() {
    super.initState();
    loadCustomers();
    getAccountGroups();
    _customerNameFilterController.addListener(_filterCustomers);
    _mobileNumberFilterController.addListener(_filterCustomers);
  }

  Future<void> getAccountGroups() async {
    final result = await ClientEntryController().getAccountGroups(context);
    if (result != null) {
      setState(() {
        accountGroupsListMap = result;
        accountGroupsMap = {
          for (var item in accountGroupsListMap)
            item["name"].toString(): item["id"] as int
        };
      });
    }
  }

  Future<void> loadCustomers() async {
    setState(() => isLoading = true);
    allCustomers = await controller.fetchCustomers(context);
    await fetchStates();
    _filterCustomers();
    setState(() => isLoading = false);
  }

  Future<void> fetchStates() async {
    final data = await clientEntryController.getStates(context);
    if (data != null) {
      setState(() {
        stateListMap = List<Map<String, dynamic>>.from(data);
        _selectedStateFilter = null;
        _selectedStateIdFilter = null;
        _selectedCityFilter = null;
        cityListMap = [];
      });
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    final data =
        await clientEntryController.getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() {
        cityListMap = List<Map<String, dynamic>>.from(data);
        _selectedCityFilter = null;
      });
    }
  }

  void _filterCustomers() {
    setState(() {
      displayedCustomers = allCustomers.where((customer) {
        final customerName = customer['customer_name']?.toLowerCase() ?? '';
        final mobile = customer['mobile']?.toLowerCase() ?? '';
        final city = customer['citydata']?['name']?.toLowerCase() ?? '';
        final state = customer['statedata']?['name']?.toLowerCase() ?? '';
        final group = customer['groupdata']?['name']?.toLowerCase() ?? '';

        final nameFilter = _customerNameFilterController.text.toLowerCase();
        final mobileFilter = _mobileNumberFilterController.text.toLowerCase();
        final selectedGroupFilter = _selectedGroupFilter?.toLowerCase() ?? '';

        bool matchesName =
            nameFilter.isEmpty || customerName.contains(nameFilter);
        bool matchesMobile =
            mobileFilter.isEmpty || mobile.contains(mobileFilter);
        bool matchesCity = _selectedCityFilter == null ||
            city == _selectedCityFilter!.toLowerCase();
        bool matchesState = _selectedStateFilter == null ||
            state == _selectedStateFilter!.toLowerCase();
        bool matchesGroup =
            selectedGroupFilter.isEmpty || group == selectedGroupFilter;

        return matchesName &&
            matchesMobile &&
            matchesCity &&
            matchesState &&
            matchesGroup;
      }).toList();
    });
  }

  void _clearFilters() {
    _customerNameFilterController.clear();
    _mobileNumberFilterController.clear();
    setState(() {
      _selectedCityFilter = null;
      _selectedStateFilter = null;
      _selectedGroupFilter = null;
      _selectedStateIdFilter = null;
      cityListMap = [];
    });
    _filterCustomers();
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _generateExcel() async {
    if (displayedCustomers.isEmpty) {
      AppSnackbar.showInfo(context, 'No data to export to Excel.');
      return;
    }
    AppSnackbar.showInfo(context, 'Generating Excel file...');

    try {
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Client Data'];

      sheetObject.appendRow([
        TextCellValue('Customer Name'),
        TextCellValue('Mobile'),
        TextCellValue('Email'),
        TextCellValue('Address'),
        TextCellValue('City'),
        TextCellValue('State'),
        TextCellValue('DOB'),
        TextCellValue('Wedding Date'),
        TextCellValue('Group'),
        TextCellValue('PAN No'),
        TextCellValue('Aadhar No'),
        TextCellValue('GSTIN No'),
        TextCellValue('CST No'),
        TextCellValue('Remarks'),
        TextCellValue('Shipping Mobile'),
        TextCellValue('Shipping Email'),
      ]);

      for (var customer in displayedCustomers) {
        sheetObject.appendRow([
          TextCellValue(customer['customer_name'] ?? ''),
          TextCellValue(customer['mobile'] ?? ''),
          TextCellValue(customer['email'] ?? ''),
          TextCellValue(customer['address'] ?? ''),
          TextCellValue(customer['citydata']?['name'] ?? ''),
          TextCellValue(customer['statedata']?['name'] ?? ''),
          TextCellValue(_formatDate(customer['date_of_birth'])),
          TextCellValue(_formatDate(customer['wedding_date'])),
          TextCellValue(customer['groupdata']?['name'] ?? ''),
          TextCellValue(customer['pancard'] ?? ''),
          TextCellValue(customer['adharcard'] ?? ''),
          TextCellValue(customer['gstin'] ?? ''),
          TextCellValue(customer['cst'] ?? ''),
          TextCellValue(customer['remarks'] ?? ''),
          TextCellValue(customer['shipping_mobile'] ?? ''),
          TextCellValue(customer['shipping_email'] ?? ''),
        ]);
      }

      var fileBytes = excel.save();
      if (fileBytes != null) {
        if (kIsWeb) {
          final url = html.Url.createObjectUrlFromBlob(html.Blob([fileBytes]));
          html.AnchorElement(href: url)
            ..setAttribute('download', 'client_data_filtered.xlsx')
            ..click();
          html.Url.revokeObjectUrl(url);
        } else {
          final directory = Directory("/storage/emulated/0/Download");
          final file = File('${directory.path}/client_data_filtered.xlsx');
          await file.writeAsBytes(fileBytes);
          if (mounted) {
            AppSnackbar.showSuccess(context, 'Excel saved to ${file.path}');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Error generating Excel file: $e');
      }
    }
  }

  Future<void> _generatePdf() async {
    if (displayedCustomers.isEmpty) {
      AppSnackbar.showInfo(context, 'No data to export to PDF.');
      return;
    }
    AppSnackbar.showInfo(context, 'Generating PDF file...');

    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (pw.Context context) {
            return [
              pw.Center(
                child: pw.Text('Client Data List (Filtered)',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: [
                  'Customer Name',
                  'Mobile',
                  'Email',
                  'City',
                  'State',
                  'DOB',
                  'Group',
                  'Shipping Mobile',
                  'Shipping Email'
                ],
                data: displayedCustomers
                    .map((customer) => [
                          customer['customer_name'] ?? '',
                          customer['mobile'] ?? '',
                          customer['email'] ?? '',
                          customer['citydata']?['name'] ?? '',
                          customer['statedata']?['name'] ?? '',
                          _formatDate(customer['date_of_birth']),
                          customer['groupdata']?['name'] ?? '',
                          customer['shipping_mobile'] ?? '',
                          customer['shipping_email'] ?? '',
                        ])
                    .toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.all(4),
                border: pw.TableBorder.all(color: PdfColors.black),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.grey300),
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      if (kIsWeb) {
        final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes], 'application/pdf'));
        html.AnchorElement(href: url)
          ..setAttribute('download', 'client_data_filtered.pdf')
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = Directory("/storage/emulated/0/Download");
        final file = File('${directory.path}/client_data_filtered.pdf');
        await file.writeAsBytes(bytes);
        if (mounted) {
          AppSnackbar.showSuccess(context, 'PDF saved to ${file.path}');
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Error generating PDF file: $e');
      }
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: AppSpacing.s16,
                right: AppSpacing.s16,
                top: AppSpacing.s24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Filter Customers', style: AppTypography.title),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppTextField(
                      label: 'Customer Name',
                      controller: _customerNameFilterController,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppTextField(
                      label: 'Mobile Number',
                      controller: _mobileNumberFilterController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppDropdown<String>(
                      label: "State",
                      hintText: 'Select State',
                      value: _selectedStateFilter,
                      items: stateListMap
                          .map((e) => DropdownMenuItem<String>(
                                value: e['name'].toString(),
                                child: Text(e['name'].toString()),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setModalState(() {
                          _selectedStateFilter = val;
                          if (val != null) {
                            _selectedStateIdFilter = stateListMap
                                .firstWhere((e) => e['name'] == val)['id'];
                            _selectedCityFilter = null;
                            fetchCitiesFromState(_selectedStateIdFilter!)
                                .then((_) {
                              setModalState(() {});
                            });
                          }
                        });
                        _filterCustomers();
                      },
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppDropdown<String>(
                      label: "City",
                      hintText: 'Select City',
                      value: _selectedCityFilter,
                      items: cityListMap
                          .map((e) => DropdownMenuItem<String>(
                                value: e['name'].toString(),
                                child: Text(e['name'].toString()),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setModalState(() => _selectedCityFilter = val);
                        _filterCustomers();
                      },
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    AppDropdown<String>(
                      label: "Group",
                      hintText: 'Select Group',
                      value: _selectedGroupFilter,
                      items: accountGroupsMap.keys
                          .map((e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(e),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setModalState(() => _selectedGroupFilter = val);
                        _filterCustomers();
                      },
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    AppButton.secondary(
                      label: 'Clear Filters',
                      isFullWidth: true,
                      onPressed: () {
                        _clearFilters();
                        Navigator.pop(context);
                      },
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

  @override
  void dispose() {
    _customerNameFilterController.dispose();
    _mobileNumberFilterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back),
              )
            : null,
        title: const Text("Client Data"),
        actions: [
          if (!kIsWeb)
            IconButton(
              icon: const Icon(Icons.filter_list_rounded),
              tooltip: 'Filter Customers',
              onPressed: _showFilterBottomSheet,
            ),
          IconButton(
            icon: const Icon(CupertinoIcons.doc_text_fill),
            tooltip: 'Export to PDF',
            onPressed: _generatePdf,
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.table_fill),
            tooltip: 'Export to Excel',
            onPressed: _generateExcel,
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
      ),
      body: Column(
        children: [
          if (kIsWeb)
            AppCard(
              padding: AppSpacing.p16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Customer Name',
                      controller: _customerNameFilterController,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppTextField(
                      label: 'Mobile',
                      controller: _mobileNumberFilterController,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppDropdown<String>(
                      label: "State",
                      hintText: 'Select State',
                      value: _selectedStateFilter,
                      items: stateListMap
                          .map((e) => DropdownMenuItem<String>(
                                value: e['name'].toString(),
                                child: Text(e['name'].toString()),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedStateFilter = val;
                          if (val != null) {
                            _selectedStateIdFilter = stateListMap
                                .firstWhere((e) => e['name'] == val)['id'];
                            _selectedCityFilter = null;
                            fetchCitiesFromState(_selectedStateIdFilter!);
                          }
                        });
                        _filterCustomers();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppDropdown<String>(
                      label: "City",
                      hintText: 'Select City',
                      value: _selectedCityFilter,
                      items: cityListMap
                          .map((e) => DropdownMenuItem<String>(
                                value: e['name'].toString(),
                                child: Text(e['name'].toString()),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedCityFilter = val);
                        _filterCustomers();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppDropdown<String>(
                      label: "Group",
                      hintText: 'Select Group',
                      value: _selectedGroupFilter,
                      items: accountGroupsMap.keys
                          .map((e) => DropdownMenuItem<String>(
                                value: e,
                                child: Text(e),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedGroupFilter = val);
                        _filterCustomers();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  AppButton.secondary(
                    label: 'Clear',
                    onPressed: _clearFilters,
                  ),
                ],
              ),
            ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : displayedCustomers.isEmpty
                    ? Center(
                        child: Text(
                          "No data available.",
                          style: AppTypography.body,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadCustomers,
                        child: ListView.separated(
                          padding: AppSpacing.p16,
                          itemCount: displayedCustomers.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: AppSpacing.s12),
                          itemBuilder: (context, index) {
                            final customer = displayedCustomers[index];
                            return AppCard(
                              elevated: true,
                              padding: EdgeInsets.zero,
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (_) =>
                                      CustomerDetailsDialog(customer: customer),
                                );
                              },
                              child: Padding(
                                padding: AppSpacing.p16,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: AppColors.primaryLight,
                                      child: Text(
                                        customer['customer_name']?.isNotEmpty ==
                                                true
                                            ? customer['customer_name']![0]
                                                .toUpperCase()
                                            : 'C',
                                        style: AppTypography.title
                                            .copyWith(color: AppColors.primary),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            customer['customer_name'] ??
                                                'Unknown',
                                            style: AppTypography.subtitle,
                                          ),
                                          const SizedBox(height: AppSpacing.s4),
                                          Text(
                                            "Mobile: ${customer['mobile'] ?? 'N/A'}",
                                            style: AppTypography.bodySmall,
                                          ),
                                          Text(
                                            "City: ${customer['citydata']?['name'] ?? 'N/A'}",
                                            style: AppTypography.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        AppIconButton(
                                          icon: Icons.edit_rounded,
                                          type: AppIconButtonType.ghost,
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    UpdateClientPage(
                                                  customer: customer,
                                                  onUpdateSuccess:
                                                      loadCustomers,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        AppIconButton(
                                          icon: Icons.delete_rounded,
                                          type: AppIconButtonType.danger,
                                          onPressed: () async {
                                            final confirm = await AppDialogs
                                                .showConfirmation(
                                              context: context,
                                              title: 'Delete Customer',
                                              message:
                                                  'Are you sure you want to delete this customer?',
                                              isDanger: true,
                                            );
                                            if (confirm == true && context.mounted) {
                                              await controller.deleteCustomer(
                                                context: context,
                                                customerId: customer['id'],
                                                onSuccess: loadCustomers,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class CustomerDetailsDialog extends StatelessWidget {
  final Map<String, dynamic> customer;

  const CustomerDetailsDialog({super.key, required this.customer});

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool shippingAddressSameAsAddress =
        customer['shipping_address_same_as_address'] == 1;

    String getShippingAddress() => shippingAddressSameAsAddress
        ? "Same as Address"
        : (customer['shipping_address'] ?? 'N/A');
    String getShippingMobile() => shippingAddressSameAsAddress
        ? "Same as Mobile"
        : (customer['shipping_mobile'] ?? 'N/A');
    String getShippingEmail() => shippingAddressSameAsAddress
        ? "Same as Email"
        : (customer['shipping_email'] ?? 'N/A');

    final Map<String, String Function()> labelToValue = {
      "ID": () => customer['id']?.toString() ?? 'N/A',
      "Honorific": () => customer['honorificdata']?['name'] ?? 'N/A',
      "Customer Name": () => customer['customer_name'] ?? 'N/A',
      "Contact Person": () => customer['contact_person'] ?? 'N/A',
      "Username": () => customer['username'] ?? 'N/A',
      "Nominee": () => customer['nominee'] ?? 'N/A',
      "Address": () => customer['address'] ?? 'N/A',
      "City": () => customer['citydata']?['name'] ?? 'N/A',
      "State": () => customer['statedata']?['name'] ?? 'N/A',
      "Shipping Address": getShippingAddress,
      "Shipping City": () => shippingAddressSameAsAddress
          ? "Same as City"
          : (customer['shippingcitydata']?['name']?.toString() ?? 'N/A'),
      "Shipping State": () => shippingAddressSameAsAddress
          ? "Same as State"
          : (customer['shippingstatedata']?['name']?.toString() ?? 'N/A'),
      "Shipping Pincode": () => shippingAddressSameAsAddress
          ? "Same as Pincode"
          : (customer['shipping_pincode']?.toString() ?? 'N/A'),
      "Pincode": () => customer['pincode']?.toString() ?? 'N/A',
      "Mobile": () => customer['mobile'] ?? 'N/A',
      "Email": () => customer['email'] ?? 'N/A',
      "Shipping Mobile": getShippingMobile,
      "Shipping Email": getShippingEmail,
      "DOB": () => _formatDate(customer['date_of_birth']),
      "Wedding Date": () => _formatDate(customer['wedding_date']),
      "PAN No": () => customer['pancard'] ?? 'N/A',
      "Aadhar No": () => customer['adharcard'] ?? 'N/A',
      "GSTIN No": () => customer['gstin'] ?? 'N/A',
      "Remarks": () => customer['remarks'] ?? 'N/A',
      "Group": () => customer['groupdata']?['name'] ?? 'N/A',
    };

    return AlertDialog(
      title: Text(customer['customer_name'] ?? 'Customer Details',
          style: AppTypography.title),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r16)),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: labelToValue.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        "${entry.key}:",
                        style: AppTypography.bodySmall
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        entry.value(),
                        style: AppTypography.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        AppButton.secondary(
          label: 'Close',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
