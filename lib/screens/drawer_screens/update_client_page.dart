import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import '../../controller/Client_entry_controller.dart';
import '../../utils/custom_button.dart';
import '../../utils/custom_fields.dart';
import '../../utils/theme.dart';

/// A [StatefulWidget] for updating customer details.
class UpdateClientPage extends StatefulWidget {
  final Map<String, dynamic> customer;
  final VoidCallback onUpdateSuccess;

  const UpdateClientPage(
      {super.key, required this.customer, required this.onUpdateSuccess});

  @override
  State<UpdateClientPage> createState() => _UpdateClientPageState();
}

class _UpdateClientPageState extends State<UpdateClientPage> {
  // Form and controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController customerName = TextEditingController();
  final TextEditingController customerContactPerson = TextEditingController();
  final TextEditingController nominee = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController pincode = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController shippingMobile = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController shippingEmail = TextEditingController();
  final TextEditingController pan = TextEditingController();
  final TextEditingController adhar = TextEditingController();
  final TextEditingController gstin = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController weddingDateController = TextEditingController();
  final TextEditingController remarks = TextEditingController();
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController shippingAddressController =
      TextEditingController();
  final TextEditingController shippingPincodeController =
      TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  // State variables
  DateTime? dob;
  DateTime? weddingDate;
  String honorific = 'Mr';
  String group = 'Select Group Type';
  bool isPasswordVisible = false;
  bool isLoading = false;
  bool _useRegularAddressForShipping = true;
  String state = 'Select State';
  int? selectedStateId;
  String selectedCity = 'Select City';
  int? selectedCityId;
  String shippingState = 'Select State';
  int? selectedShippingStateId;
  String selectedShippingCity = 'Select City';
  int? selectedShippingCityId;
  bool _isCtrlPressed = false;
  List<Map<String, dynamic>> honorificsListMap = [];
  List<Map<String, dynamic>> accountGroupsListMap = [];
  List<Map<String, dynamic>> stateListMap = [];
  List<Map<String, dynamic>> cityList = [];
  List<Map<String, dynamic>> shippingCityList = [];
  Map<String, int> honorificsMap = {};
  Map<String, int> accountGroupsMap = {};
  ScaffoldMessengerState? _scaffoldMessenger;

  String? shippingCity;

