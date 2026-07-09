import 'package:bhagwatiadmin/controller/client_entry_controller.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

import '../../utils/custom_button.dart';
import '../../utils/custom_fields.dart';

/// Defines a constant color for consistent theming across the application.
const Color brownColor = Color(0xFF6F4E37);

/// A [StatefulWidget] for adding or editing customer details.
class CustomerDetailsPage extends StatefulWidget {
  const CustomerDetailsPage({super.key});

  @override
  State<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

/// The state class for [CustomerDetailsPage], managing form logic and UI.
class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  // Form and controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController customerName = TextEditingController();
  final TextEditingController customerContactPerson = TextEditingController();
  final TextEditingController nominee = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController pincode = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController Shippingmobile = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController Shippingemail = TextEditingController();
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
  final TextEditingController shippingStateController = TextEditingController();
  final TextEditingController shippingCityController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  /// Scroll controller
  final ScrollController _scrollController = ScrollController();

  // State variables
  DateTime? dob;
  DateTime? weddingDate;
  String honorific = 'Mr';
  String group = 'Select Group Type';
  bool isPasswordVisible = true;
  bool isLoading = false;
  bool _useRegularAddressForShipping = true;
  String state = 'Select State';
  int? selectedStateId;
  String selectedCity = 'Select City';
  int? selectedCityId;
  String shippingCity = 'Select City';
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

