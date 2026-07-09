import 'package:bhagwatiadmin/controller/lot_form_controller.dart';
import 'package:bhagwatiadmin/utils/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import for RawKeyboardListener
import 'package:google_fonts/google_fonts.dart';
import '../../utils/custom_button.dart';
import '../../utils/custom_fields.dart';

class LotForm extends StatefulWidget {
  const LotForm({super.key});

  @override
  State<LotForm> createState() => _LotFormState();
}

/// The state class for [LotForm].

class _LotFormState extends State<LotForm> {
  String selectedProname = 'BACK CHAIN';
  String selectedWastageType = 'NONE';
  final piecesController = TextEditingController();
  final MetalController = TextEditingController();
  final PersantageController = TextEditingController(text: "%(Persantage)");
  final grossWeightController = TextEditingController();
  final lessWeightController = TextEditingController(text: "0.0");
  final netWeightController = TextEditingController(text: "0.0");
  final perItemRateController = TextEditingController();
  final amountController = TextEditingController();
  final qcByController = TextEditingController();
  final huidController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  String karigarselected = 'Select Karigar/Supplier';

  Map<String, int> QCByMap = {};
  List<Map<String, dynamic>> QCByList = [];
  String QCByselected = 'Select QC by';

  String QcBy = 'Select QC By';

  Map<String, int> stockcountermap = {};
  List<Map<String, dynamic>> stockcounterlist = [];
  String stockcounterselected = 'Showroom'; // Changed default to 'Showroom'
  Map<String, int> producttypemap = {};
  List<Map<String, dynamic>> producttypelist = [];
  String selectedProductType = 'Select Product Type';
  Map<String, int> productMap = {};
  List<Map<String, dynamic>> productList = [];
  String Productselected = 'Select Product Name';
  String Productypetselected = 'Select Product Type';
  List<String> selectedProductTypeList = [];
  bool isLoading = false;
  bool _isCtrlPressed = false; // Track Ctrl key state
  final FocusNode _focusNode = FocusNode(); // Focus node for keyboard listener

