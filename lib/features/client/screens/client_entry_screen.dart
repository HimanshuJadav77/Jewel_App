import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/forms/app_dropdown.dart';
import '../../../core/widgets/forms/app_date_picker.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/snackbar/app_snackbar.dart';
import '../controllers/client_entry_controller.dart';

class CustomerDetailsPage extends StatefulWidget {
  const CustomerDetailsPage({super.key});

  @override
  State<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController customerName = TextEditingController();
  final TextEditingController customerContactPerson = TextEditingController();
  final TextEditingController nominee = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController pincode = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController Shippingmobile = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController Shippingemail = TextEditingController();
  final TextEditingController pan = TextEditingController();
  final TextEditingController adhar = TextEditingController();
  final TextEditingController gstin = TextEditingController();
  final TextEditingController remarks = TextEditingController();
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController shippingAddressController = TextEditingController();
  final TextEditingController shippingPincodeController = TextEditingController();

  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  DateTime? dob;
  DateTime? weddingDate;
  String honorific = 'Mr';
  String? group;
  bool isPasswordVisible = false;
  bool isLoading = false;
  bool _useRegularAddressForShipping = true;
  String? state;
  int? selectedStateId;
  String? selectedCity;
  int? selectedCityId;
  String? shippingState;
  int? selectedShippingStateId;
  String? selectedShippingCity;
  int? selectedShippingCityId;
  bool _isCtrlPressed = false;