  @override
  void initState() {
    super.initState();
    initializeCustomerData();
    fetchMethods();
    if (kIsWeb) {
      html.document.onKeyDown.listen((event) {
        if (event.ctrlKey && event.key == 's') {
          event.preventDefault();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  void initializeCustomerData() {
    final customer = widget.customer;
    customerName.text = customer['customer_name'] ?? '';
    customerContactPerson.text = customer['contact_person'] ?? '';
    nominee.text = customer['nominee'] ?? '';
    address.text = customer['address'] ?? '';
    pincode.text = customer['pincode']?.toString() ?? '';
    mobile.text = customer['mobile'] ?? '';
    shippingMobile.text = customer['shipping_mobile'] ?? '';
    email.text = customer['email'] ?? '';
    shippingEmail.text = customer['shipping_email'] ?? '';
    pan.text = customer['pancard'] ?? '';
    adhar.text = customer['adharcard'] ?? '';
    gstin.text = customer['gstin'] ?? '';
    remarks.text = customer['remarks'] ?? '';
    username.text = customer['username'] ?? '';
    password.text = customer['password'] ?? '';
    shippingAddressController.text = customer['shipping_address'] ?? '';
    shippingPincodeController.text =
        customer['shipping_pincode']?.toString() ?? '';
    _useRegularAddressForShipping =
        customer['shipping_address_same_as_address'] == 1;
    honorific = customer['honorificdata']?['name'] ?? 'Mr';
    group = customer['groupdata']?['name'] ?? 'Select Group Type';
    state = customer['statedata']?['name'] ?? 'Select State';
    selectedStateId = customer['state'] is int ? customer['state'] : null;
    selectedCity = customer['citydata']?['name'] ?? 'Select City';
    selectedCityId = customer['city'] is int ? customer['city'] : null;
    shippingState = customer['shipping_statedata']?['name'] ?? 'Select State';
    selectedShippingStateId =
        customer['shipping_state'] is int ? customer['shipping_state'] : null;
    selectedShippingCity =
        customer['shipping_citydata']?['name'] ?? 'Select City';
    selectedShippingCityId =
        customer['shipping_city'] is int ? customer['shipping_city'] : null;

    if (customer['date_of_birth'] != null &&
        customer['date_of_birth'].isNotEmpty) {
      try {
        dob = DateTime.parse(customer['date_of_birth']);
        dobController.text = DateFormat('dd-MM-yyyy').format(dob!);
      } catch (e) {
        debugPrint(
            "Error parsing DOB: ${customer['date_of_birth']}, Error: $e");
      }
    }

    if (customer['wedding_date'] != null &&
        customer['wedding_date'].isNotEmpty) {
      try {
        weddingDate = DateTime.parse(customer['wedding_date']);
        weddingDateController.text =
            DateFormat('dd-MM-yyyy').format(weddingDate!);
      } catch (e) {
        debugPrint(
            "Error parsing Wedding Date: ${customer['wedding_date']}, Error: $e");
      }
    }

    // Fetch cities for regular and shipping addresses
    if (selectedStateId != null) {
      fetchCitiesFromState(selectedStateId!);
    }
    if (selectedShippingStateId != null && !_useRegularAddressForShipping) {
      fetchShippingCitiesFromState(selectedShippingStateId!);
    }
  }

  Future<void> fetchMethods() async {
    setState(() => isLoading = true);
    await getHonorifics();
    await fetchStates();
    await getAccountGroups();
    if (_useRegularAddressForShipping) {
      await _setShippingAddressToRegular();
    }
    setState(() => isLoading = false);
  }

  Future<void> getHonorifics() async {
    final result = await ClientEntryController().getHonorifics(context);
    if (result != null) {
      setState(() {
        honorificsListMap = result;
        honorificsMap = {
          for (var item in honorificsListMap)
            item["name"].toString(): item["id"] as int
        };
      });
    } else if (mounted) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Error fetching honorifics")),
      );
    }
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
    } else if (mounted) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Error fetching AccountGroups")),
      );
    }
  }

