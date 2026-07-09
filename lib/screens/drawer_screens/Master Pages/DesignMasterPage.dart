import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../controller/Design_Master_Controller.dart';
import '../../../controller/lot_form_controller.dart';
import '../../../controller/lot_tag_controller.dart';
import '../../../utils/custom_button.dart';
import '../../../utils/custom_fields.dart';
import '../../../utils/theme.dart';

/// A StatefulWidget that represents the Design Master page.
///
/// This widget provides an interface for managing designs in the application.
/// It allows users to create, view, update, and delete design entries, which are
/// associated with products and sub-products in the system.
class DesignMasterPage extends StatefulWidget {
  final Map<String, dynamic>?
      designData; // Add parameter to receive design data

  const DesignMasterPage({super.key, this.designData});

  @override
  State<DesignMasterPage> createState() => _DesignMasterPageState();
}

class _DesignMasterPageState extends State<DesignMasterPage> {
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController designcodeController = TextEditingController();

  List<Map<String, dynamic>> productList = [];
  Map<String, int> productMap = {};
  String Productselected = "Select Product Name";

  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> subProductMap = {};
  String subProductselected = "Select Sub Product Name";

  final colors = themecolors();
  CustomFields customFields = const CustomFields();
  final DesignMasterController designMasterController =
      DesignMasterController();
  final LotTagController lotTagController = LotTagController();

  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  String karigarselected = 'Select Karigar';

  Map<String, int> polishMap = {};
  List<Map<String, dynamic>> polishList = [];
  String polishSelected = 'Select Polish';

  Map<String, int> stoneMap = {};
  List<Map<String, dynamic>> stoneList = [];
  String stoneSelected = 'Select Stone';

  List<dynamic> defaultImages = [];
  List<dynamic> bhagwatiImages = [];
  List<dynamic> karigarImages = [];

  final ImagePicker _picker = ImagePicker();
  int? designId; // To store the ID of the design being updated
  bool isLoading = false; // Track loading state for API calls
  final String baseUrl = 'http://localhost/bhagwatiapi/public';