  // Lifecycle methods

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
    customerName.dispose();
    customerContactPerson.dispose();
    nominee.dispose();
    address.dispose();
    city.dispose();
    pincode.dispose();
    mobile.dispose();
    email.dispose();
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
    shippingStateController.dispose();
    shippingCityController.dispose();
    _focusNode.dispose();
    _scrollController.dispose(); // dispose scroll controller
    super.dispose();
  }

  // Data fetching methods

  /// Fetches initial data for honorifics, states, and account groups.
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

  /// Fetches honorifics from the server and updates state.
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

  /// Fetches account groups from the server and updates state.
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

  /// Fetches states from the server and updates state.
  Future<void> fetchStates() async {
    final data = await ClientEntryController().getStates(context);
    if (data != null) {
      setState(() => stateListMap = List<Map<String, dynamic>>.from(data));
      debugPrint("Fetched States:");
      for (var s in stateListMap) {
        debugPrint("💡${s['id']} - 💡 ${s['name']}");
      }
    }
  }

  /// Fetches cities for a given state (regular address) and updates state.
  Future<void> fetchCitiesFromState(int stateId) async {
    final data =
    await ClientEntryController().getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() => cityList = List<Map<String, dynamic>>.from(data));
      debugPrint("💡 Cities for State ID $stateId:");
      for (var city in cityList) {
        debugPrint("💡${city['id']} - ${city['name']}");
      }
    }
  }

  /// Fetches cities for a given state (shipping address) and updates state.
  Future<void> fetchShippingCitiesFromState(int stateId) async {
    final data =
    await ClientEntryController().getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() => shippingCityList = List<Map<String, dynamic>>.from(data));
      debugPrint("💡 Shipping Cities for State ID $stateId:");
      for (var city in shippingCityList) {
        debugPrint("💡${city['id']} - 💡${city['name']}");
      }
    }
  }

  // Shipping address helper methods

  /// Sets shipping address fields to match regular address when checkbox is checked.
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

  /// Clears shipping address fields and state when checkbox is unchecked.
  void _clearShippingAddress() {
    setState(() {
      shippingAddressController.clear();
      shippingPincodeController.clear();
      shippingStateController.clear();
      shippingCityController.clear();
      shippingState = 'Select State';
      selectedShippingStateId = null;
      shippingCityList = [];
      selectedShippingCity = 'Select City';
      selectedShippingCityId = null;
    });
  }

  // Save functionality

  /// Saves client data to the server and navigates on success.
  /// Saves client data to the server and navigates on success.
  Future<void> _saveClient() async {
    if (!mounted) return;

    // Add mandatory validation for all fields.
    if (customerName.text.trim().isEmpty) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Customer Name Field is Required.")),
      );
      return;
    }
    if (customerContactPerson.text.trim().isEmpty) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Contact Person Field is Required.")),
      );
      return;
    }
    if (state == 'Select State') {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("State Field is Required.")),
      );
      return;
    }
    if (selectedCity == 'Select City') {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("City Field is Required.")),
      );
      return;
    }
    if (pincode.text.trim().isEmpty) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Pincode Field is Required.")),
      );
      return;
    }
    if (mobile.text.trim().isEmpty) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Mobile Field is Required.")),
      );
      return;
    }
    if (group == 'Select Group Type') {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(content: Text("Group Type Field is Required.")),
      );
      return;
    }

    // Remove the entire if block that validates shipping address fields when _useRegularAddressForShipping is false
    // if (!_useRegularAddressForShipping) {
    //   if (shippingAddressController.text.trim().isEmpty ||
    //       shippingState == 'Select State' ||
    //       selectedShippingStateId == null ||
    //       shippingCity == 'Select City' ||
    //       selectedShippingCityId == null ||
    //       shippingPincodeController.text.trim().isEmpty ||
    //       Shippingmobile.text.trim().isEmpty ||
    //       Shippingemail.text.trim().isEmpty
    //   ) {
    //     _scaffoldMessenger?.showSnackBar(
    //       const SnackBar(
    //         content: Text(
    //           "Please fill all shipping address fields or check 'Use Regular Address for Shipping'.",
    //         ),
    //       ),
    //     );
    //     return;
    //   }
    // }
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
      finalShippingMobile = Shippingmobile.text;
      finalShippingEmail = Shippingemail.text;
    }

    final clientData = {
      "honorific": honorificsMap[honorific]?.toString() ?? "",
      "customer_name": customerName.text,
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
      "use_regular_address_for_shipping": _useRegularAddressForShipping ? "1" : "0",
    };

    final isSaved = await ClientEntryController().saveClient(clientData, context, "");
    if (!mounted) return;

    setState(() {
      isLoading = false;
      // The form fields are only cleared if the save operation is successful (isSaved is true).
      if (isSaved == false) {
        // Clear all form fields after successful save
        customerName.clear();
        customerContactPerson.clear();
        nominee.clear();
        address.clear();
        city.clear();
        pincode.clear();
        mobile.clear();
        Shippingmobile.clear();
        email.clear();
        Shippingemail.clear();
        pan.clear();
        adhar.clear();
        gstin.clear();
        dobController.clear();
        weddingDateController.clear();
        remarks.clear();
        username.clear();
        password.clear();
        shippingAddressController.clear();
        shippingPincodeController.clear();
        shippingStateController.clear();
        shippingCityController.clear();

        // Reset state variables for dropdowns and checkboxes
        dob = null;
        weddingDate = null;
        honorific = 'Mr';
        group = 'Select Group Type';
        _useRegularAddressForShipping = true;
        state = 'Select State';
        selectedStateId = null;
        selectedCity = 'Select City';
        selectedCityId = null;
        shippingCity = 'Select City';
        shippingState = 'Select State';
        selectedShippingStateId = null;
        selectedShippingCity = 'Select City';
        selectedShippingCityId = null;
        cityList = [];
        shippingCityList = [];
        _formKey.currentState?.reset(); // Reset form validation state
      }
    });
  }
  /// Handles keyboard events for Ctrl + S.
  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = true);
      }
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        _saveClient();
      }
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        setState(() => _isCtrlPressed = false);
      }
    }
  }

  // UI building methods

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
        title: Text(
          "Client Entry Form",
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.bold),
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
            thumbColor: WidgetStateProperty.all(Colors.white),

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
                        borderRadius: BorderRadius.circular(12)),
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
                                  controller: customerName),
                              const CustomFields().buildDropdown(
                                "Honorifics",
                                honorificsMap.keys.toList(),
                                honorific,
                                    (val) => setState(() => honorific = val!),
                              ),
                              const CustomFields().buildTextField(
                                  label: "Contact Person*",
                                  controller: customerContactPerson),
                              const CustomFields().buildTextField(
                                  label: "Nominee (Ref)",
                                  controller: nominee),
                            ]),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Regular Address Details*",
                                style: GoogleFonts.poppins(
                                  color: themecolors().accentColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            buildResponsiveRow([
                              const CustomFields().buildTextField(
                                  label: "Address*", controller: address),
                            ]),
                            const SizedBox(height: 10),
                            buildResponsiveRow([
                              const CustomFields().buildDropdown(
                                "State*",
                                stateListMap
                                    .map((e) => e["name"].toString())
                                    .toList(),
                                state,
                                    (val) {
                                  setState(() {
                                    state = val!;
                                    selectedStateId = stateListMap.firstWhere(
                                            (e) => e['name'] == val)['id'];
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
                                          (e) => e['name'] == val)['id'];
                                }),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: const CustomFields().buildTextField(
                                  label: "Pincode*",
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
                                padding: const EdgeInsets.only(bottom: 19.0),
                                child: const CustomFields().buildTextField(
                                  label: "E-Mail ID",
                                  controller: email,
                                  keyboardType: TextInputType.emailAddress,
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
                                  DateTime.now()),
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
                                  label: "PAN No", controller: pan),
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
                                  label: "GSTIN", controller: gstin),
                              const CustomFields().buildTextField(
                                  label: "Remarks", controller: remarks),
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
                                // 👈 This must be dynamic
                                suffix: IconButton(
                                  onPressed: () => setState(() =>
                                  isPasswordVisible = !isPasswordVisible),
                                  // 👈 Toggle visibility
                                  icon: Icon(
                                    isPasswordVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: accentColor,
                                  ),
                                ),
                                label: "Password",
                                controller: password,
                                keyboardType: TextInputType.text,
                              ),
                            ]),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 0 : 8),
                              child: Row(
                                children: [
                                  Transform.scale(
                                    scale: 1.2,
                                    child: Checkbox(
                                      value: _useRegularAddressForShipping,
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
                                      activeColor: themecolors().accentColor,
                                      checkColor: themecolors().primaryColor,
                                      side: BorderSide(
                                          color: themecolors().accentColor,
                                          width: 2),
                                    ),
                                  ),
                                  isMobile
                                      ? Text(
                                    "Shipping Address is Same \n As Regular Address",
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                    ),
                                  )
                                      : Text(
                                    "Shipping Address is Same As Regular Address",
                                    style: GoogleFonts.poppins(
                                      color: themecolors().accentColor,
                                      fontSize: 16,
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
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildTextField(
                                      label: "Shipping Address*",
                                      controller: shippingAddressController,
                                      enabled: true,
                                    ),
                                  ]),
                                  const SizedBox(height: 10),
                                  buildResponsiveRow([
                                    const CustomFields().buildDropdown(
                                      "Shipping State*",
                                      stateListMap
                                          .map((e) => e["name"].toString())
                                          .toList(),
                                      shippingState,
                                          (val) {
                                        setState(() {
                                          shippingState = val!;
                                          selectedShippingStateId =
                                          stateListMap.firstWhere((e) =>
                                          e['name'] == val)['id'];
                                          selectedShippingCity = 'Select City';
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
                                          .map((e) => e['name'].toString())
                                          .toList(),
                                      selectedShippingCity,
                                          (val) => setState(() {
                                        selectedShippingCity = val!;
                                        selectedShippingCityId =
                                        shippingCityList.firstWhere((e) =>
                                        e['name'] == val)['id'];
                                      }),
                                      enabled: true,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 15),
                                      child: const CustomFields().buildTextField(
                                        label: "Shipping Pincode*",
                                        controller: shippingPincodeController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 6,
                                        enabled: true,
                                      ),
                                    ),
                                  ]),
                                  buildResponsiveRow([
                                    const CustomFields().buildTextField(
                                      label: "Shipping Mobile No*",
                                      controller: Shippingmobile,
                                      keyboardType: TextInputType.number,
                                      maxLength: 10,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 19.0),
                                      child: const CustomFields().buildTextField(
                                        label: "Shipping E-Mail ID*",
                                        controller: Shippingemail,
                                        keyboardType: TextInputType.emailAddress,
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            const SizedBox(height: 10),
                            CustomButton(
                              text: "Save",
                              onPressed: _saveClient,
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

  /// Builds a responsive row or column based on screen size.
  Widget buildResponsiveRow(List<Widget> children) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8), child: child))
            .toList(),
      );
    } else {
      return Row(
        children: children
            .map((child) => Expanded(
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: child)))
            .toList(),
      );
    }
  }

  /// Builds a date input field with a date picker dialog.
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
      cursorColor: Colors.yellow,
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
                      foregroundColor: themecolors().accentColor),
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
}