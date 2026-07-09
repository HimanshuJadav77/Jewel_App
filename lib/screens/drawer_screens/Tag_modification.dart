import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/custom_button.dart';
import '../../utils/custom_fields.dart';
import '../../utils/theme.dart';

/// A [StatefulWidget] for modifying lot tags.
///
/// This widget provides a form for users to input and modify various details
/// related to a tag, including product information, weights, and stone entries.
class tag_modification extends StatefulWidget {
  const tag_modification({super.key});

  @override
  State<tag_modification> createState() => _LotTagFormState();
}

/// The state class for the `tag_modification` widget.
///
/// Manages the state and logic for the tag modification form, including
/// controller initialization, calculations, image picking, and form validation.
class _LotTagFormState extends State<tag_modification> {
  /// Currently selected Karigar (craftsman) from the dropdown.
  String selectedKarigar = '1';

  /// Currently selected Metal type from the dropdown (e.g., "SILVER", "GOLD").
  String selectedMetal = 'SILVER';

  /// Currently selected Product Name from the dropdown.
  String selectedProname = 'BACK CHAIN';

  /// Currently selected Stock Counter from the dropdown (e.g., "SHOWROOM", "WAREHOUSE").
  String selectedStockCounter = 'SHOWROOM';

  /// Currently selected Product Type from the dropdown.
  String selectedProductType = '01 NAKAS';

  /// Currently selected Size from the dropdown.
  String selectedSize = '16';

  /// Currently selected Wastage Type from the dropdown (e.g., "NONE", "TYPE A", "TYPE B").
  String selectedWastageType = 'NONE';

  /// A boolean to indicate if the tag is a bulk tag.
  bool isBulkTag = false;

  /// [TextEditingController] for the 'Nos Pieces' input field.
  final nosPiecesController = TextEditingController();

  /// [TextEditingController] for the 'Repair No.' input field.
  final RepairController = TextEditingController();

  /// [TextEditingController] for the 'QC By' input field.
  final qcByController = TextEditingController();

  /// [TextEditingController] for the 'Pieces' input field.
  final piecesController = TextEditingController();

  /// [TextEditingController] for the 'Gross Weight' input field.
  final grossWeightController = TextEditingController();

  /// [TextEditingController] for the 'Less Weight' input field, initialized to '0.0'.
  final lessWeightController = TextEditingController(text: '0.0');

  /// [TextEditingController] for the 'Net Weight' display field, initialized to '0.0'.
  final netWeightController = TextEditingController(text: '0.0');

  /// [TextEditingController] for the 'HUID' input field.
  final huidController = TextEditingController();

  /// [TextEditingController] for the 'Rate' input field.
  final rateController = TextEditingController();

  /// [TextEditingController] for the 'Amount' input field.
  final amountController = TextEditingController();

  /// [TextEditingController] for the 'Per Gram Amount' input field.
  final perGramAmountController = TextEditingController();

  /// [TextEditingController] for the 'Narration' input field.
  final narrationController = TextEditingController();

  /// [TextEditingController] for the 'Tag No.' input field.
  final tadController = TextEditingController();

  /// [TextEditingController] for the 'Touch' input field.
  final touchController = TextEditingController();

  /// [TextEditingController] for the 'Purchase Bill No.' input field.
  final PurchasebillnoController = TextEditingController();

  /// A boolean to indicate if the narration is unclear.
  bool isUnclearNarration = false;

  /// [TextEditingController] for the 'Max Wast %' input field.
  final maxWastPercentController = TextEditingController();

  /// [TextEditingController] for the 'Max Wast Flat' input field.
  final maxWastFlatController = TextEditingController();

  /// [TextEditingController] for the 'Max MC/GM' input field.
  final maxMcPerGramController = TextEditingController();

  /// [TextEditingController] for the 'Max MC Flat' input field.
  final maxMcFlatController = TextEditingController();

  /// [TextEditingController] for the 'Min Wast %' input field.
  final minWastePercentController = TextEditingController();

  /// [TextEditingController] for the 'Min Wast Flat' input field.
  final minWasteFlatController = TextEditingController();

  /// [TextEditingController] for the 'Min MC/GM' input field.
  final minMcPerGramController = TextEditingController();

  /// [TextEditingController] for the 'Min MC Flat' input field.
  final minMcFlatController = TextEditingController();