  @override
  void initState() {
    super.initState();
    getproduct();
    getkarigar();
    getPolishColors();
    getStoneColors();

    // If designData is provided, initialize fields with existing data
    if (widget.designData != null) {
      setState(() {
        designId = widget.designData!['id'] as int?;
        Productselected = widget.designData!['product'] != null &&
                widget.designData!['product']['title'] != null
            ? widget.designData!['product']['title'].toString()
            : 'Select Product Name';
        subProductselected = widget.designData!['sub_product'] != null &&
                widget.designData!['sub_product']['name'] != null
            ? widget.designData!['sub_product']['name'].toString()
            : 'Select Sub Product Name';
        karigarselected = widget.designData!['karigar'] != null &&
                widget.designData!['karigar']['id'] != null
            ? widget.designData!['karigar']['id'].toString()
            : 'Select Karigar';
        designcodeController.text = widget.designData!['design_number'] != null
            ? widget.designData!["design_number"].toString()
            : '';
        polishSelected = widget.designData!['polish_color'] != null &&
                widget.designData!['polish_color']['name'] != null
            ? widget.designData!['polish_color']['name'].toString()
            : 'Select Polish';
        stoneSelected = widget.designData!['stone_color'] != null &&
                widget.designData!['stone_color']['name'] != null
            ? widget.designData!['stone_color']['name'].toString()
            : 'Select Stone';
        descriptionController.text =
            widget.designData!['description']?.toString() ?? '';
        // Images
        if (widget.designData!['default_image'] != null &&
            widget.designData!['default_image'] != '') {
          defaultImages = [widget.designData!['default_image']];
        }
        bhagwatiImages = List.from(widget.designData!['bhagwati_images']
            .map((img) => img['image_url'] != "" && img['image_url'] != null
                ? img['image_url']
                : img['image'])
            .where((img) => img != null && img != ''));
        karigarImages = List.from(widget.designData!['karigar_images']
            .map((img) => img['image_url'] != "" && img['image_url'] != null
                ? img['image_url']
                : img['image'])
            .where((img) => img != null && img != ''));
        // Fetch sub-products for the selected product
        if (widget.designData!['product_id'] != null) {
          getSubProductList(widget.designData!['product_id'] as int);
        }
      });
    }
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
      customFields.showSnackbar(context, "Error fetching product");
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
            item["name"].toString(): item["id"] as int
        };
        if (widget.designData != null &&
            widget.designData!['sub_product_id'] != null) {
          subProductselected = subProductList
              .firstWhere(
                  (item) => item['id'] == widget.designData!['sub_product_id'],
                  orElse: () => {'name': 'Select Sub Product Name'})['name']
              .toString();
        }
      });
    } else {
      customFields.showSnackbar(context, "Error fetching sub-products");
      setState(() {
        subProductList = [];
        subProductMap = {};
        subProductselected = 'Select Sub Product Name';
      });
    }
  }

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
      customFields.showSnackbar(context, "Error fetching karigar");
    }
  }

  Future<void> getPolishColors() async {
    List<Map<String, dynamic>>? result =
        await designMasterController.getPolishColors(context);
    if (result != null) {
      setState(() {
        polishList = result;
        polishMap = {
          for (var item in polishList)
            item["name"].toString(): item["id"] as int
        };
      });
    } else {
      customFields.showSnackbar(context, "Error fetching polish colors");
    }
  }

  Future<void> getStoneColors() async {
    List<Map<String, dynamic>>? result =
        await designMasterController.getStoneColors(context);
    if (result != null) {
      setState(() {
        stoneList = result;
        stoneMap = {
          for (var item in stoneList) item["name"].toString(): item["id"] as int
        };
      });
    } else {
      customFields.showSnackbar(context, "Error fetching stone colors");
    }
  }

  Future<void> pickImages(String buttonName, {bool fromCamera = false}) async {
    List<PlatformFile> files = [];
    if (fromCamera) {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final platformFile = PlatformFile(
          name: image.name,
          size: bytes.length,
          bytes: bytes,
          path: image.path,
        );
        files = [platformFile];
      }
    } else {
      final bool allowMultiple = buttonName != "default";

      FilePickerResult? result = await FilePicker.pickFiles(
        allowMultiple: allowMultiple,
        type: FileType.image,
      );

      if (result != null) {
        files = result.files;
      }
    }

    if (files.isNotEmpty) {
      setState(() {
        if (buttonName == "default") {
          defaultImages = files;
        } else if (buttonName == "karigar") {
          karigarImages.addAll(files);
        } else if (buttonName == "bhagwati") {
          bhagwatiImages.addAll(files);
        }
      });
    }
  }

  void showImageSourceDialog(String buttonName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Select Image Source",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text("Camera", style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  pickImages(buttonName, fromCamera: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: Text("Files", style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(context);
                  pickImages(buttonName);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  void clearFields() {
    setState(() {
      descriptionController.clear();
      designcodeController.clear();
      defaultImages.clear();
      subProductselected = "Select Sub Product Name";
      Productselected = "Select Product Name";
      karigarselected = 'Select Karigar';
      polishSelected = 'Select Polish';
      stoneSelected = 'Select Stone';
      bhagwatiImages.clear();
      karigarImages.clear();
    });
  }

  String getFullUrl(String path) {
    if (path.startsWith('http')) {
      return path;
    }
    return baseUrl + path;
  }

  String getName(dynamic img) {
    if (img is String) {
      return img.split('/').last;
    } else if (img is PlatformFile) {
      return img.name;
    }
    return '';
  }

  ImageProvider? getBackgroundImage(dynamic img) {
    if (img is String) {
      return NetworkImage(getFullUrl(img));
    } else if (img is PlatformFile) {
      if (img.bytes != null) {
        return MemoryImage(img.bytes!);
      } else if (img.path != null && !kIsWeb) {
        return FileImage(File(img.path!));
      }
    }
    return null;
  }

  void showFullImage(dynamic img) {
    if (img == null || (img is String && img.isEmpty)) {
      return;
    }
    Widget imageWidget;
    if (img is String) {
      imageWidget =
          Image.network(getFullUrl(img), height: 200, fit: BoxFit.contain);
    } else if (img is PlatformFile) {
      if (img.bytes != null) {
        imageWidget =
            Image.memory(img.bytes!, height: 200, fit: BoxFit.contain);
      } else if (img.path != null) {
        imageWidget =
            Image.file(File(img.path!), height: 200, fit: BoxFit.contain);
      } else {
        imageWidget = const Text('No image');
      }
    } else {
      imageWidget = const Text('No image');
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            imageWidget,
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void removeImage(dynamic img, String buttonName) {
    setState(() {
      if (buttonName == "default") {
        defaultImages.remove(img);
      } else if (buttonName == "bhagwati") {
        bhagwatiImages.remove(img);
      } else if (buttonName == "karigar") {
        karigarImages.remove(img);
      }
    });
  }

  Widget buildImageSection(List<dynamic> images, String buttonName) {
    final bool isSingle = buttonName == "default";
    final String addText = isSingle ? "Replace" : "Add More";
    final String labelText = buttonName == "karigar"
        ? "Karigar Images"
        : buttonName == "bhagwati"
            ? "Bhagwati Images"
            : "Default Image";

    // If images are empty or null (for update mode), show only the button
    if (images.isEmpty ||
        (widget.designData != null &&
            images.every((img) => img == null || img == ''))) {
      return CustomButton(
        fontSize: 15.00,
        text: labelText,
        onPressed: () {
          if (kIsWeb) {
            pickImages(buttonName);
          } else {
            showImageSourceDialog(buttonName);
          }
        },
      );
    }

    // Show images in a list if they exist
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: images.map((img) {
              if (img is String && img.isNotEmpty) {
                String url = getFullUrl(img);
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () => showFullImage(img),
                    child: Image.network(
                      url,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              } else if (img is PlatformFile) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Chip(
                    avatar: GestureDetector(
                      onTap: () => showFullImage(img),
                      child: CircleAvatar(
                        backgroundImage: getBackgroundImage(img),
                      ),
                    ),
                    label: Text(
                      getName(img),
                      style: GoogleFonts.poppins(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () => removeImage(img, buttonName),
                  ),
                );
              }
              return const SizedBox.shrink();
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextButton(
              onPressed: () {
                if (kIsWeb) {
                  pickImages(buttonName);
                } else {
                  showImageSourceDialog(buttonName);
                }
              },
              child: Text(
                addText,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  if (buttonName == "karigar") {
                    karigarImages.clear();
                  } else if (buttonName == "bhagwati") {
                    bhagwatiImages.clear();
                  } else if (buttonName == "default") {
                    defaultImages.clear();
                  }
                });
              },
              child: Text(
                "Clear",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        leading: !kIsWeb || widget.designData != null
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.back,
                    color: Colors.white, size: 30),
              )
            : null,
        title: Text(
          widget.designData != null ? "Update Design" : "Design Master",
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.primaryColor,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Card(
                  color: colors.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: kIsWeb ? buildWebLayout() : buildMobileLayout(),
                  ),
                ),
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildWebLayout() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildDropdown(
                  "Karigar/Supplier*",
                  karigarMap.values.map((e) => e.toString()).toList(),
                  karigarselected,
                  (val) {
                    setState(() {
                      karigarselected = val!;
                    });
                  },
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildTextField(
                  label: "Design Code",
                  controller: designcodeController,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildDropdown(
                  "Product Name*",
                  productMap.keys.toList(),
                  Productselected,
                  (val) {
                    setState(() {
                      Productselected = val!;
                      if (Productselected != "Select Product Name" &&
                          productMap.containsKey(Productselected)) {
                        getSubProductList(productMap[Productselected]!);
                      } else {
                        subProductList = [];
                        subProductMap = {};
                        subProductselected = "Select Sub Product Name";
                        descriptionController.clear();
                        polishSelected = 'Select Polish';
                        stoneSelected = 'Select Stone';
                      }
                    });
                  },
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildDropdown(
                  "Sub Product Name*",
                  subProductMap.keys.toList(),
                  subProductselected,
                  (val) {
                    setState(() {
                      subProductselected = val!;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildDropdown(
                  "Polish Color",
                  polishMap.keys.toList(),
                  polishSelected,
                  (val) => setState(() => polishSelected = val!),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildDropdown(
                  "Stone Color",
                  stoneMap.keys.toList(),
                  stoneSelected,
                  (val) => setState(() => stoneSelected = val!),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: customFields.buildTextField(
                  label: "Description",
                  controller: descriptionController,
                  keyboardType: TextInputType.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: buildImageSection(defaultImages, "default"),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: buildImageSection(bhagwatiImages, "bhagwati"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: buildImageSection(karigarImages, "karigar"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                fontSize: 15.00,
                text: "Clear",
                onPressed: () {
                  clearFields();
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: CustomButton(
                  fontSize: 15.00,
                  text: widget.designData != null
                      ? "Update Design"
                      : "Save Design",
                  onPressed: isLoading
                      ? () {}
                      : () async {
                          // Validate inputs
                          if (Productselected == "Select Product Name" ||
                              !productMap.containsKey(Productselected)) {
                            customFields.showSnackbar(
                                context, "Please select a valid Product Name.");
                            return;
                          }
                          if (subProductselected == "Select Sub Product Name" ||
                              !subProductMap.containsKey(subProductselected)) {
                            customFields.showSnackbar(context,
                                "Please select a valid Sub Product Name.");
                            return;
                          }
                          if (designcodeController.text == "") {
                            customFields.showSnackbar(
                                context, "Please Enter a valid Design Number.");
                            return;
                          }
                          if (karigarselected == "Select Karigar") {
                            customFields.showSnackbar(
                                context, "Please select a valid Karigar.");
                            return;
                          }
                          final String designCode = designcodeController.text;
                          final int? productId = productMap[Productselected];
                          final int? subProductId =
                              subProductMap[subProductselected];
                          final String karigarId = karigarselected;
                          final int? polishId =
                              polishSelected != 'Select Polish'
                                  ? polishMap[polishSelected]
                                  : null;
                          final int? stoneId = stoneSelected != 'Select Stone'
                              ? stoneMap[stoneSelected]
                              : null;

                          PlatformFile? defaultFile =
                              defaultImages.isNotEmpty &&
                                      defaultImages[0] is PlatformFile
                                  ? defaultImages[0]
                                  : null;
                          List<PlatformFile> karigarFiles = karigarImages
                              .whereType<PlatformFile>()
                              .cast<PlatformFile>()
                              .toList();
                          List<PlatformFile> bhagwatiFiles = bhagwatiImages
                              .whereType<PlatformFile>()
                              .cast<PlatformFile>()
                              .toList();

                          if (productId != null &&
                              subProductId != null &&
                              karigarId != null) {
                            setState(() {
                              isLoading = true; // Show loading indicator
                            });
                            Map<String, dynamic>? result;
                            try {
                              if (widget.designData != null &&
                                  designId != null) {
                                // Update existing design
                                result = await designMasterController
                                    .updateDesignMaster(
                                  context,
                                  designId!,
                                  productId,
                                  subProductId,
                                  descriptionController.text,
                                  karigarId: karigarId,
                                  polishColorId: polishId,
                                  stoneColorId: stoneId,
                                  karigarImages: karigarFiles,
                                  bhagwatiImages: bhagwatiFiles,
                                  defaultImage: defaultFile,
                                  designCode: designCode,
                                );
                              } else {
                                // Create new design
                                result = await designMasterController
                                    .saveDesignMaster(
                                  context,
                                  productId,
                                  subProductId,
                                  descriptionController.text,
                                  karigarId: karigarId,
                                  polishColorId: polishId,
                                  stoneColorId: stoneId,
                                  karigarImages: karigarFiles,
                                  bhagwatiImages: bhagwatiFiles,
                                  defaultImage: defaultFile,
                                  designCode: designCode,
                                );
                              }

                              setState(() {
                                isLoading = false; // Hide loading indicator
                              });

                              if (result != null) {
                                String designNum = result['data']
                                            ['design_number']
                                        ?.toString() ??
                                    'Unknown';
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(widget.designData != null
                                        ? "Design Updated"
                                        : "Design Saved"),
                                    content: Text("Design Number: $designNum"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(
                                              context); // Return to previous screen
                                        },
                                        child: const Text("OK"),
                                      ),
                                    ],
                                  ),
                                );
                                // Clear all data on success
                                setState(() {
                                  descriptionController.clear();
                                  designcodeController.clear();
                                  Productselected = "Select Product Name";
                                  subProductList = [];
                                  subProductMap = {};
                                  subProductselected =
                                      "Select Sub Product Name";
                                  karigarselected = "Select Karigar";
                                  polishSelected = 'Select Polish';
                                  stoneSelected = 'Select Stone';
                                  karigarImages.clear();
                                  bhagwatiImages.clear();
                                  defaultImages.clear();
                                  designId = null;
                                });
                                getproduct(); // Refresh product list
                              }
                              // No need to show error snackbar here as it's handled in DesignMasterController
                            } catch (e) {
                              setState(() {
                                isLoading =
                                    false; // Hide loading indicator on error
                              });
                              // Data is preserved automatically as we don't clear it on error
                            }
                          } else {
                            customFields.showSnackbar(
                                context, "Failed to get required IDs.");
                          }
                        },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildDropdown(
            "Karigar/Supplier*",
            karigarMap.values.map((e) => e.toString()).toList(),
            karigarselected,
            (val) {
              setState(() {
                karigarselected = val!;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildTextField(
            label: "Design Code",
            controller: designcodeController,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildDropdown(
            "Product Name*",
            productMap.keys.toList(),
            Productselected,
            (val) {
              setState(() {
                Productselected = val!;
                if (Productselected != "Select Product Name" &&
                    productMap.containsKey(Productselected)) {
                  getSubProductList(productMap[Productselected]!);
                } else {
                  subProductList = [];
                  subProductMap = {};
                  subProductselected = "Select Sub Product Name";
                  descriptionController.clear();
                  polishSelected = 'Select Polish';
                  stoneSelected = 'Select Stone';
                }
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildDropdown(
            "Sub Product Name*",
            subProductMap.keys.toList(),
            subProductselected,
            (val) {
              setState(() {
                subProductselected = val!;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildDropdown(
            "Polish Color",
            polishMap.keys.toList(),
            polishSelected,
            (val) => setState(() => polishSelected = val!),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildDropdown(
            "Stone Color",
            stoneMap.keys.toList(),
            stoneSelected,
            (val) => setState(() => stoneSelected = val!),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: customFields.buildTextField(
            label: "Description",
            controller: descriptionController,
            keyboardType: TextInputType.text,
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: buildImageSection(defaultImages, "default"),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: buildImageSection(bhagwatiImages, "bhagwati"),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: buildImageSection(karigarImages, "karigar"),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                fontSize: 15.00,
                text: "Clear",
                onPressed: () {
                  clearFields();
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: CustomButton(
                  fontSize: 15.00,
                  text: widget.designData != null
                      ? "Update Design"
                      : "Save Design",
                  onPressed: isLoading
                      ? () {}
                      : () async {
                          // Validate inputs
                          if (Productselected == "Select Product Name" ||
                              !productMap.containsKey(Productselected)) {
                            customFields.showSnackbar(
                                context, "Please select a valid Product Name.");
                            return;
                          }
                          if (subProductselected == "Select Sub Product Name" ||
                              !subProductMap.containsKey(subProductselected)) {
                            customFields.showSnackbar(context,
                                "Please select a valid Sub Product Name.");
                            return;
                          }
                          if (designcodeController.text == "") {
                            customFields.showSnackbar(
                                context, "Please Enter a valid Design Number.");
                            return;
                          }
                          if (karigarselected == "Select Karigar") {
                            customFields.showSnackbar(
                                context, "Please select a valid Karigar.");
                            return;
                          }
                          final String designCode = designcodeController.text;
                          final int? productId = productMap[Productselected];
                          final int? subProductId =
                              subProductMap[subProductselected];
                          final String karigarId = karigarselected;
                          final int? polishId =
                              polishSelected != 'Select Polish'
                                  ? polishMap[polishSelected]
                                  : null;
                          final int? stoneId = stoneSelected != 'Select Stone'
                              ? stoneMap[stoneSelected]
                              : null;

                          PlatformFile? defaultFile =
                              defaultImages.isNotEmpty &&
                                      defaultImages[0] is PlatformFile
                                  ? defaultImages[0]
                                  : null;
                          List<PlatformFile> karigarFiles = karigarImages
                              .whereType<PlatformFile>()
                              .cast<PlatformFile>()
                              .toList();
                          List<PlatformFile> bhagwatiFiles = bhagwatiImages
                              .whereType<PlatformFile>()
                              .cast<PlatformFile>()
                              .toList();

                          if (productId != null &&
                              subProductId != null &&
                              karigarId != null) {
                            setState(() {
                              isLoading = true; // Show loading indicator
                            });
                            Map<String, dynamic>? result;
                            try {
                              if (widget.designData != null &&
                                  designId != null) {
                                // Update existing design
                                result = await designMasterController
                                    .updateDesignMaster(
                                  context,
                                  designId!,
                                  productId,
                                  subProductId,
                                  descriptionController.text,
                                  karigarId: karigarId,
                                  polishColorId: polishId,
                                  stoneColorId: stoneId,
                                  karigarImages: karigarFiles,
                                  bhagwatiImages: bhagwatiFiles,
                                  defaultImage: defaultFile,
                                  designCode: designCode,
                                );
                              } else {
                                // Create new design
                                result = await designMasterController
                                    .saveDesignMaster(
                                  context,
                                  productId,
                                  subProductId,
                                  descriptionController.text,
                                  karigarId: karigarId,
                                  polishColorId: polishId,
                                  stoneColorId: stoneId,
                                  karigarImages: karigarFiles,
                                  bhagwatiImages: bhagwatiFiles,
                                  defaultImage: defaultFile,
                                  designCode: designCode,
                                );
                              }

                              setState(() {
                                isLoading = false; // Hide loading indicator
                              });

                              if (result != null) {
                                String designNum = result['data']
                                            ['design_number']
                                        ?.toString() ??
                                    'Unknown';
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(widget.designData != null
                                        ? "Design Updated"
                                        : "Design Saved"),
                                    content: Text("Design Number: $designNum"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(
                                              context); // Return to previous screen
                                        },
                                        child: const Text("OK"),
                                      ),
                                    ],
                                  ),
                                );
                                // Clear all data on success
                                setState(() {
                                  descriptionController.clear();
                                  designcodeController.clear();
                                  Productselected = "Select Product Name";
                                  subProductList = [];
                                  subProductMap = {};
                                  subProductselected =
                                      "Select Sub Product Name";
                                  karigarselected = "Select Karigar";
                                  polishSelected = 'Select Polish';
                                  stoneSelected = 'Select Stone';
                                  karigarImages.clear();
                                  bhagwatiImages.clear();
                                  defaultImages.clear();
                                  designId = null;
                                });
                                getproduct(); // Refresh product list
                              }
                              // No need to show error snackbar here as it's handled in DesignMasterController
                            } catch (e) {
                              setState(() {
                                isLoading =
                                    false; // Hide loading indicator on error
                              });
                              // Data is preserved automatically as we don't clear it on error
                            }
                          } else {
                            customFields.showSnackbar(
                                context, "Failed to get required IDs.");
                          }
                        },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
