//write code
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../controller/lot_tag_controller.dart';
import '../../../controller/master_pages_controllers/size_master_controller.dart';
import '../../../utils/theme.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/custom_button.dart';

// Dummy controller class for business logic.
// In your actual project, this would handle API calls, etc.
class SizeMasterController {
  Future<bool> addSize(BuildContext context, String productName,
      String subproductName, String size, String rate, bool isLive) async {
    // Simulate a network call
    await Future.delayed(const Duration(milliseconds: 500));
    // Check if any required field is empty.
    if (productName.isEmpty ||
        subproductName.isEmpty ||
        size.isEmpty ||
        rate.isEmpty) {
      const CustomFields()
          .showSnackbar(context, "Please fill out all required fields.");
      return false;
    }
    // Simulate a successful add.
    return true;
  }
}

class SizePage extends StatefulWidget {
  const SizePage({super.key});

  @override
  State<SizePage> createState() => _SizePageState();
}

class _SizePageState extends State<SizePage> {
  final _formKey = GlobalKey<FormState>();
  final _sizeController = TextEditingController();
  final _rateController = TextEditingController();
  final SizeMasterController _controller = SizeMasterController();
  final SizeMasterApiController _apiController =
      SizeMasterApiController(); // Initialize the API controller

  List<String> _productNames = [];
  List<String> _subproductNames = [];
  Map<String, int> productMap = {};
  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> subProductMap = {};
  List<Map<String, dynamic>> productList = [];
  List<Map<String, dynamic>> sizeList = [];
  Map<String, int> sizeMap = {};
  List<String> _filteredSizes = []; // New list for filtered sizes
  String subProductselected = 'Select Sub Product Name';
  String Productselected = 'Select Product Name';
  final String _selectedProductName = 'Select Product Name';
  final String _selectedSubproductName = 'Select Subproduct Name';
  String _selectedSize =
      'Select Size'; // New state variable for the selected size
  int?
      _selectedSizeId; // New variable to hold the ID of the selected size for updates
  bool _isLive = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDropdowns();
    getsize();
    getproduct().then((_) {
      if (productMap.containsKey(Productselected) &&
          Productselected != 'Select Product Name') {
        getSubProductList(productMap[Productselected]!);
      }
    });
  }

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

  Future<void> getSubProductList(int productId) async {
    List<Map<String, dynamic>>? result =
        await LotTagController().getSubProducts(context, productId);

    if (result != null) {
      setState(() {
        subProductList = result;
        subProductMap = {
          for (var item in subProductList)
            item["name"].toString(): item["id"] as int,
        };
        // Reset subProductselected to force user to select again
        subProductselected = 'Select Sub Product Name';
        _filterSizes();
      });
    } else {
      const CustomFields().showSnackbar(context, "Error fetching sub-products");
      setState(() {
        subProductList = [];
        subProductMap = {};
        subProductselected = 'Select Sub Product Name';
        _filterSizes();
      });
    }
  }

  Future<void> getsize() async {
    List<Map<String, dynamic>>? result =
        await SizeMasterApiController().getkarigar(context);
    if (result != null) {
      setState(() {
        sizeList = result;
        sizeMap = {
          for (var item in sizeList) item["size"].toString(): item["id"] as int
        };
        // Initialize filtered sizes with all sizes
        _filteredSizes = sizeMap.keys.toList();
        _filteredSizes.insert(0, 'Select Size');
      });
      _filterSizes(); // Added this call to re-filter the sizes after getting new data
    } else {
      const CustomFields().showSnackbar(context, "Error fetching karigar");
    }
  }

  // New method to filter sizes based on product and sub-product
  void _filterSizes() {
    // Check if both product and sub-product are selected and valid
    if (Productselected != 'Select Product Name' &&
        productMap.containsKey(Productselected) &&
        subProductselected != 'Select Sub Product Name' &&
        subProductMap.containsKey(subProductselected)) {
      final productId = productMap[Productselected];
      final subProductId = subProductMap[subProductselected];
      setState(() {
        _filteredSizes = sizeList
            .where((sizeData) =>
                sizeData['product_id'] == productId &&
                sizeData['sub_product_id'] == subProductId)
            .map<String>((sizeData) => sizeData['size'].toString())
            .toList();
        _filteredSizes.insert(0, 'Select Size');
        _selectedSize = 'Select Size';
        _sizeController.clear();
        _rateController.clear();
      });
    } else if (Productselected != 'Select Product Name' &&
        productMap.containsKey(Productselected)) {
      // If only product is selected, filter by product only
      final productId = productMap[Productselected];
      setState(() {
        _filteredSizes = sizeList
            .where((sizeData) => sizeData['product_id'] == productId)
            .map<String>((sizeData) => sizeData['size'].toString())
            .toList();
        _filteredSizes.insert(0, 'Select Size');
        _selectedSize = 'Select Size';
        _sizeController.clear();
        _rateController.clear();
      });
    } else {
      // If no product is selected, show all sizes
      setState(() {
        _filteredSizes = sizeMap.keys.toList();
        _filteredSizes.insert(0, 'Select Size');
        _selectedSize = 'Select Size';
        _sizeController.clear();
        _rateController.clear();
      });
    }
  }

  Future<void> _loadDropdowns() async {
    setState(() => _isLoading = true);
    // Simulate fetching data for the dropdowns.
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _productNames = ['Select Product Name', 'Belt', 'Shoes', 'Hat'];
      _subproductNames = [
        'Select Subproduct Name',
        'Formal',
        'Casual',
        'Sport'
      ];
      _isLoading = false;
    });
  }

  void _clearForm() {
    setState(() {
      _sizeController.clear();
      _rateController.clear();
      Productselected = 'Select Product Name'; // Reset product dropdown
      subProductselected =
          'Select Sub Product Name'; // Reset sub-product dropdown
      _selectedSize = 'Select Size'; // Reset size dropdown
      _selectedSizeId = null; // Clear the ID for a new entry
      _isLive = false; // Reset checkbox
      _filterSizes();
    });
  }

  // ... existing code

  Future<void> _saveSize() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sizeController.text.isEmpty) {
      const CustomFields().showSnackbar(
          context, "Please enter a size or select from the dropdown.");
      return;
    }

    // Get the IDs
    final int? productId = productMap[Productselected];
    final int? subProductId = subProductMap[subProductselected];

    if (productId == null ) {
      const CustomFields()
          .showSnackbar(context, "Invalid product");
      return;
    }

    // Use the text from the size text field
    final size = _sizeController.text.trim();
    final rate = _rateController.text.trim();
    print('Selected Size: $size'); // Print the selected size to the terminal


    // Call the API to save the size
    bool success = await _apiController.addEditSize(
      context: context,
      id: _selectedSizeId, // Pass the ID for update operations
      productId: productId,
      subProductId: subProductId,
      size: size,
      rate: rate,
    );

    if (success == true && mounted) {
      _clearForm();
      getsize(); // Re-fetch the size list after a successful save/update
    }
  }