  /// A boolean to determine if calculation is based on pieces.
  bool calcOnPcs = true;

  /// A boolean to determine if stone weight is deducted.
  bool lessStone = true;

  /// Currently selected Stone Product Name from the dropdown.
  String selectedStoneProname = 'Color';

  /// Currently selected Unit for stone weight from the dropdown.
  String selectedUnit = 'GM';

  /// [TextEditingController] for the 'Pcs' (stone pieces) input field.
  final pcsController = TextEditingController();

  /// [TextEditingController] for the 'Weight' (stone weight) input field.
  final weightController = TextEditingController();

  /// [TextEditingController] for the 'Rate' (stone rate) input field.
  final rateStoneController = TextEditingController();

  /// Calculated amount for stone entry.
  double amount = 0.0;

  /// A list to hold all stone entry data.
  List<Map<String, dynamic>> tableData = [];

  /// Calculates the total amount based on the weight and rate of a stone.
  ///
  /// This method parses the `weightController` and `rateStoneController` texts
  /// to double values, then updates the `amount` variable in the state.
  void calculateAmount() {
    final weight = double.tryParse(weightController.text) ?? 0;
    final rate = double.tryParse(rateStoneController.text) ?? 0;
    setState(() {
      amount = weight * rate;
    });
  }

  /// Adds the current stone entry data to the `tableData` list.
  ///
  /// This method collects the selected product name, pieces, weight, and rate,
  /// adds them as a new entry to `tableData`, and then clears the input
  /// controllers and resets the `amount` for the next entry.
  /// Basic validation ensures that all fields are not empty before adding.
  void addToTable() {
    if (pcsController.text.isEmpty ||
        weightController.text.isEmpty ||
        rateStoneController.text.isEmpty) {
      // You can add validation or a message here
      return;
    }
    setState(() {
      tableData.add({
        'proname': selectedStoneProname,
        'pcs': pcsController.text,
        'weight': weightController.text,
        'rate': rateStoneController.text,
      });
      pcsController.clear();
      weightController.clear();
      rateStoneController.clear();
      amount = 0;
    });
  }

  /// A [GlobalKey] for accessing the `Form` widget's state, used for validation.
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    /// Adds a listener to `grossWeightController` to automatically
    /// calculate net weight whenever the gross weight changes.
    grossWeightController.addListener(_calculateNetWeight);