  Future<void> fetchStates() async {
    final data = await ClientEntryController().getStates(context);
    if (data != null) {
      setState(() => stateListMap = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    final data =
        await ClientEntryController().getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() => cityList = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> fetchShippingCitiesFromState(int stateId) async {
    final data =
        await ClientEntryController().getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() => shippingCityList = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> _setShippingAddressToRegular() async {
    if (selectedStateId != null) {
      setState(() {
        shippingState = state;
        selectedShippingStateId = selectedStateId;
      });
      await fetchShippingCitiesFromState(selectedShippingStateId!);
      if (selectedCityId != null) {
        setState(() {
          shippingCity = selectedCity;
          selectedShippingCityId = selectedCityId;
        });
      }
    } else {
      _clearShippingAddress();
    }
  }

  void _clearShippingAddress() {
    setState(() {
      shippingAddressController.clear();
      shippingPincodeController.clear();
      shippingState = 'Select State';
      selectedShippingStateId = null;
      shippingCityList = [];
      selectedShippingCity = 'Select City';
      selectedShippingCityId = null;
      shippingMobile.clear();
      shippingEmail.clear();
    });
  }

  Future<void> _updateClient() async {
    if (!mounted) return;

    if (customerName.text.trim().isEmpty) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Customer Name Field is Required.")),
      );
      return;
    }

    if (selectedStateId == null || selectedCityId == null) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Please select both State and City.")),
      );
      return;
    }

    setState(() => isLoading = true);

    String finalShippingAddress;
    String finalShippingStateId;
    String finalShippingCityId;
    String finalShippingPincode;
    String finalShippingMobile;
    String finalShippingEmail;

    if (_useRegularAddressForShipping) {
      finalShippingAddress = address.text;
      finalShippingStateId = selectedStateId.toString();
      finalShippingCityId = selectedCityId.toString();
      finalShippingPincode = pincode.text;
      finalShippingMobile = mobile.text;
      finalShippingEmail = email.text;
    } else {
      finalShippingAddress = shippingAddressController.text;
      finalShippingStateId = selectedShippingStateId?.toString() ?? "";
      finalShippingCityId = selectedShippingCityId?.toString() ?? "";
      finalShippingPincode = shippingPincodeController.text;
      finalShippingMobile = shippingMobile.text;
      finalShippingEmail = shippingEmail.text;
    }

    final clientData = {
      "id": widget.customer['id'].toString(),
      "honorific": honorificsMap[honorific]?.toString() ?? "",
      "customer_name": customerName.text,
      "contact_person": customerContactPerson.text,
      "nominee": nominee.text,
      "mobile": mobile.text,
      "email": email.text,
      "address": address.text,
      "state": selectedStateId.toString(),
      "city": selectedCityId.toString(),
      "pincode": pincode.text,
      "shipping_address": finalShippingAddress,
      "shipping_state": finalShippingStateId,
      "shipping_city": finalShippingCityId,
      "shipping_pincode": finalShippingPincode,
      "shipping_mobile": finalShippingMobile,
      "shipping_email": finalShippingEmail,
      "pancard": pan.text,
      "adharcard": adhar.text,
      "gstin": gstin.text,
      "date_of_birth": dob != null ? DateFormat('yyyy-MM-dd').format(dob!) : "",
      "wedding_date": weddingDate != null
          ? DateFormat('yyyy-MM-dd').format(weddingDate!)
          : "",
      "group_type": accountGroupsMap[group]?.toString() ?? "",
      "remarks": remarks.text,
      "username": username.text.trim(),
      "password": password.text.trim(),
      "use_regular_address_for_shipping":
          _useRegularAddressForShipping ? "1" : "0",
    };

    final isSaved = await ClientEntryController()
        .saveClient(clientData, context, widget.customer['id'].toString());

    setState(() {
      isLoading = false;
      if (isSaved == false) {
        widget.onUpdateSuccess();
        Navigator.pop(context);
      }
    });
  }

  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = true);
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        _updateClient();
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 30),
        ),
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
        title: Text(
          "Update Client",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: kIsWeb ? 22 : 18,
          ),
        ),
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _handleKeyPress,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ScrollbarTheme(
                data: ScrollbarThemeData(
                  thumbColor:
                      WidgetStateProperty.all(themecolors().accentColor),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: true,
                  controller: _scrollController,
                  interactive: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1500),
                        child: Card(
                          color: themecolors().primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  buildResponsiveRow([
                                    const CustomFields().buildTextField(
                                      label: "Client Name*",
                                      controller: customerName,
                                    ),
                                    const CustomFields().buildDropdown(
                                      "Honorifics*",
                                      honorificsMap.keys.toList(),
                                      honorific,
                                      (val) => setState(() => honorific = val!),
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "Contact Person",
                                      controller: customerContactPerson,
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "Nominee (Ref)",
                                      controller: nominee,
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "Regular Address Details*",
                                      style: GoogleFonts.poppins(
                                        color: themecolors().accentColor,
                                        fontSize: kIsWeb ? 18 : 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildTextField(
                                      label: "Address*",
                                      controller: address,
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildDropdown(
                                      "State*",
                                      stateListMap
                                          .map((e) => e['name'].toString())
                                          .toList(),
                                      state,
                                      (val) {
                                        setState(() {
                                          state = val!;
                                          selectedStateId =
                                              stateListMap.firstWhere(
                                                  (e) => e['name'] == val,
                                                  orElse: () => {})['id'];
                                          selectedCity = 'Select City';
                                          selectedCityId = null;
                                          cityList = [];
                                        });
                                        fetchCitiesFromState(selectedStateId!);
                                      },
                                    ),
                                    const CustomFields().buildDropdown(
                                      "City*",
                                      cityList
                                          .map((e) => e['name'].toString())
                                          .toList(),
                                      selectedCity,
                                      (val) => setState(() {
                                        selectedCity = val!;
                                        selectedCityId = cityList.firstWhere(
                                            (e) => e['name'] == val,
                                            orElse: () => {})['id'];
                                      }),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 15),
                                      child: const CustomFields().buildTextField(
                                        label: "Pincode",
                                        controller: pincode,
                                        keyboardType: TextInputType.number,
                                        maxLength: 6,
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildTextField(
                                      label: "Mobile No*",
                                      controller: mobile,
                                      keyboardType: TextInputType.number,
                                      maxLength: 10,
                                    ),
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 19.0),
                                      child: const CustomFields().buildTextField(
                                        label: "E-Mail ID*",
                                        controller: email,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    buildDateField(
                                      "DOB",
                                      dobController,
                                      dob,
                                      (picked) => setState(() => dob = picked),
                                      context,
                                      DateTime.now(),
                                    ),
                                    buildDateField(
                                      "Wedding Date",
                                      weddingDateController,
                                      weddingDate,
                                      (picked) =>
                                          setState(() => weddingDate = picked),
                                      context,
                                      DateTime.now(),
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "PAN No",
                                      controller: pan,
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: const CustomFields().buildTextField(
                                        label: "Aadhaar No",
                                        controller: adhar,
                                        keyboardType: TextInputType.number,
                                        maxLength: 12,
                                      ),
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "GSTIN",
                                      controller: gstin,
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "Remarks",
                                      controller: remarks,
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildDropdown(
                                      "Group*",
                                      accountGroupsMap.keys.toList(),
                                      group,
                                      (val) => setState(() => group = val!),
                                    ),
                                    const CustomFields().buildTextField(
                                      label: "Username",
                                      controller: username,
                                      keyboardType: TextInputType.text,
                                    ),
                                    const CustomFields().buildTextField(
                                      obscureText: !isPasswordVisible,
                                      suffix: IconButton(
                                        onPressed: () => setState(() =>
                                            isPasswordVisible =
                                                !isPasswordVisible),
                                        icon: Icon(
                                          isPasswordVisible
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: themecolors().accentColor,
                                        ),
                                      ),
                                      label: "Password",
                                      controller: password,
                                      keyboardType: TextInputType.text,
                                    ),
                                  ]),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: kIsWeb ? 8 : 0),
                                    child: Row(
                                      children: [
                                        Transform.scale(
                                          scale: 1.2,
                                          child: Checkbox(
                                            value:
                                                _useRegularAddressForShipping,
                                            onChanged: (bool? newValue) async {
                                              setState(() =>
                                                  _useRegularAddressForShipping =
                                                      newValue!);
                                              if (_useRegularAddressForShipping) {
                                                await _setShippingAddressToRegular();
                                              } else {
                                                _clearShippingAddress();
                                              }
                                            },
                                            activeColor:
                                                themecolors().accentColor,
                                            checkColor:
                                                themecolors().primaryColor,
                                            side: BorderSide(
                                              color: themecolors().accentColor,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                        kIsWeb
                                            ? Text(
                                                "Shipping Address is Same As Regular Address",
                                                style: GoogleFonts.poppins(
                                                  color:
                                                      themecolors().accentColor,
                                                  fontSize: 16,
                                                ),
                                              )
                                            : Text(
                                                "Shipping Address is Same \n As Regular Address",
                                                style: GoogleFonts.poppins(
                                                  color:
                                                      themecolors().accentColor,
                                                ),
                                              ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (!_useRegularAddressForShipping)
                                    Column(
                                      children: [
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            "Shipping Address Details",
                                            style: GoogleFonts.poppins(
                                              color: themecolors().accentColor,
                                              fontSize: kIsWeb ? 18 : 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        buildResponsiveRow([
                                          const CustomFields().buildTextField(
                                            label: "Shipping Address*",
                                            controller:
                                                shippingAddressController,
                                            enabled: true,
                                          ),
                                        ]),
                                        const SizedBox(height: 10),
                                        buildResponsiveRow([
                                          const CustomFields().buildDropdown(
                                            "Shipping State*",
                                            stateListMap
                                                .map(
                                                    (e) => e['name'].toString())
                                                .toList(),
                                            shippingState,
                                            (val) {
                                              setState(() {
                                                shippingState = val!;
                                                selectedShippingStateId =
                                                    stateListMap.firstWhere(
                                                        (e) => e['name'] == val,
                                                        orElse: () => {})['id'];
                                                selectedShippingCity =
                                                    'Select City';
                                                selectedShippingCityId = null;
                                                shippingCityList = [];
                                              });
                                              fetchShippingCitiesFromState(
                                                  selectedShippingStateId!);
                                            },
                                            enabled: true,
                                          ),
                                          const CustomFields().buildDropdown(
                                            "Shipping City*",
                                            shippingCityList
                                                .map(
                                                    (e) => e['name'].toString())
                                                .toList(),
                                            selectedShippingCity,
                                            (val) => setState(() {
                                              selectedShippingCity = val!;
                                              selectedShippingCityId =
                                                  shippingCityList.firstWhere(
                                                      (e) => e['name'] == val,
                                                      orElse: () => {})['id'];
                                            }),
                                            enabled: true,
                                          ),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 15),
                                            child:
                                                const CustomFields().buildTextField(
                                              label: "Shipping Pincode",
                                              controller:
                                                  shippingPincodeController,
                                              keyboardType:
                                                  TextInputType.number,
                                              maxLength: 6,
                                              enabled: true,
                                            ),
                                          ),
                                        ]),
                                        const SizedBox(height: 10),
                                        buildResponsiveRow([
                                          const CustomFields().buildTextField(
                                            label: "Shipping Mobile No*",
                                            controller: shippingMobile,
                                            keyboardType: TextInputType.number,
                                            maxLength: 10,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 19.0),
                                            child:
                                                const CustomFields().buildTextField(
                                              label: "Shipping E-Mail ID*",
                                              controller: shippingEmail,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                            ),
                                          ),
                                        ]),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  const SizedBox(height: 10),
                                  CustomButton(
                                    text: "Update",
                                    onPressed: _updateClient,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildResponsiveRow(List<Widget> children) {
    if (!kIsWeb) {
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

  Widget buildDateField(
    String label,
    TextEditingController controller,
    DateTime? date,
    Function(DateTime) onDatePicked,
    BuildContext context,
    DateTime lastDate,
  ) {
    return TextFormField(
      readOnly: true,
      controller: controller,
      style: TextStyle(color: themecolors().textColor),
      cursorColor: themecolors().accentColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: themecolors().accentColor),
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
          firstDate: DateTime(1900),
          lastDate: lastDate,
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
                    foregroundColor: themecolors().accentColor,
                  ),
                ),
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          final formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
          controller.text = formattedDate;
          onDatePicked(pickedDate);
        }
      },
    );
  }

  @override
  void dispose() {
    customerName.dispose();
    customerContactPerson.dispose();
    nominee.dispose();
    address.dispose();
    pincode.dispose();
    mobile.dispose();
    shippingMobile.dispose();
    email.dispose();
    shippingEmail.dispose();
    pan.dispose();
    adhar.dispose();
    gstin.dispose();
    dobController.dispose();
    weddingDateController.dispose();
    remarks.dispose();
    username.dispose();
    password.dispose();
    shippingAddressController.dispose();
    shippingPincodeController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
