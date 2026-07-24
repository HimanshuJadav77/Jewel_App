import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/snackbar/app_snackbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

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

class BarcodeDisplayScreenState extends State<BarQR> {
  final GlobalKey _pdfBarcodeRepaintKey = GlobalKey();

  Future<Uint8List> _captureBarcodeForPdf() async {
    RenderRepaintBoundary? boundary = _pdfBarcodeRepaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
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

  Future<Uint8List> _generatePdfWithBarcode(PdfPageFormat format) async {
    try {
      final tagBytes = await _captureBarcodeForPdf();
      final tagProvider = pw.MemoryImage(tagBytes);

      final pdf = pw.Document();
      const double tagHeight = 18 * PdfPageFormat.mm;
      const double fullTagWidth = 94 * PdfPageFormat.mm;
      
      pdf.addPage(
        pw.Page(
          pageFormat: const PdfPageFormat(fullTagWidth, tagHeight, marginAll: 0),
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Image(tagProvider, width: fullTagWidth, height: tagHeight, fit: pw.BoxFit.fill),
            );
          },
        ),
      );

      return pdf.save();
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, "Error generating PDF. Please try again.");
      return Uint8List(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String dynamicTagNo = "${widget.productId}-${widget.tagNumber}"; 

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Print Tag'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 360, 
              height: 70, 
              child: RepaintBoundary(
                key: _pdfBarcodeRepaintKey,
                child: Row(
                  children: [
                    Container(
                      width: 180,
                      height: 70,
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 10, left: 20,
                            child: Text(dynamicTagNo, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 20, left: 20,
                            child: Text(widget.netWeight, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 40, left: 20,
                            child: Text("${widget.karigar}(${widget.productType})", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 30, left: 20,
                            child: Text(widget.itemName, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black), textAlign: TextAlign.center),
                          ),
                          Positioned(
                            right: 30, top: 10,
                            child: SizedBox(
                              width: 50, height: 50,
                              child: QrImageView(data: dynamicTagNo, size: 50, padding: const EdgeInsets.all(2)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 180,
                      height: 70,
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 10, left: 20,
                            child: Text(dynamicTagNo, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 20, left: 20,
                            child: Text(widget.netWeight, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 30, left: 20,
                            child: Text(widget.rate ?? "", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            top: 40, left: 20,
                            child: Text(widget.designNumber, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                          ),
                          Positioned(
                            right: 30, top: 10,
                            child: SizedBox(
                              width: 50, height: 50,
                              child: QrImageView(data: dynamicTagNo, size: 50, padding: const EdgeInsets.all(2)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s32),
            SizedBox(
              height: 50,
              width: 350,
              child: AppButton(
                onPressed: _printBarcode,
                label: "Print Tag",
                icon: Icons.print,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
