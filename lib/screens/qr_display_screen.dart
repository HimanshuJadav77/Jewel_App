import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:bhagwatiadmin/screens/login/login_screen.dart';
import 'package:bhagwatiadmin/utils/custom_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../utils/custom_fields.dart';

/// A StatefulWidget representing the Barcode Display screen.
/// This screen allows users to generate and print tags with QR codes for various items.
class BarQR extends StatefulWidget {
  final String tagNumber;
  final String itemName;
  final String netWeight;
  final String productId;
  final String designNumber;
  final String karigar;
  final String productType;
  final String? rate;

  const BarQR({
    super.key,
    required this.productId,
    required this.tagNumber,
    required this.designNumber,
    required this.karigar,
    required this.productType,
    required this.itemName,
    required this.netWeight,
    this.rate,
  });

  @override
  State<BarQR> createState() => BarcodeDisplayScreenState();
}

/// A State class for the Barcode Display screen.
/// This class handles the logic and UI for generating and printing tags with QR codes.
class BarcodeDisplayScreenState extends State<BarQR> {
  final GlobalKey _pdfBarcodeRepaintKey = GlobalKey();

  /// Generates an image of the tag for PDF generation.
  Future<Uint8List> _captureBarcodeForPdf() async {
    RenderRepaintBoundary? boundary = _pdfBarcodeRepaintKey.currentContext
        ?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw Exception("Failed to capture tag widget for PDF generation.");
    }
    ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _printBarcode() async {
    await Printing.layoutPdf(onLayout: _generatePdfWithBarcode);
  }

  /// Generates a PDF document with the tag image and saves it to a file.
  Future<Uint8List> _generatePdfWithBarcode(PdfPageFormat format) async {
    try {
      final tagBytes = await _captureBarcodeForPdf();
      final tagProvider = pw.MemoryImage(tagBytes);

      final pdf = pw.Document();
      const double tagHeight = 18 * PdfPageFormat.mm;
      const double fullTagWidth = 94 * PdfPageFormat.mm;
      pdf.addPage(
        pw.Page(
          pageFormat:
              const PdfPageFormat(fullTagWidth, tagHeight, marginAll: 0),
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Image(tagProvider,
                  width: fullTagWidth, height: tagHeight, fit: pw.BoxFit.fill),
            );
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      const CustomFields()
          .showSnackbar(context, "❌ Error generating PDF. Please try again.");
      return Uint8List(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamically generate tag number using widget properties
    final String dynamicTagNo =
        "${widget.productId}-${widget.tagNumber}"; // e.g., "27-3"
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 30),
        ),
        title: Text(
          'Print Tag',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: primaryColor,
      ),
      body: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 360, // Matches 94 mm when scaled
                height: 70, // Matches 18 mm when scaled
                child: RepaintBoundary(
                  key: _pdfBarcodeRepaintKey,
                  child: Row(
                    children: [
                      // First Side (QR Side)
                      Container(
                        width: 180,
                        // Half of 360 to match tag proportions
                        height: 70,
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                        ),
                        // No border
                        child: Stack(
                          children: [
                            // Tag Number
                            Positioned(
                              top: 10,
                              left: 20,
                              child: Text(
                                dynamicTagNo, // e.g., "27-3"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // Net Weight
                            Positioned(
                              top: 20,
                              left: 20,
                              child: Text(
                                widget.netWeight, // e.g., "25.00"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 40,
                              left: 20,
                              child: Text(
                                "${widget.karigar}(${widget.productType})",
                                // e.g., "K001(PT001)"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Product Name (Vertical, Centered, Limited to 12 chars)
                            Positioned(
                              top: 30, // Centered vertically
                              left: 20,
                              child: Text(
                                widget.itemName,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            // 2D QR Code (First Side)
                            Positioned(
                              right: 30,
                              top: 10,
                              child: SizedBox(
                                width: 50,
                                height: 50,
                                child: QrImageView(
                                  data: dynamicTagNo,
                                  size: 50,
                                  padding: const EdgeInsets.all(2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Second Side (QR Code Side)
                      Container(
                        width: 180,
                        // Half of 360 to match tag proportions
                        height: 70,
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                        ),
                        // No border
                        child: Stack(
                          children: [
                            // Tag Number
                            Positioned(
                              top: 10,
                              left: 20,
                              child: Text(
                                dynamicTagNo, // e.g., "27-3"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Net Weight
                            Positioned(
                              top: 20,
                              left: 20,
                              child: Text(
                                widget.netWeight, // e.g., "25.00"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Rate
                            Positioned(
                              top: 30,
                              left: 20,
                              child: Text(
                                widget.rate ?? "", // e.g., "500.00"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Design Number
                            Positioned(
                              top: 40,
                              left: 20,
                              child: Text(
                                widget.designNumber, // e.g., "Design1"
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // 2D QR Code (Second Side)
                            Positioned(
                              right: 30,
                              top: 10,
                              child: SizedBox(
                                width: 50,
                                height: 50,
                                child: QrImageView(
                                  data: dynamicTagNo,
                                  size: 50,
                                  padding: const EdgeInsets.all(2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                width: 350,
                child: CustomButton(
                  onPressed: _printBarcode,
                  text: "Print Tag",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
