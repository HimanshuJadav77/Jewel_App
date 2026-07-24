import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/features/master/design/controllers/design_master_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_form_controller.dart';
import 'package:bhagwatiadmin/features/lot/controllers/lot_tag_controller.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_icon_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_dropdown.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_radius.dart';

class DesignMasterPage extends StatefulWidget {
  final Map<String, dynamic>? designData;

  const DesignMasterPage({super.key, this.designData});

  @override
  State<DesignMasterPage> createState() => _DesignMasterPageState();
}

class _DesignMasterPageState extends State<DesignMasterPage> {
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController designcodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> productList = [];
  Map<String, int> productMap = {};
  String? Productselected;

  List<Map<String, dynamic>> subProductList = [];
  Map<String, int> subProductMap = {};
  String? subProductselected;

  final DesignMasterController designMasterController = DesignMasterController();
  final LotTagController lotTagController = LotTagController();

  Map<String, int> karigarMap = {};
  List<Map<String, dynamic>> karigarList = [];
  String? karigarselected;

  Map<String, int> polishMap = {};
  List<Map<String, dynamic>> polishList = [];
  String? polishSelected;

  Map<String, int> stoneMap = {};
  List<Map<String, dynamic>> stoneList = [];
  String? stoneSelected;

  List<dynamic> defaultImages = [];
  List<dynamic> bhagwatiImages = [];
  List<dynamic> karigarImages = [];

