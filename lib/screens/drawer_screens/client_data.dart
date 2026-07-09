import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide TextSpan;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:universal_html/html.dart' as html;
import '../../controller/Client_data_controller.dart';
import '../../controller/Client_entry_controller.dart';
import '../../utils/custom_fields.dart';
import '../../utils/theme.dart';
import '../../utils/custom_button.dart';
import 'dart:io';
import 'update_client_page.dart'; // Import the new UpdateClientPage

/// Page to view and manage customer data.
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

  final TextEditingController _customerNameFilterController = TextEditingController();
  final TextEditingController _mobileNumberFilterController = TextEditingController();
  String? _selectedCityFilter;
  String? _selectedStateFilter;
  String? _selectedGroupFilter = 'Select Group Type'; // Updated to be nullable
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
        _selectedStateFilter = 'Select State';
        _selectedStateIdFilter = null;
        _selectedCityFilter = 'Select City';
        cityListMap = [];
      });
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    final data = await clientEntryController.getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() {
        cityListMap = List<Map<String, dynamic>>.from(data);
        _selectedCityFilter = 'Select City';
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

        bool matchesName = nameFilter.isEmpty || customerName.contains(nameFilter);
        bool matchesMobile = mobileFilter.isEmpty || mobile.contains(mobileFilter);
        bool matchesCity = _selectedCityFilter == null || _selectedCityFilter == 'Select City' || city == _selectedCityFilter!.toLowerCase();
        bool matchesState = _selectedStateFilter == null || _selectedStateFilter == 'Select State' || state == _selectedStateFilter!.toLowerCase();
        bool matchesGroup = selectedGroupFilter.isEmpty || selectedGroupFilter == 'select group type' || group == selectedGroupFilter;

        return matchesName && matchesMobile && matchesCity && matchesState && matchesGroup;
      }).toList();
    });
  }

  void _clearFilters() {
    _customerNameFilterController.clear();
    _mobileNumberFilterController.clear();
    setState(() {
      _selectedCityFilter = 'Select City';
      _selectedStateFilter = 'Select State';
      _selectedGroupFilter = 'Select Group Type';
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
      debugPrint("Error parsing date: $dateString, Error: $e");
      return dateString;
    }
  }

  Future<void> _generateExcel() async {
    if (displayedCustomers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to export to Excel.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Generating Excel file...')),
    );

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
          final blob = html.Blob([fileBytes]);
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute('download', 'client_data_filtered.xlsx')
            ..click();
          html.Url.revokeObjectUrl(url);
        } else {
          final directory = Directory("/storage/emulated/0/Download");
          final file = File('${directory.path}/client_data_filtered.xlsx');
          await file.writeAsBytes(fileBytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Excel saved to ${file.path}')),
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excel file generated successfully.')),
        );
      } else {
        throw Exception('Failed to generate Excel file.');
      }
    } catch (e) {
      debugPrint("Error generating Excel: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating Excel file: $e')),
      );
    }
  }

  Future<void> _generatePdf() async {
    if (displayedCustomers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to export to PDF.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Generating PDF file...')),
    );

    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (pw.Context context) {
            return [
              pw.Center(
                child: pw.Text('Client Data List (Filtered)',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'Customer Name', 'Mobile', 'Email', 'City', 'State', 'DOB', 'Group', 'Shipping Mobile', 'Shipping Email'
                ],
                data: displayedCustomers.map((customer) => [
                  customer['customer_name'] ?? '',
                  customer['mobile'] ?? '',
                  customer['email'] ?? '',
                  customer['citydata']?['name'] ?? '',
                  customer['statedata']?['name'] ?? '',
                  _formatDate(customer['date_of_birth']),
                  customer['groupdata']?['name'] ?? '',
                  customer['shipping_mobile'] ?? '',
                  customer['shipping_email'] ?? '',
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.all(4),
                border: pw.TableBorder.all(color: PdfColors.black),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      if (kIsWeb) {
        final blob = html.Blob([bytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', 'client_data_filtered.pdf')
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = Directory("/storage/emulated/0/Download");
        final file = File('${directory.path}/client_data_filtered.pdf');
        await file.writeAsBytes(bytes);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF saved to ${file.path}')),
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF file generated successfully.')),
      );
    } catch (e) {
      debugPrint("Error generating PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF file: $e')),
      );
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: themecolors().primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Customers',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const CustomFields().buildTextField(
                    label: 'Customer Name',
                    controller: _customerNameFilterController,
                  ),
                  const SizedBox(height: 10),
                  const CustomFields().buildTextField(
                    label: 'Mobile Number',
                    controller: _mobileNumberFilterController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 10),
                  const CustomFields().buildDropdown(
                    "State",
                    ['Select State', ...stateListMap.map((e) => e['name'].toString())],
                    _selectedStateFilter ?? 'Select State',
                        (val) {
                      setModalState(() {
                        _selectedStateFilter = val;
                        if (val != 'Select State') {
                          _selectedStateIdFilter = stateListMap.firstWhere(
                                  (e) => e['name'] == val,
                              orElse: () => {})['id'];
                          _selectedCityFilter = 'Select City';
                          cityListMap = [];
                          fetchCitiesFromState(_selectedStateIdFilter!).then((_) {
                            setModalState(() {});
                          });
                        } else {
                          _selectedStateIdFilter = null;
                          _selectedCityFilter = 'Select City';
                          cityListMap = [];
                        }
                      });
                      _filterCustomers();
                    },
                  ),
                  const CustomFields().buildDropdown(
                    "City",
                    ['Select City', ...cityListMap.map((e) => e['name'].toString())],
                    _selectedCityFilter ?? 'Select City',
                        (val) {
                      setModalState(() {
                        _selectedCityFilter = val;
                      });
                      _filterCustomers();
                    },
                    enabled: _selectedStateIdFilter != null,
                  ),
                  const SizedBox(height:10),
                  const CustomFields().buildDropdown(
                    "Group",
                    ['Select Group Type', ...accountGroupsMap.keys],
                    _selectedGroupFilter ?? 'Select Group Type',
                        (val) {
                      setModalState(() {
                        _selectedGroupFilter = val;
                      });
                      _filterCustomers();
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomButton(
                    text: 'Clear Filters',
                    onPressed: () {
                      _clearFilters();
                      Navigator.pop(context);
                    },
                    fontSize: 16.0,
                  ),
                ],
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 600;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 30),
        )
            : null,
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
        title: Text(
          "Client Data List",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isSmall ? 18 : 22,
          ),
        ),
        actions: [
          if (!kIsWeb)
            IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              tooltip: 'Filter Customers',
              onPressed: _showFilterBottomSheet,
            ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            tooltip: 'Export to PDF',
            onPressed: _generatePdf,
          ),
          IconButton(
            icon: const Icon(Icons.grid_on, color: Colors.white),
            tooltip: 'Export to Excel',
            onPressed: _generateExcel,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          if (kIsWeb)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: const CustomFields().buildTextField(
                        label: 'Customer Name',
                        controller: _customerNameFilterController,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: const CustomFields().buildTextField(
                        label: 'Mobile Number',
                        controller: _mobileNumberFilterController,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: const CustomFields().buildDropdown(
                      "State",
                      ['Select State', ...stateListMap.map((e) => e['name'].toString())],
                      _selectedStateFilter ?? 'Select State',
                          (val) {
                        setState(() {
                          _selectedStateFilter = val;
                          if (val != 'Select State') {
                            _selectedStateIdFilter = stateListMap.firstWhere(
                                    (e) => e['name'] == val,
                                orElse: () => {})['id'];
                            _selectedCityFilter = 'Select City';
                            cityListMap = [];
                            fetchCitiesFromState(_selectedStateIdFilter!);
                          } else {
                            _selectedStateIdFilter = null;
                            _selectedCityFilter = 'Select City';
                            cityListMap = [];
                          }
                        });
                        _filterCustomers();
                      },
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: const CustomFields().buildDropdown(
                      "City",
                      ['Select City', ...cityListMap.map((e) => e['name'].toString())],
                      _selectedCityFilter ?? 'Select City',
                          (val) {
                        setState(() {
                          _selectedCityFilter = val;
                        });
                        _filterCustomers();
                      },
                      enabled: _selectedStateIdFilter != null,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: const CustomFields().buildDropdown(
                      "Group",
                      accountGroupsMap.keys.toList(),
                      _selectedGroupFilter ?? 'Select Group',
                          (val) {
                        setState(() {
                          _selectedGroupFilter = val;
                        });
                        _filterCustomers();
                      },
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: CustomButton(
                      text: 'Clear Filters',
                      onPressed: _clearFilters,
                      fontSize: isSmall ? 14.0 : 16.0,
                    ),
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
                "No data available for the current filters.",
                style: GoogleFonts.poppins(fontSize: 16),
              ),
            )
                : RefreshIndicator(
              onRefresh: loadCustomers,
              child: ListView.builder(
                itemCount: displayedCustomers.length,
                itemBuilder: (context, index) {
                  final customer = displayedCustomers[index];
                  return Card(
                    color: const Color(0xFFFDE9E9),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: themecolors().accentColor.withValues(alpha: 0.2)),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => CustomerDetailsDialog(customer: customer),
                        );
                      },
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        title: Text(
                          customer['customer_name'] ?? 'No Name',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmall ? 14 : 16,
                            color: themecolors().primaryColor,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRichText("ID", customer['id']?.toString() ?? 'N/A', isSmall),
                            _buildRichText("Mobile", customer['mobile'], isSmall),
                            _buildRichText("Address", customer['address'], isSmall),
                            _buildRichText("Email", customer['email'], isSmall),
                            _buildRichText("Group", customer['groupdata']?['name'], isSmall),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: themecolors().accentColor),
                              tooltip: 'Edit Customer',
                              onPressed: () {
                                if (kIsWeb) {
                                  // For web, update the dashboard's current page
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => UpdateClientPage(
                                        customer: customer,
                                        onUpdateSuccess: loadCustomers,
                                      ),
                                    ),
                                  );
                                } else {
                                  // For mobile, push the UpdateClientPage
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => UpdateClientPage(
                                        customer: customer,
                                        onUpdateSuccess: loadCustomers,
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Delete Customer',
                              onPressed: () {
                                const CustomFields().showConfirmationDialog(
                                  context,
                                  "Confirm Deletion",
                                  "Are you sure you want to delete this customer?",
                                  "No",
                                      () => Navigator.pop(context),
                                  "Yes",
                                      () async {
                                    Navigator.pop(context);
                                    await controller.deleteCustomer(
                                      context: context,
                                      customerId: customer['id'],
                                      onSuccess: loadCustomers,
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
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

  Widget _buildRichText(String label, String? value, bool isSmall) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$label: ",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: isSmall ? 12 : 14,
                color: themecolors().primaryColor,
              ),
            ),
            TextSpan(
              text: value ?? 'N/A',
              style: GoogleFonts.poppins(
                fontSize: isSmall ? 12 : 14,
                color: Colors.black87,
              ),
            ),
          ],
        ),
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
      debugPrint("Error parsing date: $dateString, Error: $e");
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 600;
    final dialogWidth = screenWidth > 600 ? 500.0 : null;

    final bool shippingAddressSameAsAddress = customer['shipping_address_same_as_address'] == 1;

    String getShippingAddress() {
      if (shippingAddressSameAsAddress) return "Same as Address";
      return customer['shipping_address'] ?? 'N/A';
    }

    String getShippingMobile() {
      if (shippingAddressSameAsAddress) return "Same as Mobile";
      return customer['shipping_mobile'] ?? 'N/A';
    }

    String getShippingEmail() {
      if (shippingAddressSameAsAddress) return "Same as Email";
      return customer['shipping_email'] ?? 'N/A';
    }

    final Map<String, String Function()> labelToValue = {
      "ID" : () => customer['id']?.toString() ?? 'N/A',
      "Honorific": () => customer['honorificdata']?['name'] ?? 'N/A',
      "Customer Name": () => customer['customer_name'] ?? 'N/A',
      "Contect Person" : ()=>customer['contact_person'] ?? 'N/A',
      "Username": () => customer['username'] ?? 'N/A',
      "Nominee": () => customer['nominee'] ?? 'N/A',
      "Address": () => customer['address'] ?? 'N/A',
      "City": () => customer['citydata']?['name'] ?? 'N/A',
      "State": () => customer['statedata']?['name'] ?? 'N/A',
      "Shipping Address": () => getShippingAddress(),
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
      "Shipping Mobile": () => getShippingMobile(),
      "Shipping Email": () => getShippingEmail(),
      "DOB": () => _formatDate(customer['date_of_birth']),
      "Wedding Date": () => _formatDate(customer['wedding_date']),
      "PAN No": () => customer['pancard'] ?? 'N/A',
      "Aadhar No": () => customer['adharcard'] ?? 'N/A',
      "GSTIN No": () => customer['gstin'] ?? 'N/A',
      "Remarks": () => customer['remarks'] ?? 'N/A',
      "Group": () => customer['groupdata']?['name'] ?? 'N/A',
    };

    return AlertDialog(
      title: Text(
        customer['customer_name'] ?? 'Customer Details',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          color: themecolors().primaryColor,
          fontSize: isSmall ? 16 : 18,
        ),
      ),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: labelToValue.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "${entry.key}: ",
                        style: GoogleFonts.poppins(
                          fontSize: isSmall ? 13 : 14,
                          fontWeight: FontWeight.bold,
                          color: themecolors().primaryColor,
                        ),
                      ),
                      TextSpan(
                        text: entry.value(),
                        style: GoogleFonts.poppins(
                          fontSize: isSmall ? 13 : 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            "CLOSE",
            style: GoogleFonts.poppins(
              color: themecolors().primaryColor,
              fontSize: isSmall ? 13 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