// ... existing code
  @override
  Widget build(BuildContext context) {
    final colors = themecolors();

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Size Master',
          style: GoogleFonts.poppins(
            color: colors.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: colors.primaryColor,
        iconTheme: IconThemeData(color: colors.accentColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                color: colors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add New Size',
                          style: GoogleFonts.poppins(
                            color: colors.accentColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const CustomFields().buildDropdown("Product Name",
                            productMap.keys.toList(), Productselected, (val) {
                          setState(() {
                            Productselected = val!;
                            if (productMap.containsKey(Productselected)) {
                              getSubProductList(productMap[Productselected]!);
                            } else {
                              subProductList = [];
                              subProductMap = {};
                              subProductselected = 'Select Sub Product Name';
                            }
                            _filterSizes();
                          });
                        }),
                        const SizedBox(height: 16),
                        const CustomFields().buildDropdown(
                            "Sub Product Name",
                            subProductMap.keys.toList(),
                            subProductselected, (val) {
                          setState(() {
                            subProductselected = val!;
                            _filterSizes();
                          });
                        }),
                        const SizedBox(height: 16),
                        const CustomFields().buildDropdown(
                          "Size",
                          _filteredSizes,
                          _selectedSize,
                          (val) {
                            setState(() {
                              _selectedSize = val!;
                              // Set the text field controller value based on the selected dropdown value
                              if (_selectedSize != 'Select Size') {
                                _sizeController.text = _selectedSize;
                                // Find the corresponding rate and fill the rate text field
                                final selectedSizeData = sizeList.firstWhere(
                                  (item) => item['size'] == _selectedSize,
                                  orElse: () =>
                                      {}, // Return an empty map if not found
                                );
                                if (selectedSizeData.isNotEmpty) {
                                  _rateController.text =
                                      selectedSizeData['rate'].toString();
                                  _selectedSizeId = selectedSizeData[
                                      'id']; // Store the ID for updates
                                } else {
                                  _rateController.clear();
                                  _selectedSizeId = null; // No ID found
                                }
                              } else {
                                _sizeController.clear();
                                _rateController.clear();
                                _selectedSizeId = null; // No ID found
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _sizeController,
                          decoration: InputDecoration(
                            labelText: 'Size*',
                            labelStyle: TextStyle(color: colors.accentColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: colors.accentColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: colors.accentColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(
                                color: colors.accentColor,
                                width: 2.0,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 14.0,
                            ),
                            filled: true,
                            fillColor: colors.backgroundColor,
                          ),
                          style: TextStyle(
                            color: colors.textColor,
                            fontSize: 16,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a size or select from the dropdown';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _rateController,
                          decoration: InputDecoration(
                            labelText: 'Rate',
                            labelStyle: TextStyle(color: colors.accentColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: colors.accentColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: colors.accentColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(
                                color: colors.accentColor,
                                width: 2.0,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 14.0,
                            ),
                            filled: true,
                            fillColor: colors.backgroundColor,
                          ),
                          style: TextStyle(
                            color: colors.textColor,
                            fontSize: 16,
                          ),
                          keyboardType: TextInputType.number,
                          // validator: (value) {
                          //   if (value == null || value.trim().isEmpty) {
                          //     return 'Please enter a rate';
                          //   }
                          //   return null;
                          // },
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Clear',
                                onPressed: _clearForm,
                                fontSize: 16.0,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomButton(
                                text:
                                    _selectedSizeId == null ? 'Add' : 'Update',
                                onPressed: _saveSize,
                                fontSize: 16.0,
                              ),
                            ),
                          ],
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