  final ImagePicker _picker = ImagePicker();
  int? designId;
  bool isLoading = true;
  final String baseUrl = 'http://localhost/bhagwatiapi/public';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      getproduct(),
      getkarigar(),
      getPolishColors(),
      getStoneColors(),
    ]);

    if (widget.designData != null && mounted) {
      setState(() {
        designId = widget.designData!['id'] as int?;
        
        final prodTitle = widget.designData!['product']?['title']?.toString();
        Productselected = (prodTitle != null && productMap.containsKey(prodTitle)) ? prodTitle : null;
        
        final subProdName = widget.designData!['sub_product']?['name']?.toString();
        subProductselected = subProdName; 
        
        final karigarId = widget.designData!['karigar']?['id']?.toString();
        karigarselected = karigarId;

        designcodeController.text = widget.designData!['design_number']?.toString() ?? '';
        
        final polishName = widget.designData!['polish_color']?['name']?.toString();
        polishSelected = polishName;
        
        final stoneName = widget.designData!['stone_color']?['name']?.toString();
        stoneSelected = stoneName;
        
        descriptionController.text = widget.designData!['description']?.toString() ?? '';

        if (widget.designData!['default_image'] != null && widget.designData!['default_image'] != '') {
          defaultImages = [widget.designData!['default_image']];
        }
        bhagwatiImages = List.from(widget.designData!['bhagwati_images']
            ?.map((img) => img['image_url'] != "" && img['image_url'] != null ? img['image_url'] : img['image'])
            ?.where((img) => img != null && img != '') ?? []);
        karigarImages = List.from(widget.designData!['karigar_images']
            ?.map((img) => img['image_url'] != "" && img['image_url'] != null ? img['image_url'] : img['image'])
            ?.where((img) => img != null && img != '') ?? []);
      });

      if (widget.designData!['product_id'] != null) {
        final subProdName = widget.designData!['subproduct']?['name']?.toString();
        await getSubProductList(widget.designData!['product_id'] as int, initialSubProduct: subProdName);
      }
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> getproduct() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getproduct(context);
      if (result != null && mounted) {
        setState(() {
          productList = result;
          productMap = {for (var item in productList) item["title"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching product: $e");
    }
  }

  Future<void> getSubProductList(int productId, {String? initialSubProduct}) async {
    try {
      List<Map<String, dynamic>>? result = await LotTagController().getSubProducts(context, productId);
      if (result != null && mounted) {
        setState(() {
          subProductList = result;
          subProductMap = {for (var item in subProductList) item["name"].toString(): item["id"] as int};
          
          if (initialSubProduct != null && subProductMap.containsKey(initialSubProduct)) {
            subProductselected = initialSubProduct;
          } else {
             subProductselected = null;
          }
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching sub-products: $e");
    }
  }

  Future<void> getkarigar() async {
    try {
      List<Map<String, dynamic>>? result = await LotFormController().getkarigarSuppier(context);
      if (result != null && mounted) {
        setState(() {
          karigarList = result;
          karigarMap = {for (var item in karigarList) item["customer_name"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching karigar: $e");
    }
  }

  Future<void> getPolishColors() async {
    try {
      List<Map<String, dynamic>>? result = await designMasterController.getPolishColors(context);
      if (result != null && mounted) {
        setState(() {
          polishList = result;
          polishMap = {for (var item in polishList) item["name"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching polish colors: $e");
    }
  }

  Future<void> getStoneColors() async {
    try {
      List<Map<String, dynamic>>? result = await designMasterController.getStoneColors(context);
      if (result != null && mounted) {
        setState(() {
          stoneList = result;
          stoneMap = {for (var item in stoneList) item["name"].toString(): item["id"] as int};
        });
      }
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error fetching stone colors: $e");
    }
  }

  Future<void> pickImages(String buttonName, {bool fromCamera = false}) async {
    List<PlatformFile> files = [];
    if (fromCamera) {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final bytes = await image.readAsBytes();
        files = [PlatformFile(name: image.name, size: bytes.length, bytes: bytes, path: image.path)];
      }
    } else {
      FilePickerResult? result = await FilePicker.pickFiles(
        allowMultiple: buttonName != "default",
        type: FileType.image,
      );
      if (result != null) files = result.files;
    }

    if (files.isNotEmpty && mounted) {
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
          title: Text("Select Image Source", style: AppTypography.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  pickImages(buttonName, fromCamera: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text("Files"),
                onTap: () {
                  Navigator.pop(context);
                  pickImages(buttonName);
                },
              ),
            ],
          ),
          actions: [
            AppButton.text(label: "Cancel", onPressed: () => Navigator.pop(context)),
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
      subProductselected = null;
      Productselected = null;
      karigarselected = null;
      polishSelected = null;
      stoneSelected = null;
      bhagwatiImages.clear();
      karigarImages.clear();
    });
  }

  String getFullUrl(String path) {
    return path.startsWith('http') ? path : baseUrl + path;
  }

  String getName(dynamic img) {
    if (img is String) return img.split('/').last;
    if (img is PlatformFile) return img.name;
    return '';
  }

  ImageProvider? getBackgroundImage(dynamic img) {
    if (img is String) return NetworkImage(getFullUrl(img));
    if (img is PlatformFile) {
      if (img.bytes != null) return MemoryImage(img.bytes!);
      if (img.path != null && !kIsWeb) return FileImage(File(img.path!));
    }
    return null;
  }

  void showFullImage(dynamic img) {
    if (img == null || (img is String && img.isEmpty)) return;
    
    Widget imageWidget;
    if (img is String) {
      imageWidget = Image.network(getFullUrl(img), height: 400, fit: BoxFit.contain);
    } else if (img is PlatformFile) {
      if (img.bytes != null) {
        imageWidget = Image.memory(img.bytes!, height: 400, fit: BoxFit.contain);
      } else if (img.path != null) {
        imageWidget = Image.file(File(img.path!), height: 400, fit: BoxFit.contain);
      } else {
        imageWidget = const Text('No image');
      }
    } else {
      imageWidget = const Text('No image');
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Padding(
          padding: AppSpacing.p16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              imageWidget,
              const SizedBox(height: AppSpacing.s16),
              AppButton.text(label: 'Close', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  void removeImage(dynamic img, String buttonName) {
    setState(() {
      if (buttonName == "default") defaultImages.remove(img);
      else if (buttonName == "bhagwati") bhagwatiImages.remove(img);
      else if (buttonName == "karigar") karigarImages.remove(img);
    });
  }

  Widget buildImageSection(List<dynamic> images, String buttonName) {
    final bool isSingle = buttonName == "default";
    final String addText = isSingle ? "Replace Image" : "Add More Images";
    final String labelText = buttonName == "karigar" ? "Karigar Images" : buttonName == "bhagwati" ? "Bhagwati Images" : "Default Image";

    if (images.isEmpty || (widget.designData != null && images.every((img) => img == null || img == ''))) {
      return AppButton.secondary(
        label: labelText,
        icon: Icons.image_rounded,
        onPressed: () => kIsWeb ? pickImages(buttonName) : showImageSourceDialog(buttonName),
      );
    }

    return Container(
      padding: AppSpacing.p16,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(labelText, style: AppTypography.subtitle),
          const SizedBox(height: AppSpacing.s16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: images.map((img) {
                if (img == null || (img is String && img.isEmpty)) return const SizedBox.shrink();
                
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s8),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GestureDetector(
                        onTap: () => showFullImage(img),
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.r8),
                            image: DecorationImage(
                              image: getBackgroundImage(img) ?? const NetworkImage(''),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: -8,
                        right: -8,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.error,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close, size: 14, color: Colors.white),
                            onPressed: () => removeImage(img, buttonName),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              AppButton.text(
                label: addText,
                icon: Icons.add_photo_alternate_rounded,
                onPressed: () => kIsWeb ? pickImages(buttonName) : showImageSourceDialog(buttonName),
              ),
              const SizedBox(width: AppSpacing.s16),
              AppButton.danger(
                label: "Clear All",
                icon: Icons.delete_outline_rounded,
                onPressed: () {
                  setState(() {
                    if (buttonName == "karigar") karigarImages.clear();
                    else if (buttonName == "bhagwati") bhagwatiImages.clear();
                    else if (buttonName == "default") defaultImages.clear();
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveRow(List<Widget> children, bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
        title: Text(widget.designData != null ? "Update Design" : "Design Master"),
        leading: widget.designData != null ? IconButton(icon: const Icon(CupertinoIcons.back), onPressed: () => Navigator.pop(context)) : null,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.p24,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: AppCard(
                    padding: AppSpacing.p24,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Design Details', style: AppTypography.title),
                          const SizedBox(height: AppSpacing.s24),

                          _buildResponsiveRow([
                            AppDropdown<String>(
                              label: "Karigar/Supplier*",
                              hintText: 'Select Karigar',
                              value: karigarselected,
                              items: karigarMap.values.map((e) => DropdownMenuItem(value: e.toString(), child: Text(karigarMap.keys.firstWhere((k) => karigarMap[k] == e)))).toList(),
                              onChanged: (val) => setState(() => karigarselected = val),
                            ),
                            AppTextField(
                              label: "Design Code*",
                              controller: designcodeController,
                              validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                            ),
                          ], isMobile),

                          _buildResponsiveRow([
                            AppDropdown<String>(
                              label: "Product Name*",
                              hintText: 'Select Product',
                              value: Productselected,
                              items: productMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) {
                                setState(() {
                                  Productselected = val;
                                  if (val != null && productMap.containsKey(val)) {
                                    getSubProductList(productMap[val]!);
                                  } else {
                                    subProductList = [];
                                    subProductMap = {};
                                    subProductselected = null;
                                  }
                                });
                              },
                            ),
                            AppDropdown<String>(
                              label: "Sub Product Name*",
                              hintText: Productselected == null ? 'Select Product First' : 'Select Sub Product',
                              value: subProductselected,
                              items: subProductMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: Productselected == null ? null : (val) => setState(() => subProductselected = val),
                            ),
                          ], isMobile),

                          _buildResponsiveRow([
                            AppDropdown<String>(
                              label: "Polish Color",
                              hintText: 'Select Polish (Optional)',
                              value: polishSelected,
                              items: polishMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) => setState(() => polishSelected = val),
                            ),
                            AppDropdown<String>(
                              label: "Stone Color",
                              hintText: 'Select Stone (Optional)',
                              value: stoneSelected,
                              items: stoneMap.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) => setState(() => stoneSelected = val),
                            ),
                          ], isMobile),

                          _buildResponsiveRow([
                            AppTextField(
                              label: "Description",
                              controller: descriptionController,
                              maxLines: 3,
                            ),
                          ], isMobile),

                          const SizedBox(height: AppSpacing.s24),
                          Text('Design Images', style: AppTypography.title),
                          const SizedBox(height: AppSpacing.s16),

                          _buildResponsiveRow([
                            buildImageSection(defaultImages, "default"),
                            buildImageSection(bhagwatiImages, "bhagwati"),
                          ], isMobile),

                          _buildResponsiveRow([
                            buildImageSection(karigarImages, "karigar"),
                          ], isMobile),

                          const SizedBox(height: AppSpacing.s32),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton.secondary(
                                  label: "Clear",
                                  onPressed: clearFields,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: AppButton(
                                  label: widget.designData != null ? "Update Design" : "Save Design",
                                  onPressed: () async {
                                    if (!_formKey.currentState!.validate()) return;
                                    
                                    if (karigarselected == null) {
                                      AppSnackbar.showError(context, "Please select a Karigar."); return;
                                    }
                                    if (Productselected == null) {
                                      AppSnackbar.showError(context, "Please select a Product."); return;
                                    }
                                    if (subProductselected == null) {
                                      AppSnackbar.showError(context, "Please select a Sub Product."); return;
                                    }
                                    
                                    setState(() => isLoading = true);
                                    try {
                                      final designCode = designcodeController.text;
                                      final productId = productMap[Productselected];
                                      final subProductId = subProductMap[subProductselected];
                                      final karigarId = karigarselected!;
                                      final polishId = polishSelected != null ? polishMap[polishSelected] : null;
                                      final stoneId = stoneSelected != null ? stoneMap[stoneSelected] : null;

                                      PlatformFile? defaultFile = defaultImages.isNotEmpty && defaultImages[0] is PlatformFile ? defaultImages[0] : null;
                                      List<PlatformFile> karigarFiles = karigarImages.whereType<PlatformFile>().cast<PlatformFile>().toList();
                                      List<PlatformFile> bhagwatiFiles = bhagwatiImages.whereType<PlatformFile>().cast<PlatformFile>().toList();

                                      Map<String, dynamic>? result;
                                      if (widget.designData != null && designId != null) {
                                        result = await designMasterController.updateDesignMaster(
                                          context, designId!, productId!, subProductId!, descriptionController.text,
                                          karigarId: karigarId, polishColorId: polishId, stoneColorId: stoneId,
                                          karigarImages: karigarFiles, bhagwatiImages: bhagwatiFiles, defaultImage: defaultFile, designCode: designCode,
                                        );
                                      } else {
                                        result = await designMasterController.saveDesignMaster(
                                          context, productId!, subProductId!, descriptionController.text,
                                          karigarId: karigarId, polishColorId: polishId, stoneColorId: stoneId,
                                          karigarImages: karigarFiles, bhagwatiImages: bhagwatiFiles, defaultImage: defaultFile, designCode: designCode,
                                        );
                                      }

                                      if (result != null && mounted) {
                                        String designNum = result['data']?['design_number']?.toString() ?? 'Unknown';
                                        await showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: Text(widget.designData != null ? "Design Updated" : "Design Saved", style: AppTypography.title),
                                            content: Text("Design Number: $designNum", style: AppTypography.body),
                                            actions: [AppButton(label: "OK", onPressed: () => Navigator.pop(ctx))],
                                          ),
                                        );
                                        if (widget.designData != null && mounted) Navigator.pop(context);
                                        clearFields();
                                        getproduct();
                                      }
                                    } catch (e) {
                                      if (mounted) AppSnackbar.showError(context, e.toString());
                                    } finally {
                                      if (mounted) setState(() => isLoading = false);
                                    }
                                  },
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
            ),
    );
  }
}