  List<Map<String, dynamic>> honorificsListMap = [];
  List<Map<String, dynamic>> accountGroupsListMap = [];
  List<Map<String, dynamic>> stateListMap = [];
  List<Map<String, dynamic>> cityList = [];
  List<Map<String, dynamic>> shippingCityList = [];
  Map<String, int> honorificsMap = {};
  Map<String, int> accountGroupsMap = {};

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
  void dispose() {
    customerName.dispose();
    customerContactPerson.dispose();
    nominee.dispose();
    address.dispose();
    pincode.dispose();
    mobile.dispose();
    Shippingmobile.dispose();
    email.dispose();
    Shippingemail.dispose();
    pan.dispose();
    adhar.dispose();
    gstin.dispose();
    remarks.dispose();
    username.dispose();
    password.dispose();
    shippingAddressController.dispose();
    shippingPincodeController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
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
    }
  }

  Future<void> fetchStates() async {
    final data = await ClientEntryController().getStates(context);
    if (data != null) {
      setState(() => stateListMap = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> fetchCitiesFromState(int stateId) async {
    final data = await ClientEntryController().getCitiesByStateId(stateId, context);
    if (data != null) {
      setState(() => cityList = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> fetchShippingCitiesFromState(int stateId) async {
    final data = await ClientEntryController().getCitiesByStateId(stateId, context);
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
          selectedShippingCity = selectedCity;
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
      shippingState = null;
      selectedShippingStateId = null;
      shippingCityList = [];
      selectedShippingCity = null;
      selectedShippingCityId = null;
    });
  }

  Future<void> _saveClient() async {
    if (!mounted) return;

    if (customerName.text.trim().isEmpty ||
        customerContactPerson.text.trim().isEmpty ||
        state == null ||
        selectedCity == null ||
        pincode.text.trim().isEmpty ||
        mobile.text.trim().isEmpty ||
        group == null) {
      AppSnackbar.showError(context, "Please fill all mandatory fields.");
      return;
    }

    setState(() => isLoading = true);

    String finalShippingAddress = _useRegularAddressForShipping ? address.text : shippingAddressController.text;
    String finalShippingStateId = _useRegularAddressForShipping ? selectedStateId.toString() : (selectedShippingStateId?.toString() ?? "");
    String finalShippingCityId = _useRegularAddressForShipping ? selectedCityId.toString() : (selectedShippingCityId?.toString() ?? "");
    String finalShippingPincode = _useRegularAddressForShipping ? pincode.text : shippingPincodeController.text;
    String finalShippingMobile = _useRegularAddressForShipping ? mobile.text : Shippingmobile.text;
    String finalShippingEmail = _useRegularAddressForShipping ? email.text : Shippingemail.text;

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
      "wedding_date": weddingDate != null ? DateFormat('yyyy-MM-dd').format(weddingDate!) : "",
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
      if (isSaved == true) {
        _formKey.currentState?.reset();
        customerName.clear();
        customerContactPerson.clear();
        nominee.clear();
        address.clear();
        pincode.clear();
        mobile.clear();
        Shippingmobile.clear();
        email.clear();
        Shippingemail.clear();
        pan.clear();
        adhar.clear();
        gstin.clear();
        remarks.clear();
        username.clear();
        password.clear();
        shippingAddressController.clear();
        shippingPincodeController.clear();
        
        dob = null;
        weddingDate = null;
        honorific = 'Mr';
        group = null;
        _useRegularAddressForShipping = true;
        state = null;
        selectedStateId = null;
        selectedCity = null;
        selectedCityId = null;
        shippingState = null;
        selectedShippingStateId = null;
        selectedShippingCity = null;
        selectedShippingCityId = null;
        cityList = [];
        shippingCityList = [];
      }
    });
  }

  void _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (HardwareKeyboard.instance.isControlPressed &&
          event.logicalKey == LogicalKeyboardKey.keyS) {
        _saveClient();
      }
    }
  }

  Widget buildResponsiveRow(List<Widget> children, bool isMobile) {
    if (isMobile) {
      return Column(
        children: children.map((child) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: child,
        )).toList(),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.map((child) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: child,
          ),
        )).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        leading: !kIsWeb
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back),
              )
            : null,
        title: const Text("Client Entry Form"),
      ),
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyPress,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                controller: _scrollController,
                padding: AppSpacing.p24,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppCard(
                            padding: AppSpacing.p24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("General Details", style: AppTypography.title),
                                const SizedBox(height: AppSpacing.s16),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Client Name*",
                                    controller: customerName,
                                  ),
                                  AppDropdown<String>(
                                    label: "Honorifics",
                                    hintText: 'Select',
                                    value: honorific,
                                    items: honorificsMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                    onChanged: (val) => setState(() => honorific = val!),
                                  ),
                                  AppTextField(
                                    label: "Contact Person*",
                                    controller: customerContactPerson,
                                  ),
                                ], isMobile),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Mobile No*",
                                    controller: mobile,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                  ),
                                  AppTextField(
                                    label: "E-Mail ID",
                                    controller: email,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  AppTextField(
                                    label: "Nominee (Ref)",
                                    controller: nominee,
                                  ),
                                ], isMobile),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          
                          AppCard(
                            padding: AppSpacing.p24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Address Details", style: AppTypography.title),
                                const SizedBox(height: AppSpacing.s16),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Address*",
                                    controller: address,
                                  ),
                                ], isMobile),
                                buildResponsiveRow([
                                  AppDropdown<String>(
                                    label: "State*",
                                    hintText: 'Select State',
                                    value: state,
                                    items: stateListMap.map((e) => DropdownMenuItem(value: e["name"].toString(), child: Text(e["name"].toString()))).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        state = val!;
                                        selectedStateId = stateListMap.firstWhere((e) => e['name'] == val)['id'];
                                        selectedCity = null;
                                        selectedCityId = null;
                                        cityList = [];
                                      });
                                      fetchCitiesFromState(selectedStateId!);
                                    },
                                  ),
                                  AppDropdown<String>(
                                    label: "City*",
                                    hintText: 'Select City',
                                    value: selectedCity,
                                    items: cityList.map((e) => DropdownMenuItem(value: e['name'].toString(), child: Text(e['name'].toString()))).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        selectedCity = val!;
                                        selectedCityId = cityList.firstWhere((e) => e['name'] == val)['id'];
                                      });
                                    },
                                  ),
                                  AppTextField(
                                    label: "Pincode*",
                                    controller: pincode,
                                    keyboardType: TextInputType.number,
                                    maxLength: 6,
                                  ),
                                ], isMobile),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),

                          AppCard(
                            padding: AppSpacing.p24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text("Shipping Details", style: AppTypography.title),
                                    ),
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: _useRegularAddressForShipping,
                                          onChanged: (bool? newValue) async {
                                            setState(() => _useRegularAddressForShipping = newValue!);
                                            if (_useRegularAddressForShipping) {
                                              await _setShippingAddressToRegular();
                                            } else {
                                              _clearShippingAddress();
                                            }
                                          },
                                        ),
                                        Text("Same as Regular Address", style: AppTypography.bodySmall),
                                      ],
                                    ),
                                  ],
                                ),
                                if (!_useRegularAddressForShipping) ...[
                                  const SizedBox(height: AppSpacing.s16),
                                  buildResponsiveRow([
                                    AppTextField(
                                      label: "Shipping Address*",
                                      controller: shippingAddressController,
                                    ),
                                  ], isMobile),
                                  buildResponsiveRow([
                                    AppDropdown<String>(
                                      label: "Shipping State*",
                                      hintText: 'Select State',
                                      value: shippingState,
                                      items: stateListMap.map((e) => DropdownMenuItem(value: e["name"].toString(), child: Text(e["name"].toString()))).toList(),
                                      onChanged: (val) {
                                        setState(() {
                                          shippingState = val!;
                                          selectedShippingStateId = stateListMap.firstWhere((e) => e['name'] == val)['id'];
                                          selectedShippingCity = null;
                                          selectedShippingCityId = null;
                                          shippingCityList = [];
                                        });
                                        fetchShippingCitiesFromState(selectedShippingStateId!);
                                      },
                                    ),
                                    AppDropdown<String>(
                                      label: "Shipping City*",
                                      hintText: 'Select City',
                                      value: selectedShippingCity,
                                      items: shippingCityList.map((e) => DropdownMenuItem(value: e['name'].toString(), child: Text(e['name'].toString()))).toList(),
                                      onChanged: (val) {
                                        setState(() {
                                          selectedShippingCity = val!;
                                          selectedShippingCityId = shippingCityList.firstWhere((e) => e['name'] == val)['id'];
                                        });
                                      },
                                    ),
                                    AppTextField(
                                      label: "Shipping Pincode*",
                                      controller: shippingPincodeController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                    ),
                                  ], isMobile),
                                  buildResponsiveRow([
                                    AppTextField(
                                      label: "Shipping Mobile No*",
                                      controller: Shippingmobile,
                                      keyboardType: TextInputType.phone,
                                      maxLength: 10,
                                    ),
                                    AppTextField(
                                      label: "Shipping E-Mail ID",
                                      controller: Shippingemail,
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                  ], isMobile),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),

                          AppCard(
                            padding: AppSpacing.p24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Other Details", style: AppTypography.title),
                                const SizedBox(height: AppSpacing.s16),
                                buildResponsiveRow([
                                  AppDatePicker(
                                    label: "DOB",
                                    selectedDate: dob,
                                    onDateSelected: (date) => setState(() => dob = date),
                                  ),
                                  AppDatePicker(
                                    label: "Wedding Date",
                                    selectedDate: weddingDate,
                                    onDateSelected: (date) => setState(() => weddingDate = date),
                                  ),
                                  AppTextField(
                                    label: "PAN No",
                                    controller: pan,
                                  ),
                                ], isMobile),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Aadhaar No",
                                    controller: adhar,
                                    keyboardType: TextInputType.number,
                                    maxLength: 12,
                                  ),
                                  AppTextField(
                                    label: "GSTIN",
                                    controller: gstin,
                                  ),
                                  AppDropdown<String>(
                                    label: "Group*",
                                    hintText: 'Select Group',
                                    value: group,
                                    items: accountGroupsMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                    onChanged: (val) => setState(() => group = val!),
                                  ),
                                ], isMobile),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Remarks",
                                    controller: remarks,
                                    maxLines: 2,
                                  ),
                                ], isMobile),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s16),

                          AppCard(
                            padding: AppSpacing.p24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Login Credentials", style: AppTypography.title),
                                const SizedBox(height: AppSpacing.s16),
                                buildResponsiveRow([
                                  AppTextField(
                                    label: "Username",
                                    controller: username,
                                  ),
                                  AppTextField(
                                    label: "Password",
                                    controller: password,
                                    obscureText: !isPasswordVisible,
                                    suffixIcon: IconButton(
                                      icon: Icon(isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                                      onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
                                    ),
                                  ),
                                  Container(),
                                ], isMobile),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpacing.s32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AppButton(
                                label: 'Save Client (Ctrl + S)',
                                icon: Icons.save_rounded,
                                onPressed: _saveClient,
                                isFullWidth: isMobile,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