    /// Adds a listener to `lessWeightController` to automatically
    /// recalculate net weight when the less weight changes.
    lessWeightController.addListener(_calculateNetWeight);
  }

  @override
  void dispose() {
    /// Removes listeners and disposes of all [TextEditingController]s to prevent memory leaks.
    grossWeightController.removeListener(_calculateNetWeight);
    lessWeightController.removeListener(_calculateNetWeight);
    grossWeightController.dispose();
    lessWeightController.dispose();
    netWeightController.dispose();
    nosPiecesController.dispose();
    RepairController.dispose();
    qcByController.dispose();
    piecesController.dispose();
    huidController.dispose();
    rateController.dispose();
    amountController.dispose();
    perGramAmountController.dispose();
    narrationController.dispose();
    tadController.dispose();
    touchController.dispose();
    PurchasebillnoController.dispose();
    maxWastPercentController.dispose();
    maxWastFlatController.dispose();
    maxMcPerGramController.dispose();
    maxMcFlatController.dispose();
    minWastePercentController.dispose();
    minWasteFlatController.dispose();
    minMcPerGramController.dispose();
    minMcFlatController.dispose();
    pcsController.dispose();
    weightController.dispose();
    rateStoneController.dispose();
    super.dispose();
  }

  /// Calculates the net weight by subtracting the 'Less Weight' from the 'Gross Weight'.
  ///
  /// The result is then formatted to two decimal places and displayed in the
  /// `netWeightController` text field.
  void _calculateNetWeight() {
    final gross = double.tryParse(grossWeightController.text) ?? 0.0;
    final less = double.tryParse(lessWeightController.text) ?? 0.0;
    final net = gross - less;

    setState(() {
      netWeightController.text = net.toStringAsFixed(2);
    });
  }

  /// Holds the selected image file for upload.
  XFile? _selectedImage;

  /// Displays an [AlertDialog] to the user, offering options to pick an image
  /// from either the camera or the gallery.
  ///
  /// Upon selection, the chosen image is set to the `_selectedImage` variable.
  ///
  /// * Parameter: `context` - The [BuildContext] of the widget.
  void _showImageSourceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return kIsWeb
            ? AlertDialog(
                title: const Text("Select Image"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// [ListTile] for selecting image from Camera.
                    ListTile(
                      leading: const Icon(Icons.image),
                      title: const Text("Image"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker()
                            .pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setState(() {
                            _selectedImage = XFile(pickedFile.path);
                          });
                        }
                      },
                    ),
                  ],
                ),
              )
            : AlertDialog(
                title: const Text("Choose Option"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// [ListTile] for selecting image from Camera.
                    ListTile(
                      leading: const Icon(Icons.camera_alt),
                      title: const Text("Camera"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker()
                            .pickImage(source: ImageSource.camera);
                        if (pickedFile != null) {
                          setState(() {
                            _selectedImage = XFile(pickedFile.path);
                          });
                        }
                      },
                    ),

                    /// [ListTile] for selecting image from Gallery.
                    ListTile(
                      leading: const Icon(Icons.photo_library),
                      title: const Text("Gallery"),
                      onTap: () async {
                        Navigator.pop(context);
                        final XFile? pickedFile = await ImagePicker()
                            .pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setState(() {
                            _selectedImage = XFile(pickedFile.path);
                          });
                        }
                      },
                    ),
                  ],
                ),
              );
      },
    );
  }

  /// Allows the user to pick an image from a specified [ImageSource]
  /// (e.g., camera or gallery).
  ///
  /// If an image is successfully picked, it updates the `_selectedImage`
  /// variable in the state.
  ///
  /// * Parameter: `source` - The [ImageSource] from which to pick the image (`ImageSource.camera` or `ImageSource.gallery`).
  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = XFile(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    /// Defines the primary color for the UI.
    const primaryColor = Color(0xFF795548);

    /// Gets the current screen width for responsive layout adjustments.
    final screenWidth = MediaQuery.of(context).size.width;

    /// Determines if the current screen width indicates a web/desktop view.
    final isWeb = screenWidth > 600;

    /// Helper function to create a responsive row of widgets.
    ///
    /// On web, it arranges widgets in a row with a specified number of items per row.
    /// On mobile, it arranges widgets in a single column.
    ///
    /// * Parameters:
    ///   * `children`: A list of widgets to be arranged.
    ///   * `itemsPerRowWeb`: The number of items to display per row in web view.
    /// * Returns: A [Widget] representing the responsive layout.
    Widget buildResponsiveRow(List<Widget> children, int itemsPerRowWeb) {
      if (isWeb) {
        return Column(
          children: [
            for (int i = 0; i < children.length; i += itemsPerRowWeb)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children
                    .sublist(i, (i + itemsPerRowWeb).clamp(0, children.length))
                    .map((child) => Expanded(
                            child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          child: child,
                        )))
                    .toList(),
              ),
          ],
        );
      } else {
        return Column(
          children: children
              .map((child) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),

                    /// Increased vertical space for mobile
                    child: child,
                  ))
              .toList(),
        );
      }
    }

    return Scaffold(
      backgroundColor: themecolors().backgroundColor,

      /// AppBar for the Tag Modification screen.
      /// Displays the title "Tag Modification" and a back button.
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back,
              color: Colors.white, size: 30),
        ) : null,
        title: Text(
          'Tag Modification',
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

      /// Main content of the screen, wrapped in a [SingleChildScrollView] to allow scrolling.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        /// [Card] widget providing a material design card look for the form.
        child: Card(
          color: themecolors().primaryColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),

            /// [Form] widget for input validation.
            child: Form(
              key: _formKey,

              /// [Column] to arrange all the form fields vertically.
              child: Column(
                children: [
                  /// Row containing the "Upload Tag Photo" button.
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: "Upload Tag Item Image",
                          onPressed: () => _showImageSourceDialog(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  /// Group of text fields for general product information.
                  buildResponsiveRow(
                    [
                      /// Custom text field for "Tag No.".
                      Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: const CustomFields().buildTextField(
                          label: "Tag No.",
                          controller: tadController,
                          keyboardType: TextInputType.number,
                        ),
                      ),

                      /// Custom dropdown for "Product Name".
                      const CustomFields().buildDropdown(
                        "Product Name",
                        ["BACK CHAIN", "RING", "PENDANT"],
                        selectedProname,
                        (val) {
                          if (val != null) {
                            setState(() => selectedProname = val);
                          }
                        },
                      ),

                      /// Custom dropdown for "Sub Product Name".
                      const CustomFields().buildDropdown(
                        "Sub Product Name",
                        ["BACK CHAIN", "RING", "PENDANT"],
                        selectedProname,
                        (val) {
                          if (val != null) {
                            setState(() => selectedProname = val);
                          }
                        },
                      ),
                    ],
                    3,

                    /// 3 text fields per row on web
                  ),

                  /// Group of dropdowns for stock and product types.
                  buildResponsiveRow(
                    [
                      /// Custom dropdown for "Stock Counter".
                      const CustomFields().buildDropdown(
                        "Stock Counter",
                        ["SHOWROOM", "WAREHOUSE"],
                        selectedStockCounter,
                        (val) {
                          if (val != null) {
                            setState(() => selectedStockCounter = val);
                          }
                        },
                      ),

                      /// Custom dropdown for "Product Type".
                      const CustomFields().buildDropdown(
                        "Product Type",
                        ["01 NAKAS", "02 CHAIN", "03 RING"],
                        selectedProductType,
                        (val) {
                          if (val != null) {
                            setState(() => selectedProductType = val);
                          }
                        },
                      ),

                      /// Custom dropdown for "Karigar(Aachari)".
                      const CustomFields().buildDropdown(
                        "Karigar",
                        List.generate(10, (i) => "${i + 1}"),
                        selectedKarigar,
                        (val) {
                          if (val != null) {
                            setState(() => selectedKarigar = val);
                          }
                        },
                      ),
                    ],
                    3,

                    /// 3 dropdowns per row on web
                  ),

                  /// Group of dropdowns for sub-karigar and wastage type.
                  buildResponsiveRow(
                    [
                      /// Custom dropdown for "Sub Karigar(Aachari)".
                      const CustomFields().buildDropdown(
                        "Sub Karigar",
                        List.generate(10, (i) => "${i + 1}"),
                        selectedKarigar,
                        (val) {
                          if (val != null) {
                            setState(() => selectedKarigar = val);
                          }
                        },
                      ),

                      /// Custom text field for "Narration".
                      const CustomFields().buildTextField(
                        label: "Narration",
                        controller: narrationController,
                        keyboardType: TextInputType.text,
                      ),

                      /// Custom text field for "Repair No.".
                      const CustomFields().buildTextField(
                        label: "Repair No.",
                        controller: RepairController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                    3,

                    /// 2 items per row on web
                  ),

                  /// Responsive arrangement for Narration to QC By fields.
                  buildResponsiveRow(
                    [
                      /// Custom text field for "HUID".
                      const CustomFields().buildTextField(
                        label: "HUID",
                        controller: huidController,
                        keyboardType: TextInputType.text,
                      ),

                      /// Custom text field for "Pieces".
                      const CustomFields().buildTextField(
                        label: "Pieces",
                        controller: piecesController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "Gross Weight".
                      const CustomFields().buildTextField(
                        label: "Gross Weight",
                        controller: grossWeightController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "Less Weight".
                      const CustomFields().buildTextField(
                        label: "Less Weight",
                        controller: lessWeightController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "Net Weight" (disabled for manual input).
                      const CustomFields().buildTextField(
                        label: "Net Weight",
                        controller: netWeightController,
                        keyboardType: TextInputType.number,
                        enabled: false,
                      ),

                      /// Custom text field for "Touch".
                      const CustomFields().buildTextField(
                        label: "Touch",
                        controller: touchController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "Purchase Bill No.".
                      const CustomFields().buildTextField(
                        label: "Purchase Bill No.",
                        controller: PurchasebillnoController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "Rate".
                      const CustomFields().buildTextField(
                        label: "Rate",
                        controller: rateController,
                        keyboardType: TextInputType.number,
                      ),

                      /// Custom text field for "QC By".
                      const CustomFields().buildTextField(
                        label: "QC By",
                        controller: qcByController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                    3,

                    /// 2 fields per row on web
                  ),
                  const SizedBox(height: 24),

                  /// Custom button to save the tag details.
                  CustomButton(
                    text: "Save",
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Saved Tag")),
                      );

                      /// TODO: Add navigation or further action after saving.
                      //Navigator.push(context, MaterialPageRoute(builder: (e)=>Dash()));
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