  /// The state class for [LotForm].
  /// Function Name: initState
  /// Function Use: Initializes the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void initState() {
    super.initState();
    getmethods();
    grossWeightController.addListener(_calculateNetWeight);
    lessWeightController.addListener(_calculateNetWeight);
    piecesController.addListener(_calculateNetWeight);
    perItemRateController.addListener(_calculateNetWeight);
  }

  /// The state class for [LotForm].
  /// Function Name: dispose
  /// Function Use: Releases resources used by the widget.
  /// Function Parameters: None
  /// Return Type: void
  @override
  void dispose() {
    _focusNode.dispose();
    piecesController.dispose();
    MetalController.dispose();
    PersantageController.dispose();
    grossWeightController.dispose();
    lessWeightController.dispose();
    netWeightController.dispose();
    perItemRateController.dispose();
    amountController.dispose();
    qcByController.dispose();
    huidController.dispose();
    super.dispose();
  }

  /// The state class for [LotForm].
  /// Function Name: getmethods
  /// Function Use: Fetches data from the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  void getmethods() {
    getkarigar();
    getstockcounter();
    getproducttype();
    getproduct();
    getQCBy();
  }

  Future<void> getQCBy() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getQCById(context);
    if (result != null) {
      setState(() {
        QCByList = result;
        QCByMap = {
          for (var item in QCByList)
            item["username"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching QC By");
    }
  }

  /// The state class for [LotForm].
  /// Function Name: getkarigar
  /// Function Use: Fetches data from the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  Future<void> getkarigar() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getkarigarSuppier(context);
    if (result != null) {
      setState(() {
        karigarList = result;
        karigarMap = {
          for (var item in karigarList)
            item["customer_name"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching karigar");
    }
  }

  /// The state class for [LotForm].
  /// Function Name: getstockcounter
  /// Function Use: Fetches data from the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  Future<void> getstockcounter() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getstockcounter(context);
    if (result != null) {
      setState(() {
        stockcounterlist = result;
        stockcountermap = {
          for (var item in stockcounterlist)
            item["title"].toString(): item["id"] as int
        };

        // Ensure "Showroom" is a valid selection if it exists in the fetched data
        if (stockcountermap.containsKey('Showroom')) {
          stockcounterselected = 'Showroom';
        } else if (stockcounterlist.isNotEmpty) {
          // Fallback to the first item if "Showroom" is not found
          stockcounterselected = stockcounterlist.first["title"].toString();
        }
      });
    } else {
      const CustomFields()
          .showSnackbar(context, "Error fetching stock counter");
    }
  }

  /// The state class for [LotForm].
  /// Function Name: getproducttype
  /// Function Use: Fetches data from the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  Future<void> getproducttype() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getproducttype(context);
    if (result != null) {
      setState(() {
        producttypelist = result;
        producttypemap = {
          for (var item in producttypelist)
            item["title"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching product type");
    }
  }

  /// The state class for [LotForm].
  /// Function Name: getproduct
  /// Function Use: Fetches data from the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  Future<void> getproduct() async {
    List<Map<String, dynamic>>? result =
    await LotFormController().getproduct(context);
    if (result != null) {
      setState(() {
        productList = result;
        productMap = {
          for (var item in productList)
            item["title"].toString(): item["id"] as int
        };
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching product");
    }
  }

  /// The state class for [LotForm].
  /// Function Name: _calculateNetWeight
  /// Function Use: Calculates the net weight and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  void _calculateNetWeight() {
    final gross = double.tryParse(grossWeightController.text) ?? 0.0;
    final less = double.tryParse(lessWeightController.text) ?? 0.0;
    final net = gross - less;
    final pices = double.tryParse(piecesController.text) ?? 0.0;
    final peritemrat = double.tryParse(perItemRateController.text) ?? 0.0;
    final amount = pices * peritemrat;

    setState(() {
      netWeightController.text = net.toStringAsFixed(2);
      amountController.text = amount.toStringAsFixed(2);
    });
  }

  /// The state class for [LotForm].
  /// Function Name: _handleKeyPress
  /// Function Use: Handles key presses and saves the form if Ctrl + S is pressed.
  /// Function Parameters: RawKeyEvent event
  /// Return Type: void
  void _handleKeyPress(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      // Detect Ctrl key press
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = true;
      }
      // Detect S key press while Ctrl is held
      if (_isCtrlPressed && event.logicalKey == LogicalKeyboardKey.keyS) {
        // Prevent browser's default save dialog
        HardwareKeyboard.instance.addHandler((KeyEvent keyEvent) {
          if (keyEvent is KeyDownEvent &&
              keyEvent.logicalKey == LogicalKeyboardKey.keyS &&
              (event.isControlPressed)) {
            return true; // Consume the event
          }
          return false;
        });
        _saveForm(); // Trigger save form
      }
      // Detect Enter keyg
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        _saveForm();
      }
    } else if (event is RawKeyUpEvent) {
      // Release Ctrl key
      if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
          event.logicalKey == LogicalKeyboardKey.controlRight) {
        _isCtrlPressed = false;
      }
    }
  }

  void clearForm() {
    setState(() {
      selectedProname = 'BACK CHAIN';
      selectedWastageType = 'NONE';
      Productselected = 'Select Product Name';
      Productypetselected = 'Select Product Type';
      selectedProductTypeList.clear();

      MetalController.clear();
      PersantageController.text = "%(Persantage)";
      grossWeightController.clear();
      lessWeightController.clear();
      netWeightController.text = "0.0";
      piecesController.clear();
      perItemRateController.clear();
      amountController.clear();
      qcByController.clear();
      huidController.clear();

      QcBy = 'Select QC By';
      stockcounterselected = 'Showroom'; // Reset to 'Showroom'
      selectedProductType = 'Select Product Type';
    });
  }

  /// The state class for [LotForm].
  /// Function Name: _saveForm
  /// Function Use: Saves the form data to the server and updates the state of the widget.
  /// Function Parameters: None
  /// Return Type: void
  Future<void> _saveForm() async {
    // Check if stockcounterselected has a valid ID in stockcountermap
    final int? stockCounterId = stockcountermap[stockcounterselected];

    if (_formKey.currentState!.validate() &&
        karigarselected != 'Select Karigar' &&
        Productselected != 'Select Product Name' &&
        stockCounterId != null && // Ensure a valid ID exists for stock counter
        Productypetselected != 'Select Product Type' &&
        grossWeightController.text.isNotEmpty &&
        lessWeightController.text.isNotEmpty &&
        netWeightController.text.isNotEmpty &&
        piecesController.text.isNotEmpty &&
        perItemRateController.text.isNotEmpty) {
      setState(() => isLoading = true);
      print(producttypemap[Productypetselected]);
      final lotFormData = {
        "account_id": karigarselected.toString(),
        "product_id": productMap[Productselected].toString(),
        "stock_counter_id": stockCounterId.toString(), // Use the obtained ID
        "gross_weight": grossWeightController.text.trim(),
        "less_weight": lessWeightController.text.trim(),
        "net_weight": netWeightController.text.trim(),
        "pieces": piecesController.text.trim(),
        "qc_by_id": QCByMap[QCByselected].toString(),
        "per_item_rate": perItemRateController.text.trim(),
        "amount": amountController.text.trim(),
        "product_type_id": producttypemap[Productypetselected],
        "qc_by": qcByController.text.trim(),
        "huid": huidController.text.trim(),
      };

      final responseData =
      await LotFormController().saveLotForm(lotFormData, context);

      setState(() => isLoading = false);

      if (responseData != null && responseData["lot_no"] != null) {
        clearForm();
        final lotNumber = responseData["lot_no"].toString();
        _showLotNumberPopup(lotNumber); // ✅ Show popup with lot number
      } else {
        const CustomFields()
            .showSnackbar(context, "❌ Failed to save Lot Form.");
      }
    } else {
      const CustomFields().showSnackbar(
        context,
        "⚠️ Please fill all required fields correctly.",
      );
    }
  }

  void _showLotNumberPopup(String lotNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(CupertinoIcons.check_mark_circled_solid,
                  color: Colors.green),
              Text("Lot Form Saved"),
            ],
          ),
          content: Text("Your Lot Number is: $lotNumber"),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width >= 600;
    // Calculate field width to distribute space more evenly for 3 fields in a row
    final fieldWidth = isWeb
        ? (size.width / 3) - 32
        : size.width; // Adjusted for 3 fields and spacing

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        title: Text(
          'Lot Form',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: themecolors().primaryColor,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _handleKeyPress,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              color: themecolors().primaryColor,
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildDropdown(
                                "Karigar/Supplier*",
                                karigarMap.values.map((e) => e.toString()).toList(),
                                karigarselected,
                                    (val) => setState(
                                        () => karigarselected = val!)),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildDropdown(
                                "Product name*",
                                productMap.keys.toList(),
                                Productselected,
                                    (val) => setState(
                                        () => Productselected = val!)),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildDropdown(
                                "Stock Counter*",
                                stockcountermap.keys.toList(),
                                stockcounterselected,
                                    (val) => setState(
                                        () => stockcounterselected = val!)),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildDropdown(
                              "Product Type*",
                              producttypemap.keys.toList(),
                              Productypetselected,
                                  (val) => setState(
                                      () => Productypetselected = val!),
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildTextField(
                              label: "Pieces*",
                              controller: piecesController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildTextField(
                              label: "Per Item Rate*",
                              controller: perItemRateController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildDropdown(
                                "QC By*",
                                QCByMap.keys.toList(),
                                QCByselected,
                                    (val) =>
                                    setState(() => QCByselected = val!)),
                            // qualitymap.keys.toList(),
                            // qualityselected,
                            //     (val) =>
                            //     setState(() => qualityselected = val!)),,
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: Padding(
                              padding: const EdgeInsets.only(top:10.0),
                              child: const CustomFields().buildTextField(
                                label: "HUID",
                                controller: huidController,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Add some spacing before the weight fields
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        // Center the weight fields
                        children: [
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildTextField(
                              label: "Gross Weight*",
                              controller: grossWeightController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildTextField(
                              label: "Less Weight*",
                              controller: lessWeightController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: const CustomFields().buildTextField(
                              label: "Net Weight",
                              controller: netWeightController,
                              readOnly: true,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: CustomButton(
                              text: 'Save',
                              onPressed: _saveForm,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}